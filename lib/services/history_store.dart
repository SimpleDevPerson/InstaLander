import 'dart:convert';
import 'dart:io';

/// Small derived current-state cache and transactional whitelist overlay.
/// Both are bound to an immutable history revision, so an interrupted import
/// or a restored backup cannot apply an overlay to a different history.
class HistoryStore {
  static const currentName = 'import_current.cache';
  static const whitelistName = 'whitelist_state.json';

  static String revisionSync(File history) {
    final handle = history.openSync();
    late String header;
    try {
      header = ascii.decode(handle.readSync(128), allowInvalid: true);
    } finally {
      handle.closeSync();
    }
    final revision = RegExp(r'^\{"revision":"([0-9a-f-]+)"').firstMatch(header);
    if (revision != null) return revision[1]!;
    final stat = history.statSync();
    return 'legacy-${stat.modified.microsecondsSinceEpoch}-${stat.size}';
  }

  static Map<String, dynamic> currentSync(File history) {
    final revision = revisionSync(history);
    final cache = File('${history.parent.path}/$currentName');
    try {
      final saved =
          jsonDecode(cache.readAsStringSync()) as Map<String, dynamic>;
      if (saved['revision'] == revision) return saved;
    } on FileSystemException {
      // Missing caches are rebuilt from the authoritative history.
    } on FormatException {
      // A damaged derived cache must never prevent access to the history.
    } on TypeError {
      // Older/incompatible caches can also be rebuilt.
    }
    final state =
        jsonDecode(history.readAsStringSync()) as Map<String, dynamic>;
    final snapshots = state['snapshots'] as List;
    final current = <String, dynamic>{
      'revision': revision,
      'latest': snapshots.lastOrNull,
      'followerSnapshotCount': snapshots
          .where((s) => s['followersImported'] == true)
          .length,
      'whitelist': state['whitelist'],
      'automaticWhitelist': state['automaticWhitelist'] ?? [],
      'historicalFollowers': state['historicalFollowers'] ?? [],
    };
    try {
      atomicWriteSync(cache, current);
    } on FileSystemException {
      // This cache is optional; the real state has already been read.
    }
    return current;
  }

  static Map<String, dynamic> whitelistSync(File history, [Map? fallback]) {
    final revision = revisionSync(history);
    final overlay = File('${history.parent.path}/$whitelistName');
    if (overlay.existsSync()) {
      final saved =
          jsonDecode(overlay.readAsStringSync()) as Map<String, dynamic>;
      if (saved['revision'] == revision) return saved;
    }
    final base = fallback ?? currentSync(history);
    return {
      'revision': revision,
      'whitelist': base['whitelist'],
      'automaticWhitelist': base['automaticWhitelist'] ?? [],
    };
  }

  static void atomicWriteSync(File target, Map<String, dynamic> data) {
    final pending = File('${target.path}.tmp');
    pending.writeAsStringSync(jsonEncode(data), flush: true);
    pending.renameSync(target.path);
  }
}
