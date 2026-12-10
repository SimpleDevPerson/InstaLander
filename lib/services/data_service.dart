import 'dart:convert';
import 'dart:io';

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
import 'history_service.dart';

Map<String, List<int>> _decodeInstagramArchive(
  List<int> bytes, {
  int? maxExpandedBytes,
}) {
  final files = <String, List<int>>{};
  var expandedBytes = 0;
  final archive = ZipDecoder().decodeBytes(bytes);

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
    if (maxExpandedBytes != null && expandedBytes > maxExpandedBytes) {
      throw FormatException(AppStrings.current.driveTooLarge);
    }
    final content = entry.readBytes();
    if (content == null) {
      throw FormatException(
        AppStrings.current.unreadableArchiveFile((name).toString()),
      );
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
  return _decodeInstagramArchive(request.$1, maxExpandedBytes: request.$3);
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
      final state =
          jsonDecode(historyFile.readAsStringSync()) as Map<String, dynamic>;
      final snapshots = state['snapshots'] as List;
      final latest = snapshots.isEmpty
          ? null
          : ImportSnapshot.fromJson(
              snapshots.last as Map<String, dynamic>,
              includeFiles: false,
            );
      return AppDataSnapshot(
        followers: latest?.followers ?? const {},
        following: latest?.following ?? const {},
        whitelist:
            whitelistOverride ?? Set<String>.from(state['whitelist'] as List),
        hasFollowersFile: latest?.hasFollowers ?? false,
        hasFollowingFile: latest?.hasFollowing ?? false,
        sort: sort,
        followerSnapshotCount: snapshots
            .where((snapshot) => snapshot['followersImported'] as bool)
            .length,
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

  static Future<void> clearAppData() => HistoryService.write(_clearAppData);

  static Future<void> _clearAppData() async {
    final directory = await getApplicationDocumentsDirectory();
    await for (final entity in directory.list()) {
      if (entity is! File) continue;

      final name = entity.uri.pathSegments.last.toLowerCase();
      if (name.endsWith('.json') ||
          name == '${HistoryService.fileName}.tmp' ||
          name == _whitelistFile) {
        await entity.delete();
      }
    }
  }

  // Load users from JSON files matching pattern
  static Future<Map<String, InstagramUser>> loadUsersFromFiles({
    required String prefix,
    required String label,
  }) async {
    final Map<String, InstagramUser> usersMap = {};
    final directory = await getApplicationDocumentsDirectory();
    int filesFound = 0;
    int totalUsersParsed = 0;

    try {
      final files = (await directory.list().toList())
          .where(
            (f) =>
                f is File &&
                f.uri.pathSegments.last.toLowerCase().startsWith(
                  prefix.toLowerCase(),
                ) &&
                f.path.toLowerCase().endsWith('.json'),
          )
          .cast<File>()
          .toList();

      filesFound = files.length;

      if (files.isEmpty) {
        debugPrint('❌ Nessun file trovato per: $prefix*.json');
        return usersMap;
      }

      for (final file in files) {
        debugPrint('Leggendo file: ${file.path}...');
        try {
          final content = await file.readAsString();
          final parsedUsers = await compute(parseUsersJson, content);
          usersMap.addAll(parsedUsers);
          totalUsersParsed += parsedUsers.length;
        } catch (e) {
          debugPrint('   -> Errore parsing file ${file.path}: $e');
        }
      }
      debugPrint(
        '✅ TOTALE $label: $filesFound file, ${usersMap.length} utenti unici (parsati: $totalUsersParsed)',
      );
    } catch (e) {
      debugPrint('Errore durante caricamento $label: $e');
    }

    return usersMap;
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
      content[file.name] = await file.readAsBytes();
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
    final Uint8List bytes = await archiveFile.readAsBytes();
    final extractedFiles = await extractArchiveFiles(bytes);
    if (mode == ArchiveImportMode.followersOnly) {
      extractedFiles.removeWhere((name, _) => !name.startsWith('followers'));
    }
    await HistoryService.importFiles(
      extractedFiles,
      date: exportDate ?? DateTime.now(),
      restartHistory: mode == ArchiveImportMode.restart,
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

  // Load whitelist
  static Future<Set<String>> loadWhitelist() async {
    final directory = await getApplicationDocumentsDirectory();
    final state = File('${directory.path}/${HistoryService.fileName}');
    if (await state.exists()) {
      return Set<String>.from(
        jsonDecode(await state.readAsString())['whitelist'] as List,
      );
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
    final data =
        jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
    data['whitelist'] = whitelist.toList();
    final automatic = data['automaticWhitelist'] as List?;
    if (automatic != null) {
      data['automaticWhitelist'] = automatic.where(whitelist.contains).toList();
    }
    final pending = File('$path.tmp');
    pending.writeAsStringSync(jsonEncode(data), flush: true);
    pending.renameSync(path);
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

  // Count JSON files with given prefix
  static Future<int> countFilesWithPrefix(String prefix) async {
    final directory = await getApplicationDocumentsDirectory();

    try {
      final files = (await directory.list().toList())
          .where(
            (f) =>
                f is File &&
                f.uri.pathSegments.last.toLowerCase().startsWith(
                  prefix.toLowerCase(),
                ) &&
                f.path.toLowerCase().endsWith('.json'),
          )
          .cast<File>()
          .toList();
      return files.length;
    } catch (e) {
      return 0;
    }
  }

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
