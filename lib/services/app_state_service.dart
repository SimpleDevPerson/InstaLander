import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:android_file_picker/android_file_picker.dart';
import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/debug_app_state.dart';
import '../models/import_snapshot.dart';
import 'data_service.dart';
import 'history_service.dart';
import 'history_store.dart';

class AppStateException implements Exception {
  const AppStateException(this.code);
  final String code;
}

class AppStateSnapshot {
  AppStateSnapshot._({
    required this.createdAt,
    required this.files,
    required this.preferences,
    required this.native,
    required this.debug,
    required this.modifiedAt,
  });
  final DateTime createdAt;
  final Map<String, Uint8List> files;
  final Map<String, dynamic> preferences;
  final Map<String, dynamic> native;
  final DebugAppState debug;
  final Map<String, DateTime> modifiedAt;
}

/// A bounded, versioned backup format, never interpreted as an Instagram export.
class AppStateArchive {
  static const maxBytes = 128 * 1024 * 1024;
  static const manifestName = 'instalander-state.json';
  static const preferenceTypes = {
    'viewed_profiles': 'names',
    'onboarding_completed_v2': 'bool',
    'debug_tools_enabled': 'bool',
    'open_profiles_in_browser': 'bool',
    'show_profile_photos': 'bool',
    'auto_whitelist_on_import': 'bool',
    'instagram_export_notice_shown': 'bool',
    'ads_enabled': 'bool',
    'app_language': 'language',
    'app_theme_style': 'theme',
    'app_brightness_mode': 'brightness',
    'app_icon_style': 'icon',
    'app_theme_mode': 'legacyTheme',
    'google_drive_email': 'string',
    'google_drive_folder': 'string',
    'google_drive_folder_name': 'string',
    'google_drive_auto_state': 'json',
    'storage_auto_cleanup': 'bool',
  };
  static const nativeTypes = {
    'monthly_instagram_reminder': {
      'enabled': 'bool',
      'months': 'months',
      'day': 'day',
      'next': 'number',
    },
    'follower_tracking': {
      'username': 'name',
      'enabled': 'bool',
      'count': 'number',
      'lastCheck': 'number',
    },
    'drive_sync': {
      'enabled': 'bool',
      'background': 'bool',
      'interval': 'interval',
      'email': 'string',
      'lastCheck': 'number',
      'status': 'string',
      'retryCount': 'retry',
    },
    'debug_notifications': {'next': 'number'},
  };

  static bool managedFile(String name) {
    if (name.isEmpty ||
        name.length > 255 ||
        name.contains(RegExp(r'[/\\:\x00]')) ||
        name == '.' ||
        name == '..') {
      return false;
    }
    return name == HistoryService.fileName ||
        name == HistoryStore.whitelistName ||
        name == 'whitelist.txt' ||
        (name.toLowerCase().endsWith('.json') &&
            (name.toLowerCase().startsWith('followers') ||
                name.toLowerCase().startsWith('following')));
  }

  static Map<String, dynamic> manifest(AppStateSnapshot state) => {
    'format': 'instalander.app-state',
    'version': 1,
    'createdAt': state.createdAt.toIso8601String(),
    'preferences': state.preferences,
    'native': state.native,
    'debug': state.debug.toJson(),
    'modifiedAt': state.modifiedAt.map(
      (name, date) => MapEntry(name, date.toUtc().toIso8601String()),
    ),
    'files': {
      for (final file in state.files.entries)
        file.key: sha256.convert(file.value).toString(),
    },
  };

  static Uint8List encode(AppStateSnapshot state) {
    final metadata = manifest(state);
    validate(metadata, state.files);
    final archive = Archive();
    final header = utf8.encode(jsonEncode(metadata));
    archive.addFile(ArchiveFile(manifestName, header.length, header));
    for (final file in state.files.entries) {
      archive.addFile(
        ArchiveFile('data/${file.key}', file.value.length, file.value),
      );
    }
    final bytes = Uint8List.fromList(ZipEncoder().encode(archive));
    if (bytes.length > maxBytes) throw const AppStateException('tooLarge');
    return bytes;
  }

  static AppStateSnapshot decode(Uint8List bytes) {
    if (bytes.length > maxBytes) throw const AppStateException('tooLarge');
    try {
      final directory = ZipDirectory()
        ..read(InputMemoryStream(bytes), verify: true);
      var declaredSize = 0;
      final headerNames = <String>{};
      if (directory.fileHeaders.length > 1001) {
        throw const FormatException('Too many files');
      }
      for (final header in directory.fileHeaders) {
        final name = header.filename;
        declaredSize += header.uncompressedSize;
        if (declaredSize > maxBytes) throw const AppStateException('tooLarge');
        if (!headerNames.add(name.toLowerCase()) ||
            ((header.externalFileAttributes >> 16) & 0xf000) == 0xa000 ||
            (name != manifestName &&
                (!name.startsWith('data/') ||
                    !managedFile(name.substring(5))))) {
          throw const FormatException('Invalid ZIP entry');
        }
      }
      final archive = ZipDecoder().decodeBytes(
        bytes,
        verify: true,
        throwOnError: true,
      );
      final contents = <String, Uint8List>{};
      final seen = <String>{};
      var expanded = 0;
      if (archive.length > 1001) throw const FormatException('Too many files');
      for (final file in archive) {
        if (!file.isFile ||
            file.isSymbolicLink ||
            !seen.add(file.name.toLowerCase())) {
          throw const FormatException('Invalid entry');
        }
        if (file.name != manifestName &&
            (!file.name.startsWith('data/') ||
                !managedFile(file.name.substring(5)))) {
          throw const FormatException('Invalid entry');
        }
        expanded += file.size;
        if (expanded > maxBytes) throw const AppStateException('tooLarge');
        final content = file.readBytes();
        if (content == null || content.length != file.size) {
          throw const FormatException('Invalid entry');
        }
        contents[file.name] = Uint8List.fromList(content);
      }
      final metadata = Map<String, dynamic>.from(
        jsonDecode(utf8.decode(contents.remove(manifestName)!)) as Map,
      );
      final files = {
        for (final file in contents.entries) file.key.substring(5): file.value,
      };
      return validate(metadata, files);
    } on AppStateException {
      rethrow;
    } catch (_) {
      throw const AppStateException('invalid');
    }
  }

  static AppStateSnapshot validate(
    Map<String, dynamic> metadata,
    Map<String, Uint8List> files,
  ) {
    try {
      if (metadata['format'] != 'instalander.app-state' ||
          metadata['version'] != 1) {
        throw const FormatException('Version');
      }
      final createdAt = DateTime.parse(metadata['createdAt'] as String);
      final preferences = Map<String, dynamic>.from(
        metadata['preferences'] as Map,
      );
      for (final entry in preferences.entries) {
        _setting(preferenceTypes[entry.key], entry.value);
      }
      final native = Map<String, dynamic>.from(metadata['native'] as Map);
      for (final group in native.entries) {
        final spec = nativeTypes[group.key];
        if (spec == null) throw const FormatException('Native group');
        for (final field in (group.value as Map).entries) {
          _setting(spec[field.key], field.value);
        }
      }
      final debug = DebugAppState.fromJson(
        Map<String, dynamic>.from(metadata['debug'] as Map),
      );
      final fingerprints = Map<String, dynamic>.from(metadata['files'] as Map);
      final modifiedAt = Map<String, dynamic>.from(
        metadata['modifiedAt'] as Map,
      ).map((name, value) => MapEntry(name, DateTime.parse(value as String)));
      if (modifiedAt.length != files.length ||
          !modifiedAt.keys.toSet().containsAll(files.keys)) {
        throw const FormatException('File metadata');
      }
      if (fingerprints.length != files.length || files.length > 1000) {
        throw const FormatException('Manifest');
      }
      var total = utf8.encode(jsonEncode(metadata)).length;
      final seen = <String>{};
      for (final entry in files.entries) {
        total += entry.value.length;
        if (total > maxBytes) throw const AppStateException('tooLarge');
        if (!managedFile(entry.key) ||
            !seen.add(entry.key.toLowerCase()) ||
            fingerprints[entry.key] != sha256.convert(entry.value).toString()) {
          throw const FormatException('File');
        }
        _validateFile(entry.key, entry.value);
      }
      return AppStateSnapshot._(
        createdAt: createdAt,
        files: Map.unmodifiable(files),
        preferences: Map.unmodifiable(preferences),
        native: Map.unmodifiable(native),
        debug: debug,
        modifiedAt: Map.unmodifiable(modifiedAt),
      );
    } on AppStateException {
      rethrow;
    } catch (_) {
      throw const AppStateException('invalid');
    }
  }

  static void _setting(String? type, Object? value) {
    final valid = switch (type) {
      'bool' => value is bool,
      'string' =>
        value is String && value.length <= 4096 && !value.contains('\x00'),
      'name' => DebugAppState.validName(value),
      'names' => value is List && value.every(DebugAppState.validName),
      'language' => ['it', 'en', 'es'].contains(value),
      'theme' => value is int && value >= 0 && value <= 1,
      'brightness' || 'retry' => value is int && value >= 0 && value <= 2,
      'icon' || 'legacyTheme' => value is int && value >= 0 && value <= 3,
      'months' => value is int && [1, 3, 6].contains(value),
      'day' => value is int && value >= 1 && value <= 31,
      'number' => value is int && value >= 0 && value <= 8640000000000000,
      'interval' => ['day', 'week', 'month'].contains(value),
      'json' => value is String && jsonDecode(value) is Map,
      _ => false,
    };
    if (!valid) throw const FormatException('Invalid preference');
  }

  static void _validateFile(String name, Uint8List bytes) {
    final content = utf8.decode(bytes);
    if (name == 'whitelist.txt') {
      DebugAppState.decodeNames(
        content
            .split(RegExp(r'\r?\n'))
            .map((line) => line.trim())
            .where((line) => line.isNotEmpty)
            .toList(),
      );
      return;
    }
    final decoded = jsonDecode(content);
    if (name == HistoryStore.whitelistName) {
      final overlay = decoded as Map;
      if (overlay['revision'] is! String ||
          !RegExp(
            r'^[0-9a-f-]+$|^legacy-[0-9]+-[0-9]+$',
          ).hasMatch(overlay['revision'] as String)) {
        throw const FormatException('Whitelist revision');
      }
      final whitelist = DebugAppState.decodeNames(overlay['whitelist']);
      final automatic = DebugAppState.decodeNames(
        overlay['automaticWhitelist'],
      );
      if (!whitelist.containsAll(automatic)) {
        throw const FormatException('Whitelist');
      }
      return;
    }
    if (name != HistoryService.fileName) {
      // Parse the legacy export's structure, including intentionally empty lists.
      final entries = decoded is List
          ? decoded
          : (decoded as Map).values.expand((value) => value as List).toList();
      for (final entry in entries) {
        if (entry is! Map || entry['string_list_data'] is! List) {
          throw const FormatException('Legacy export');
        }
      }
      return;
    }
    final json = decoded as Map;
    DebugAppState.decodeNames(json['historicalFollowers'] ?? []);
    final whitelist = DebugAppState.decodeNames(json['whitelist']);
    final automatic = DebugAppState.decodeNames(
      json['automaticWhitelist'] ?? [],
    );
    if (!whitelist.containsAll(automatic)) {
      throw const FormatException('Whitelist');
    }
    DateTime? previous;
    for (final raw in json['snapshots'] as List) {
      final snapshot = ImportSnapshot.fromJson(
        Map<String, dynamic>.from(raw as Map),
      );
      DebugAppState.decodeUsers(raw['followers']);
      DebugAppState.decodeUsers(raw['following']);
      final day = DateTime(
        snapshot.date.year,
        snapshot.date.month,
        snapshot.date.day,
      );
      if (previous != null && day.isBefore(previous)) {
        throw const FormatException('History order');
      }
      previous = day;
      for (final change in snapshot.usernameChanges.entries) {
        if (!DebugAppState.validName(change.key) ||
            !DebugAppState.validName(change.value)) {
          throw const FormatException('Username change');
        }
      }
      for (final file in (raw['files'] as List? ?? [])) {
        if (file['name'] is! String ||
            !RegExp(
              r'^[a-fA-F0-9]{64}$',
            ).hasMatch(file['fingerprint'] as String)) {
          throw const FormatException('Import file');
        }
        if (file['users'] != null) DebugAppState.decodeUsers(file['users']);
      }
    }
  }
}

/// Serializes against normal imports and keeps a rollback journal until commit.
class AppStateService {
  AppStateService({this.path, MethodChannel? native})
    : _native =
          native ??
          const MethodChannel('com.simpledevperson.instalander/app_state');
  static final instance = AppStateService();
  static const _journalName = '.instalander-state-restore';
  static const _resetName = '.instalander-state-reset';
  static bool hasPendingTransfer(String path) =>
      FileSystemEntity.typeSync('$path/$_journalName', followLinks: false) !=
          FileSystemEntityType.notFound ||
      FileSystemEntity.typeSync('$path/$_resetName', followLinks: false) !=
          FileSystemEntityType.notFound;
  final String? path;
  final MethodChannel _native;
  Future<String> get _path async =>
      path ?? (await getApplicationDocumentsDirectory()).path;

  Future<Object?> _call(String method, [Object? arguments]) async {
    try {
      return await _native.invokeMethod<Object?>(method, arguments);
    } on MissingPluginException {
      if (Platform.isAndroid) rethrow;
      return null;
    }
  }

  Future<AppStateSnapshot> _capture(
    String directory,
    DebugAppState debug,
  ) async {
    final (files, modifiedAt) = await compute(_readFiles, directory);
    final preferences = await SharedPreferences.getInstance();
    await preferences.reload();
    final native = Map<String, dynamic>.from(
      (await _call('capture')) as Map? ?? {},
    );
    return AppStateSnapshot._(
      createdAt: DateTime.now(),
      files: files,
      preferences: {
        for (final key in AppStateArchive.preferenceTypes.keys)
          if (preferences.containsKey(key)) key: preferences.get(key),
      },
      native: native,
      debug: debug,
      modifiedAt: modifiedAt,
    );
  }

  Future<Uint8List> exportState(DebugAppState debug) async {
    late AppStateSnapshot snapshot;
    await HistoryService.write(() async {
      snapshot = await _capture(await _path, debug);
    });
    return compute(AppStateArchive.encode, snapshot);
  }

  Future<bool> saveExport(Uint8List bytes) async {
    final timestamp = DateTime.now()
        .toIso8601String()
        .split('.')
        .first
        .replaceAll(':', '-');
    return await FilePicker.saveFile(
          fileName: 'InstaLander-state-$timestamp.zip',
          bytes: bytes,
          mimeType: 'application/zip',
        ) !=
        null;
  }

  Future<({String name, AppStateSnapshot state})?> pickImport() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['zip'],
      androidOptions: const FilePickerAndroidOptions(
        safOptions: AndroidSAFOptions(
          accessMode: AndroidSAFAccessMode.readOnly,
          grant: AndroidSAFGrant.transient,
          persistGrant: false,
        ),
      ),
    );
    if (file == null) return null;
    if ((file.lengthSync() ?? 0) > AppStateArchive.maxBytes) {
      throw const AppStateException('tooLarge');
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in file.readAsByteStream()) {
      if (bytes.length + chunk.length > AppStateArchive.maxBytes) {
        throw const AppStateException('tooLarge');
      }
      bytes.add(chunk);
    }
    return (
      name: file.name,
      state: await compute(AppStateArchive.decode, bytes.takeBytes()),
    );
  }

  Future<void> restoreState(
    AppStateSnapshot state,
    DebugAppState currentDebug,
  ) => HistoryService.write(() async {
    // Validate again even when a caller retained an earlier decoded snapshot.
    await compute(_validateSnapshot, state);
    final directory = await _path;
    final journal = Directory('$directory/$_journalName');
    if (await FileSystemEntity.type(journal.path, followLinks: false) !=
        FileSystemEntityType.notFound) {
      throw const AppStateException('recovery');
    }
    final before = await _capture(directory, currentDebug);
    try {
      await _writeJournal(journal, before);
    } catch (_) {
      if (await journal.exists()) await journal.delete(recursive: true);
      rethrow;
    }
    try {
      await _call('pause');
      await _writeFiles(directory, state);
      await _writePreferences(state.preferences);
      await _call('restore', state.native);
    } catch (_) {
      // Leave the journal intact if rollback itself fails; startup will retry it.
      await _call('pause');
      await _writeFiles(directory, before);
      await _writePreferences(before.preferences);
      await _call('restore', before.native);
      await journal.delete(recursive: true);
      rethrow;
    }
    await journal.delete(recursive: true);
  });

  Future<DebugAppState?> recover() async {
    final directory = await _path;
    if (await File('$directory/$_resetName').exists()) {
      await clearState();
      return const DebugAppState();
    }
    final journal = Directory('$directory/$_journalName');
    final journalType = await FileSystemEntity.type(
      journal.path,
      followLinks: false,
    );
    if (journalType == FileSystemEntityType.notFound) return null;
    if (journalType != FileSystemEntityType.directory) {
      throw const AppStateException('recovery');
    }
    DebugAppState? recovered;
    await HistoryService.write(() async {
      if (!await File('${journal.path}/ready').exists()) {
        await journal.delete(recursive: true);
        return;
      }
      final metadata = Map<String, dynamic>.from(
        jsonDecode(await File('${journal.path}/manifest.json').readAsString())
            as Map,
      );
      final files = <String, Uint8List>{};
      for (final name in (metadata['files'] as Map).keys.cast<String>()) {
        if (!AppStateArchive.managedFile(name)) {
          throw const AppStateException('invalid');
        }
        files[name] = await File('${journal.path}/data/$name').readAsBytes();
      }
      final before = await compute(_validateRecovery, (metadata, files));
      await _call('pause');
      await _writeFiles(directory, before);
      await _writePreferences(before.preferences);
      await _call('restore', before.native);
      await journal.delete(recursive: true);
      recovered = before.debug;
    });
    return recovered;
  }

  static AppStateSnapshot _validateRecovery(
    (Map<String, dynamic>, Map<String, Uint8List>) input,
  ) => AppStateArchive.validate(input.$1, input.$2);

  /// A durable reset wins over a pending rollback, even after process death.
  Future<void> clearState() => HistoryService.write(() async {
    final directory = await _path;
    final marker = File('$directory/$_resetName');
    await marker.writeAsString('1', flush: true);
    await _call('pause');
    await DataService.clearFilesInDirectory(Directory(directory));
    final preferences = await SharedPreferences.getInstance();
    if (!await preferences.clear()) throw const AppStateException('recovery');
    await _call('restore', <String, dynamic>{});
    final journal = Directory('$directory/$_journalName');
    final type = await FileSystemEntity.type(journal.path, followLinks: false);
    if (type == FileSystemEntityType.directory) {
      await journal.delete(recursive: true);
    } else if (type != FileSystemEntityType.notFound) {
      await File(journal.path).delete();
    }
    await marker.delete();
  });

  static void _validateSnapshot(AppStateSnapshot state) =>
      AppStateArchive.validate(AppStateArchive.manifest(state), state.files);

  static (Map<String, Uint8List>, Map<String, DateTime>) _readFiles(
    String directory,
  ) {
    final files = <String, Uint8List>{};
    final modifiedAt = <String, DateTime>{};
    var total = 0;
    for (final entity in Directory(directory).listSync(followLinks: false)) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      if (!AppStateArchive.managedFile(name)) continue;
      total += entity.lengthSync();
      if (total > AppStateArchive.maxBytes || files.length >= 1000) {
        throw const AppStateException('tooLarge');
      }
      files[name] = entity.readAsBytesSync();
      modifiedAt[name] = entity.lastModifiedSync();
    }
    return (files, modifiedAt);
  }

  static Future<void> _writeJournal(
    Directory journal,
    AppStateSnapshot before,
  ) async {
    await Directory('${journal.path}/data').create(recursive: true);
    for (final file in before.files.entries) {
      await File(
        '${journal.path}/data/${file.key}',
      ).writeAsBytes(file.value, flush: true);
    }
    await File(
      '${journal.path}/manifest.json',
    ).writeAsString(await compute(_journalManifest, before), flush: true);
    await File('${journal.path}/ready').writeAsString('1', flush: true);
  }

  static String _journalManifest(AppStateSnapshot state) =>
      jsonEncode(AppStateArchive.manifest(state));

  static Future<void> _writeFiles(
    String directory,
    AppStateSnapshot state,
  ) async {
    for (final name in state.files.keys) {
      final type = await FileSystemEntity.type(
        '$directory/$name',
        followLinks: false,
      );
      if (type != FileSystemEntityType.notFound &&
          type != FileSystemEntityType.file) {
        throw const AppStateException('invalid');
      }
    }
    for (final entity in Directory(directory).listSync(followLinks: false)) {
      if (entity is File &&
          AppStateArchive.managedFile(entity.uri.pathSegments.last)) {
        await entity.delete();
      }
    }
    for (final file in state.files.entries) {
      // Names have already passed the strict basename allowlist.
      final restored = await File(
        '$directory/${file.key}',
      ).writeAsBytes(file.value, flush: true);
      await restored.setLastModified(state.modifiedAt[file.key]!);
    }
  }

  static Future<void> _writePreferences(Map<String, dynamic> values) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.reload();
    for (final key in AppStateArchive.preferenceTypes.keys) {
      if (!values.containsKey(key) && !await preferences.remove(key)) {
        throw const AppStateException('write');
      }
    }
    for (final entry in values.entries) {
      final value = entry.value;
      final saved = switch (value) {
        bool value => await preferences.setBool(entry.key, value),
        int value => await preferences.setInt(entry.key, value),
        String value => await preferences.setString(entry.key, value),
        List value => await preferences.setStringList(
          entry.key,
          value.cast<String>(),
        ),
        _ => false,
      };
      if (!saved) throw const AppStateException('write');
    }
  }
}
