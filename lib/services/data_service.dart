import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:android_file_picker/android_file_picker.dart';
import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../l10n/app_strings.dart';
import '../models/import_snapshot.dart';
import '../models/user.dart';
import '../models/username_change.dart';
import 'app_state_service.dart';
import 'history_service.dart';
import 'history_store.dart';

Map<String, List<int>> _decodeInstagramArchive(
  List<int> bytes, {
  int maxExpandedBytes = DataService.maxImportBytes,
}) {
  if (bytes.length > DataService.maxImportBytes) {
    throw FormatException(AppStrings.current.driveTooLarge);
  }
  final files = <String, List<int>>{};
  var expandedBytes = 0;
  final directory = ZipDirectory()..read(InputMemoryStream(bytes));
  if (directory.fileHeaders.length > 10000) {
    throw FormatException(AppStrings.current.driveTooLarge);
  }
  final names = <String>{};
  for (final header in directory.fileHeaders) {
    if (((header.externalFileAttributes >> 16) & 0xf000) == 0xa000) {
      throw FormatException(
        AppStrings.current.unreadableArchiveFile(header.filename),
      );
    }
    final name = header.filename.split(RegExp(r'[/\\]')).last.toLowerCase();
    if (name.endsWith('.json') &&
        (name.startsWith('followers') || name.startsWith('following'))) {
      if (!names.add(name)) {
        throw FormatException(AppStrings.current.duplicateArchiveFile(name));
      }
      expandedBytes += header.uncompressedSize;
      if (expandedBytes > maxExpandedBytes) {
        throw FormatException(AppStrings.current.driveTooLarge);
      }
    }
  }
  expandedBytes = 0;
  final archive = ZipDecoder().decodeBytes(bytes, verify: true);

  for (final entry in archive) {
    if (!entry.isFile) continue;

    final name = entry.name.split(RegExp(r'[/\\]')).last.toLowerCase();
    if (!name.endsWith('.json') ||
        !(name.startsWith('followers') || name.startsWith('following'))) {
      continue;
    }

    if (files.containsKey(name)) {
      throw FormatException(
        AppStrings.current.duplicateArchiveFile((name).toString()),
      );
    }

    expandedBytes += entry.size;
    if (expandedBytes > maxExpandedBytes) {
      throw FormatException(AppStrings.current.driveTooLarge);
    }
    final content = entry.readBytes();
    if (content == null) {
      throw FormatException(
        AppStrings.current.unreadableArchiveFile((name).toString()),
      );
    }
    expandedBytes += content.length - entry.size;
    if (expandedBytes > maxExpandedBytes) {
      throw FormatException(AppStrings.current.driveTooLarge);
    }
    files[name] = content;
  }

  if (files.isEmpty) {
    throw FormatException(AppStrings.current.noArchiveFiles);
  }

  return files;
}

Map<String, List<int>> _decodeLocalizedArchive(
  (List<int>, String, int?) request,
) {
  AppStrings.useLanguage(request.$2);
  return _decodeInstagramArchive(
    request.$1,
    maxExpandedBytes: request.$3 ?? DataService.maxImportBytes,
  );
}

/// A complete startup result, prepared off the UI isolate.
class AppDataSnapshot {
  AppDataSnapshot({
    required Map<String, InstagramUser> followers,
    required Map<String, InstagramUser> following,
    required Set<String> whitelist,
    required this.hasFollowersFile,
    required this.hasFollowingFile,
    required this.sort,
    this.followerSnapshotCount = 0,
  }) : followers = Map.unmodifiable(followers),
       following = Map.unmodifiable(following),
       whitelist = Set.unmodifiable(whitelist) {
    nonFollowers = List.unmodifiable(
      DataService.computeNonFollowers(followers, following, whitelist),
    );
    sortedNonFollowers = List.unmodifiable(
      DataService.sortUsers(nonFollowers, sort),
    );
    stats = Map.unmodifiable(
      DataService.getStats(followers, following, whitelist),
    );
  }

  final Map<String, InstagramUser> followers;
  final Map<String, InstagramUser> following;
  final Set<String> whitelist;
  final bool hasFollowersFile;
  final bool hasFollowingFile;
  final SortOption sort;
  final int followerSnapshotCount;
  late final List<InstagramUser> nonFollowers;
  late final List<InstagramUser> sortedNonFollowers;
  late final Map<String, int> stats;
}

class DataService {
  static const maxImportBytes = 128 * 1024 * 1024;

  static Future<String> dataRevision() async {
    final directory = await getApplicationDocumentsDirectory();
    return compute(_dataRevision, directory.path);
  }

  static String _dataRevision(String path) {
    final history = File('$path/${HistoryService.fileName}');
    if (history.existsSync()) {
      final overlay = File('$path/${HistoryStore.whitelistName}');
      return '${HistoryStore.revisionSync(history)}:${overlay.existsSync() ? overlay.readAsStringSync() : ''}';
    }
    final files = Directory(path).listSync().whereType<File>().where((file) {
      final name = file.uri.pathSegments.last.toLowerCase();
      return name == _whitelistFile ||
          (name.endsWith('.json') &&
              (name.startsWith('followers') || name.startsWith('following')));
    }).toList()..sort((a, b) => a.path.compareTo(b.path));
    return files
        .map((file) {
          final stat = file.statSync();
          return '${file.path}:${stat.modified.microsecondsSinceEpoch}:${stat.size}';
        })
        .join('|');
  }

  // Imports need only temporary read access to documents selected by the user.
  static const _importPickerOptions = FilePickerAndroidOptions(
    safOptions: AndroidSAFOptions(
      accessMode: AndroidSAFAccessMode.readOnly,
      grant: AndroidSAFGrant.transient,
      persistGrant: false,
    ),
  );
  static const String _whitelistFile = 'whitelist.txt';
  static const _fileMetadata = MethodChannel(
    'com.simpledevperson.instalander/file_metadata',
  );

  /// Uses original file metadata, never the import cache or follow timestamps.
  /// All selected files must have metadata and share the same calendar day.
  static Future<DateTime?> jsonFilesCreationDate(
    List<PlatformFile> files,
  ) async {
    if (files.isEmpty) return null;
    DateTime? commonDate;
    for (final file in files) {
      try {
        final uri = file is AndroidPlatformFile
            ? file.safHandle?.uri
            : file.uri;
        if (uri == null) return null;
        final milliseconds = await _fileMetadata.invokeMethod<int>(
          'creationDate',
          uri.toString(),
        );
        if (milliseconds == null || milliseconds <= 0) return null;
        final date = DateTime.fromMillisecondsSinceEpoch(milliseconds);
        final day = DateTime(date.year, date.month, date.day);
        if (commonDate != null && commonDate != day) return null;
        commonDate = day;
      } on PlatformException {
        return null;
      } on MissingPluginException {
        return null;
      }
    }
    return commonDate;
  }

  static Future<AppDataSnapshot> loadAppData({
    SortOption sort = SortOption.dateDesc,
    Set<String>? whitelist,
  }) async {
    final directory = await getApplicationDocumentsDirectory();
    return compute(loadAppDataFromDirectory, (
      directory.path,
      sort,
      whitelist == null ? null : Set<String>.of(whitelist),
    ));
  }

  static AppDataSnapshot loadAppDataFromDirectory(
    (String, SortOption, Set<String>?) request,
  ) {
    final (path, sort, whitelistOverride) = request;
    final historyFile = File('$path/${HistoryService.fileName}');
    if (historyFile.existsSync()) {
      // Do not fall back to stale exports when the history is unreadable.
      final state = HistoryStore.currentSync(historyFile);
      final latest = state['latest'] == null
          ? null
          : ImportSnapshot.fromJson(
              state['latest'] as Map<String, dynamic>,
              includeFiles: false,
            );
      return AppDataSnapshot(
        followers: latest?.followers ?? const {},
        following: latest?.following ?? const {},
        whitelist:
            whitelistOverride ??
            Set<String>.from(
              HistoryStore.whitelistSync(historyFile, state)['whitelist']
                  as List,
            ),
        hasFollowersFile: latest?.hasFollowers ?? false,
        hasFollowingFile: latest?.hasFollowing ?? false,
        sort: sort,
        followerSnapshotCount: state['followerSnapshotCount'] as int,
      );
    }
    final followers = <String, InstagramUser>{};
    final following = <String, InstagramUser>{};
    final whitelist = whitelistOverride ?? <String>{};
    var hasFollowersFile = false;
    var hasFollowingFile = false;

    // File IO is synchronous only inside this worker isolate. One directory
    // scan supplies both file-presence flags and the files to parse.
    try {
      for (final entity in Directory(path).listSync(followLinks: false)) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.last.toLowerCase();
        if (name == _whitelistFile && whitelistOverride == null) {
          try {
            whitelist.addAll(
              entity
                  .readAsLinesSync()
                  .map((line) => line.trim())
                  .where((line) => line.isNotEmpty),
            );
          } catch (error) {
            debugPrint('Errore lettura whitelist: $error');
          }
          continue;
        }
        if (!name.endsWith('.json')) continue;
        final isFollowers = name.startsWith('followers');
        final isFollowing = name.startsWith('following');
        if (!isFollowers && !isFollowing) continue;
        if (isFollowers) hasFollowersFile = true;
        if (isFollowing) hasFollowingFile = true;
        try {
          final users = parseUsersJson(entity.readAsStringSync());
          (isFollowers ? followers : following).addAll(users);
        } catch (error) {
          debugPrint('Errore parsing file ${entity.path}: $error');
        }
      }
    } catch (error) {
      debugPrint('Errore durante caricamento dati: $error');
    }
    return AppDataSnapshot(
      followers: followers,
      following: following,
      whitelist: whitelist,
      hasFollowersFile: hasFollowersFile,
      hasFollowingFile: hasFollowingFile,
      sort: sort,
    );
  }

  static List<InstagramUser> sortUsers(
    List<InstagramUser> users,
    SortOption sort,
  ) {
    final result = List<InstagramUser>.of(users);
    switch (sort) {
      case SortOption.dateDesc:
        result.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      case SortOption.dateAsc:
        result.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      case SortOption.alphaAsc:
        result.sort(
          (a, b) =>
              a.username.toLowerCase().compareTo(b.username.toLowerCase()),
        );
      case SortOption.alphaDesc:
        result.sort(
          (a, b) =>
              b.username.toLowerCase().compareTo(a.username.toLowerCase()),
        );
    }
    return result;
  }

  static Future<void> clearAppData() => AppStateService.instance.clearState();

  /// Called only while AppStateService holds the history lock and reset marker.
  static Future<void> clearFilesInDirectory(Directory directory) async {
    await for (final entity in directory.list()) {
      if (entity is! File) continue;

      final name = entity.uri.pathSegments.last.toLowerCase();
      if (name.endsWith('.json') ||
          name == '${HistoryService.fileName}.tmp' ||
          name == HistoryStore.currentName ||
          name == '${HistoryStore.currentName}.tmp' ||
          name == '${HistoryStore.whitelistName}.tmp' ||
          name == '$_whitelistFile.tmp' ||
          name == _whitelistFile) {
        await entity.delete();
      }
    }
  }

  static Map<String, InstagramUser> parseUsersJson(String content) {
    final users = <String, InstagramUser>{};
    final entries = _extractUserEntries(json.decode(content));
    for (final entry in entries) {
      try {
        final user = InstagramUser.fromJson(entry);
        if (user.username.isNotEmpty) users[user.username] = user;
      } catch (_) {
        // A malformed entry must not discard valid profiles from the file.
      }
    }
    return users;
  }

  // Extract user entries from various Instagram JSON structures
  static List<dynamic> _extractUserEntries(dynamic jsonData) {
    final items = <dynamic>[];

    if (jsonData is List) {
      items.addAll(jsonData);
    } else if (jsonData is Map) {
      // Handle Instagram export formats:
      // 1. { "relationships_following": [...] }
      // 2. { "relationships_followers": [...] }
      // 3. { "following": [...], "followers": [...] }
      // 4. Direct arrays in values

      for (final entry in jsonData.entries) {
        final value = entry.value;
        if (value is List) {
          items.addAll(value);
        } else if (value is Map) {
          // Nested structure like { "string_list_data": [...] }
          for (final nestedValue in value.values) {
            if (nestedValue is List) {
              items.addAll(nestedValue);
            }
          }
        }
      }
    }

    return items;
  }

  // Save uploaded JSON files
  static Future<void> saveJsonFiles(
    List<PlatformFile> files, {
    DateTime? exportDate,
    bool autoWhitelistOnImport = true,
    ResolveUsernameChanges? resolveUsernameChanges,
  }) async {
    if (files.isEmpty) return;
    final content = <String, List<int>>{};
    for (final file in files) {
      final used = content.values.fold<int>(
        0,
        (total, bytes) => total + bytes.length,
      );
      content[file.name] = await readImportFile(
        file,
        limit: maxImportBytes - used,
      );
    }
    await HistoryService.importFiles(
      content,
      date: exportDate ?? DateTime.now(),
      autoWhitelistOnImport: autoWhitelistOnImport,
      resolveUsernameChanges: resolveUsernameChanges,
    );
  }

  static Future<void> saveInstagramArchive(
    PlatformFile archiveFile, {
    DateTime? exportDate,
    ArchiveImportMode mode = ArchiveImportMode.all,
    bool autoWhitelistOnImport = true,
    ResolveUsernameChanges? resolveUsernameChanges,
  }) async {
    final Uint8List bytes = await readImportFile(archiveFile);
    final extractedFiles = await extractArchiveFiles(bytes);
    if (mode == ArchiveImportMode.followersOnly) {
      extractedFiles.removeWhere((name, _) => !name.startsWith('followers'));
    }
    await HistoryService.importFiles(
      extractedFiles,
      date: exportDate ?? DateTime.now(),
      restartHistory: mode == ArchiveImportMode.restart,
      completeExport: true,
      autoWhitelistOnImport: autoWhitelistOnImport,
      resolveUsernameChanges: resolveUsernameChanges,
    );
  }

  static Future<Map<String, List<int>>> extractArchiveFiles(
    Uint8List bytes, {
    int? maxExpandedBytes,
  }) => compute(_decodeLocalizedArchive, (
    bytes,
    AppStrings.current.localeName,
    maxExpandedBytes,
  ));

  static Future<Uint8List> readImportFile(
    PlatformFile file, {
    int limit = maxImportBytes,
  }) async {
    final length = file.lengthSync();
    if (length != null && length > limit) {
      throw FormatException(AppStrings.current.driveTooLarge);
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in file.readAsByteStream()) {
      if (bytes.length + chunk.length > limit) {
        throw FormatException(AppStrings.current.driveTooLarge);
      }
      bytes.add(chunk);
    }
    return bytes.takeBytes();
  }

  // Load whitelist
  static Future<Set<String>> loadWhitelist({String? path}) async {
    final directory = path == null
        ? await getApplicationDocumentsDirectory()
        : Directory(path);
    final state = File('${directory.path}/${HistoryService.fileName}');
    if (await state.exists()) {
      return compute(_readHistoryWhitelist, state.path);
    }
    final file = File('${directory.path}/$_whitelistFile');
    final whitelist = <String>{};

    if (await file.exists()) {
      try {
        final content = await file.readAsString();
        for (final line in content.split('\n')) {
          final name = line.trim();
          if (name.isNotEmpty) {
            whitelist.add(name);
          }
        }
        debugPrint('✅ Caricati ${whitelist.length} profili dalla whitelist.');
      } catch (e) {
        debugPrint('❌ Errore lettura whitelist: $e');
      }
    }
    return whitelist;
  }

  static Set<String> _readHistoryWhitelist(String path) => Set<String>.from(
    HistoryStore.whitelistSync(File(path))['whitelist'] as List,
  );

  /// Read-modify-write under the shared history lock, never a stale UI snapshot.
  static Future<Set<String>> updateWhitelist({
    Set<String> add = const {},
    Set<String> remove = const {},
    bool clear = false,
  }) async {
    final additions = Set<String>.of(add);
    final removals = Set<String>.of(remove);
    late Set<String> updated;
    await HistoryService.write(() async {
      updated = clear ? <String>{} : await loadWhitelist();
      updated
        ..removeAll(removals)
        ..addAll(additions);
      await _saveWhitelist(updated);
    });
    return updated;
  }

  // Save whitelist
  static Future<void> saveWhitelist(Set<String> whitelist) {
    final copy = Set<String>.of(whitelist);
    return HistoryService.write(() => _saveWhitelist(copy));
  }

  static Future<void> _saveWhitelist(Set<String> whitelist) async {
    final directory = await getApplicationDocumentsDirectory();
    final state = File('${directory.path}/${HistoryService.fileName}');
    if (await state.exists()) {
      await compute(_saveHistoryWhitelist, (state.path, whitelist));
      return;
    }
    final file = File('${directory.path}/$_whitelistFile');

    final content = whitelist.map((u) => '$u\n').join();
    await file.writeAsString(content);
  }

  static void _saveHistoryWhitelist((String, Set<String>) update) {
    final (path, whitelist) = update;
    final history = File(path);
    final data = HistoryStore.whitelistSync(history);
    data['whitelist'] = whitelist.toList();
    final automatic = data['automaticWhitelist'] as List?;
    if (automatic != null) {
      data['automaticWhitelist'] = automatic.where(whitelist.contains).toList();
    }
    HistoryStore.atomicWriteSync(
      File('${history.parent.path}/${HistoryStore.whitelistName}'),
      data,
    );
  }

  // Pick JSON files
  static Future<List<PlatformFile>?> pickJsonFiles() async {
    final files = await FilePicker.pickFiles(
      androidOptions: _importPickerOptions,
      type: FileType.custom,
      allowedExtensions: ['json'],
      dialogTitle: AppStrings.current.pickJsonTitle,
    );

    return files.isEmpty ? null : files;
  }

  static Future<PlatformFile?> pickInstagramArchive() async {
    return FilePicker.pickFile(
      androidOptions: _importPickerOptions,
      type: FileType.custom,
      allowedExtensions: ['zip'],
      dialogTitle: AppStrings.current.pickArchiveTitle,
    );
  }

  static Future<List<PlatformFile>> pickInstagramFiles() =>
      FilePicker.pickFiles(
        androidOptions: _importPickerOptions,
        type: FileType.custom,
        allowedExtensions: ['json', 'zip'],
        dialogTitle: AppStrings.current.pickInstagramFilesTitle,
      );

  @visibleForTesting
  static Map<String, List<int>> decodeInstagramArchive(List<int> bytes) =>
      _decodeInstagramArchive(bytes);

  // Compute non-followers
  static List<InstagramUser> computeNonFollowers(
    Map<String, InstagramUser> followers,
    Map<String, InstagramUser> following,
    Set<String> whitelist,
  ) {
    return following.values
        .where(
          (user) =>
              !followers.containsKey(user.username) &&
              !whitelist.contains(user.username),
        )
        .toList();
  }

  // Get summary stats
  static Map<String, int> getStats(
    Map<String, InstagramUser> followers,
    Map<String, InstagramUser> following,
    Set<String> whitelist,
  ) {
    var notFollowingBack = 0;
    var visibleCount = 0;
    for (final username in following.keys) {
      if (followers.containsKey(username) ||
          InstagramUser.isExportArtifact(username)) {
        continue;
      }
      notFollowingBack++;
      if (!whitelist.contains(username)) visibleCount++;
    }

    return {
      'following': following.length,
      'followers': followers.length,
      'whitelist': whitelist
          .where((username) => !InstagramUser.isExportArtifact(username))
          .length,
      'notFollowingBackTotal': notFollowingBack,
      'visibleCount': visibleCount,
    };
  }
}
