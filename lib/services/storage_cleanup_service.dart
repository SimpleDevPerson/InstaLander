import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_state_service.dart';
import 'data_service.dart';
import 'history_service.dart';
import 'history_store.dart';

class StorageBreakdown {
  const StorageBreakdown({
    required this.importedBytes,
    required this.cacheBytes,
    required this.hasImports,
  });
  final int importedBytes;
  final int cacheBytes;
  final bool hasImports;
  int get diskBytes => importedBytes + cacheBytes;
}

class StorageAssessment {
  const StorageAssessment(this.bytes, this.oldImports);
  final int bytes;
  final int oldImports;
  double get megabytes => bytes / (1024 * 1024);
}

class StorageCleanupResult {
  const StorageCleanupResult(this.removedImports, this.freedBytes);
  final int removedImports;
  final int freedBytes;
}

class StorageCleanupService {
  StorageCleanupService({
    this.path,
    DateTime Function()? now,
    this.thresholdBytes = 50 * 1024 * 1024,
  }) : _now = now ?? DateTime.now;
  static final instance = StorageCleanupService();
  static const automaticKey = 'storage_auto_cleanup';
  static const _lastPromptKey = 'storage_cleanup_last_prompt';
  final String? path;
  final DateTime Function() _now;
  final int thresholdBytes;
  DateTime? _lastScan;
  bool _running = false;
  void dataChanged() => _lastScan = null;

  Future<String> get _path async =>
      path ?? (await getApplicationDocumentsDirectory()).path;

  DateTime get cutoff {
    final now = _now();
    final year = now.year - 1;
    return DateTime(
      year,
      now.month,
      min(now.day, DateTime(year, now.month + 1, 0).day),
    );
  }

  Future<bool> automaticEnabled() async =>
      (await SharedPreferences.getInstance()).getBool(automaticKey) ?? false;

  Future<void> setAutomatic(bool enabled) async {
    if (!await (await SharedPreferences.getInstance()).setBool(
      automaticKey,
      enabled,
    )) {
      throw StateError('Cannot save storage preference');
    }
  }

  Future<StorageAssessment?> inspect({bool force = false}) async {
    if (!force &&
        _lastScan != null &&
        _now().difference(_lastScan!) >= Duration.zero &&
        _now().difference(_lastScan!) < const Duration(hours: 1)) {
      return null;
    }
    _lastScan = _now();
    final directory = await _path;
    final bytes = await compute(_measure, directory);
    if (bytes < thresholdBytes) return null;
    final count = await HistoryService.cleanupCandidateCount(
      cutoff,
      path: directory,
    );
    if (count == 0) return null;
    return StorageAssessment(bytes, count);
  }

  Future<StorageAssessment> usage() async {
    final directory = await _path;
    return StorageAssessment(
      await compute(_measure, directory),
      await HistoryService.cleanupCandidateCount(cutoff, path: directory),
    );
  }

  Future<StorageBreakdown> breakdown() async =>
      compute(_breakdown, await _path);

  static StorageBreakdown _breakdown(String path) {
    var imports = 0;
    var cache = 0;
    var hasImports = false;
    for (final entity in Directory(path).listSync(followLinks: false)) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      if (_legacy(name) || name == HistoryService.fileName) {
        imports += entity.lengthSync();
        hasImports = true;
      } else if (name == HistoryStore.currentName ||
          name == '${HistoryStore.currentName}.tmp') {
        cache += entity.lengthSync();
      }
    }
    return StorageBreakdown(
      importedBytes: imports,
      cacheBytes: cache,
      hasImports: hasImports,
    );
  }

  Future<void> clearDerivedCache() async {
    final path = await _path;
    await HistoryService.write(() async {
      if (AppStateService.hasPendingTransfer(path)) {
        throw StateError('State recovery pending');
      }
      for (final name in [
        HistoryStore.currentName,
        '${HistoryStore.currentName}.tmp',
      ]) {
        final file = File('$path/$name');
        if (await file.exists()) await file.delete();
      }
    });
  }

  Future<void> clearImports() async {
    final path = await _path;
    await HistoryService.write(() async {
      if (AppStateService.hasPendingTransfer(path)) {
        throw StateError('State recovery pending');
      }
      // Remove legacy sources before history, avoiding resurrection after an
      // interrupted cleanup. Preserve the latest whitelist independently.
      final whitelist = await DataService.loadWhitelist(path: path);
      final pending = File('$path/whitelist.txt.tmp');
      await pending.writeAsString(whitelist.join('\n'), flush: true);
      await pending.rename('$path/whitelist.txt');
      for (final entity in Directory(path).listSync(followLinks: false)) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.last;
        if (_legacy(name) ||
            name == HistoryStore.currentName ||
            name == '${HistoryStore.currentName}.tmp' ||
            name == '${HistoryService.fileName}.tmp') {
          await entity.delete();
        }
      }
      for (final name in [
        HistoryService.fileName,
        HistoryStore.whitelistName,
        '${HistoryStore.whitelistName}.tmp',
      ]) {
        final file = File('$path/$name');
        if (await file.exists()) await file.delete();
      }
    });
    dataChanged();
  }

  Future<StorageAssessment?> promptAssessment() async {
    final preferences = await SharedPreferences.getInstance();
    final last = preferences.getInt(_lastPromptKey);
    if (last != null &&
        _now().millisecondsSinceEpoch - last >= 0 &&
        _now().millisecondsSinceEpoch - last <
            const Duration(days: 7).inMilliseconds) {
      return null;
    }
    return inspect();
  }

  Future<void> markPromptShown() async {
    await (await SharedPreferences.getInstance()).setInt(
      _lastPromptKey,
      _now().millisecondsSinceEpoch,
    );
  }

  Future<bool> runAutomatic({bool force = false}) async {
    if (_running) return false;
    _running = true;
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.reload();
      if (!(preferences.getBool(automaticKey) ?? false)) return false;
      if (await inspect(force: force) == null) return false;
      await clean();
      return true;
    } finally {
      _running = false;
    }
  }

  Future<StorageCleanupResult> clean() async {
    final directory = await _path;
    final before = await compute(_measure, directory);
    final removed = await HistoryService.pruneHistory(cutoff, path: directory);
    await HistoryService.write(() async {
      await compute(_removeRedundantFiles, directory);
    });
    final after = await compute(_measure, directory);
    _lastScan = _now();
    return StorageCleanupResult(removed, max(0, before - after));
  }

  static bool _legacy(String name) =>
      name.toLowerCase().endsWith('.json') &&
      (name.toLowerCase().startsWith('followers') ||
          name.toLowerCase().startsWith('following'));

  static int _measure(String path) {
    if (AppStateService.hasPendingTransfer(path)) return 0;
    var bytes = 0;
    for (final entity in Directory(path).listSync(followLinks: false)) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      if (_legacy(name) ||
          name == HistoryService.fileName ||
          name == HistoryStore.currentName ||
          name == HistoryStore.whitelistName ||
          name == 'whitelist.txt') {
        bytes += entity.lengthSync();
      }
    }
    return bytes;
  }

  static void _removeRedundantFiles(String path) {
    if (AppStateService.hasPendingTransfer(path)) return;
    if (!File('$path/${HistoryService.fileName}').existsSync()) return;
    for (final entity in Directory(path).listSync(followLinks: false)) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      if (_legacy(name) ||
          name == HistoryStore.currentName ||
          name == 'whitelist.txt') {
        entity.deleteSync();
      }
    }
  }
}
