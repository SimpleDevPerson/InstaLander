import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/import_snapshot.dart';
import '../models/username_change.dart';
import 'google_drive_service.dart';
import 'history_service.dart';
import 'reminder_service.dart';
import 'storage_cleanup_service.dart';

enum DriveSyncInterval { day, week, month }

class DriveSyncSettings {
  const DriveSyncSettings({
    this.enabled = false,
    this.background = false,
    this.interval = DriveSyncInterval.day,
    this.email,
    this.lastCheck = 0,
    this.status = 'idle',
  });
  factory DriveSyncSettings.fromMap(Map data) => DriveSyncSettings(
    enabled: data['enabled'] == true,
    background: data['background'] == true,
    interval: DriveSyncInterval.values.firstWhere(
      (item) => item.name == data['interval'],
      orElse: () => DriveSyncInterval.day,
    ),
    email: data['email'] as String?,
    lastCheck: (data['lastCheck'] as num?)?.toInt() ?? 0,
    status: data['status'] as String? ?? 'idle',
  );
  final bool enabled;
  final bool background;
  final DriveSyncInterval interval;
  final String? email;
  final int lastCheck;
  final String status;
}

class DriveSyncResult {
  const DriveSyncResult({this.imported = 0, this.pending = false});
  final int imported;
  final bool pending;
}

/// No timers: called on foreground resume or by Android's deferrable job.
class DriveAutoImportService {
  DriveAutoImportService({
    GoogleDriveService? drive,
    MethodChannel? channel,
    DateTime Function()? now,
    this.historyPath,
  }) : _drive = drive ?? GoogleDriveService(interactive: false),
       _channel =
           channel ??
           const MethodChannel('com.simpledevperson.instalander/drive_sync'),
       _now = now ?? DateTime.now;
  static final instance = DriveAutoImportService();
  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  static const _cacheKey = 'google_drive_auto_state';
  final GoogleDriveService _drive;
  final MethodChannel _channel;
  final DateTime Function() _now;
  final String? historyPath;

  Future<DriveSyncSettings> settings() async {
    try {
      return DriveSyncSettings.fromMap(
        await _channel.invokeMapMethod<String, dynamic>('state') ?? {},
      );
    } on MissingPluginException {
      return const DriveSyncSettings();
    }
  }

  Future<void> configure({
    required bool enabled,
    required bool background,
    required DriveSyncInterval interval,
  }) async {
    await _drive.restore();
    if (enabled && !_drive.connected) throw const DriveFailure('notConnected');
    if (enabled && !(await settings()).enabled) {
      await requestUpdatePermission();
    }
    await _channel.invokeMethod<void>('configure', {
      'enabled': enabled,
      'background': background,
      'interval': interval.name,
      'email': _drive.email,
    });
  }

  Future<void> notifyUpdated(int imports) async {
    if (!supported || imports <= 0) return;
    try {
      await _channel.invokeMethod<void>('notifyUpdated', imports);
    } on MissingPluginException {
      // Other targets and tests do not provide Android notifications.
    } on PlatformException {
      // Notification failures must not turn a successful import into an error.
    }
  }

  Future<void> requestUpdatePermission() async {
    if (!supported) return;
    final preferences = await SharedPreferences.getInstance();
    const key = 'drive_update_permission_requested';
    if (preferences.getBool(key) ?? false) return;
    await preferences.setBool(key, true);
    await ReminderService.requestNotificationPermission();
  }

  Future<DriveSyncResult> run({
    bool background = false,
    bool force = false,
  }) async {
    final state = await settings();
    if (!state.enabled || (background && !state.background)) {
      return const DriveSyncResult();
    }
    final elapsed = _now().millisecondsSinceEpoch - state.lastCheck;
    if (!force &&
        elapsed >= 0 &&
        elapsed < const Duration(minutes: 15).inMilliseconds) {
      return const DriveSyncResult();
    }
    final token = await _channel.invokeMethod<String>('claim', background);
    if (token == null) return const DriveSyncResult();
    Future<bool> valid() async =>
        await _channel.invokeMethod<bool>('valid', {
          'token': token,
          'email': state.email,
        }) ??
        false;
    var status = 'unchanged';
    var imported = 0;
    var pending = false;
    try {
      await _drive.withSession(() async {
        await _drive.restore();
        if (!_drive.connected ||
            _drive.email != state.email ||
            !await valid()) {
          return const DriveSyncResult();
        }
        var history = await HistoryService.load(path: historyPath);
        // Establish the account and starting data through a manual import first.
        if (history.isEmpty ||
            !history.last.hasFollowers ||
            !history.last.hasFollowing) {
          status = 'attention';
          return const DriveSyncResult();
        }
        final exports = await _drive.discoverExports();
        final baseline = history.last;
        final matching = exports
            .where((item) => item.id == baseline.driveExportId)
            .firstOrNull;
        final cutoff = matching?.metaExportTime ?? baseline.date;
        final knownIds = history
            .map((snapshot) => snapshot.driveExportId)
            .nonNulls
            .toSet();
        final preferences = await SharedPreferences.getInstance();
        await preferences.reload();
        final cache = _readCache(preferences.getString(_cacheKey));
        final entries = cache['email'] == state.email
            ? Map<String, dynamic>.from(cache['entries'] as Map? ?? {})
            : <String, dynamic>{};
        var candidates = exports.reversed
            .where(
              (item) =>
                  !knownIds.contains(item.id) &&
                  !item.metaExportTime!.isBefore(cutoff),
            )
            .toList();
        String? cursor = cache['email'] == state.email
            ? cache['cursor'] as String?
            : null;
        final position = candidates.indexWhere((item) => item.id == cursor);
        if (position >= 0) {
          candidates = [
            ...candidates.skip(position + 1),
            ...candidates.take(position + 1),
          ];
        }
        var inspected = 0;
        for (final item in candidates) {
          if (!await valid()) break;
          if (++inspected > 4) {
            pending = candidates
                .skip(inspected - 1)
                .any(
                  (candidate) =>
                      (entries[candidate.id] as Map?)?['done'] != true,
                );
            break;
          }
          final previous = entries[item.id] as Map?;
          // Successfully imported exports use history IDs; unchanged ones use a
          // separate receipt so identical followers aren't downloaded every day.
          final plan = await _drive.inspectExport(item);
          final signature = plan.signature;
          if (previous?['done'] == true &&
              previous?['signature'] == signature) {
            cursor = item.id;
            continue;
          }
          final observed = previous?['at'] as int?;
          if (previous?['signature'] != signature ||
              observed == null ||
              _now().millisecondsSinceEpoch - observed <
                  const Duration(minutes: 15).inMilliseconds) {
            if (previous?['signature'] != signature || observed == null) {
              entries[item.id] = {
                'signature': signature,
                'at': _now().millisecondsSinceEpoch,
              };
            }
            pending = true;
            break; // Maintain chronological order while Meta is still uploading.
          }
          final export = await _drive.readExport(
            item,
            plan: plan,
            followersOnly: true,
          );
          if (!await valid()) break;
          final after = await _drive.inspectExport(item);
          if (after.signature != signature) {
            entries[item.id] = {
              'signature': after.signature,
              'at': _now().millisecondsSinceEpoch,
            };
            pending = true;
            break;
          }
          final date = export.date;
          if (date == null) {
            status = 'attention';
            break;
          }
          final followers = Map<String, List<int>>.fromEntries(
            export.files.entries.where(
              (entry) => entry.key.toLowerCase().startsWith('followers'),
            ),
          );
          final prepared = await HistoryService.prepareFiles(followers);
          if (HistoryService.isDuplicateFollowerExport(prepared, history)) {
            entries[item.id] = {'done': true, 'signature': signature};
            cursor = item.id;
            continue;
          }
          final users = {for (final file in prepared) ...file.users};
          if (UsernameChangeCandidate.find(
            history.last.followers,
            users,
          ).isNotEmpty) {
            status = 'attention';
            break;
          }
          final expected = _historyVersion(history);
          await HistoryService.importFiles(
            followers,
            date: date,
            fromGoogleDrive: true,
            driveExportId: item.id,
            path: historyPath,
            preparedFiles: prepared,
            completeExport: true,
            autoWhitelistOnImport:
                preferences.getBool('auto_whitelist_on_import') ?? true,
            canImport: () async =>
                await valid() &&
                _historyVersion(await HistoryService.load(path: historyPath)) ==
                    expected,
          );
          imported++;
          history = await HistoryService.load(path: historyPath);
          entries.remove(item.id);
          cursor = item.id;
        }
        if (await valid()) {
          // Bound bookkeeping; older exports are also excluded by the cutoff.
          while (entries.length > 1000) {
            entries.remove(entries.keys.first);
          }
          await preferences.setString(
            _cacheKey,
            jsonEncode({
              'email': state.email,
              'entries': entries,
              'cursor': cursor,
            }),
          );
        }
        if (status != 'attention') {
          status = pending
              ? 'pending'
              : imported > 0
              ? 'imported'
              : 'unchanged';
        }
      }, bounded: true);
    } on DriveFailure catch (error) {
      status = ['noFiles', 'incomplete', 'budget'].contains(error.code)
          ? 'pending'
          : 'attention';
      pending = status == 'pending';
    } on PlatformException catch (error) {
      status = error.code == 'drive_interaction_required'
          ? 'attention'
          : 'error';
    } on DuplicateFollowerFileException {
      status = 'attention';
    } on FormatException {
      status = 'attention';
    } catch (_) {
      status = 'error';
    } finally {
      try {
        if (imported > 0) {
          try {
            await StorageCleanupService.instance.runAutomatic(force: true);
          } on Exception catch (error) {
            debugPrint('Automatic storage cleanup deferred: $error');
          }
        }
        if (await valid()) {
          await _channel.invokeMethod<void>('record', status);
          await notifyUpdated(imported);
        }
      } finally {
        await _channel.invokeMethod<void>('release');
      }
    }
    return DriveSyncResult(imported: imported, pending: pending);
  }

  static Map<String, dynamic> _readCache(String? raw) {
    try {
      final cache = jsonDecode(raw ?? '{}') as Map<String, dynamic>;
      if (cache['entries'] != null && cache['entries'] is! Map ||
          cache['cursor'] != null && cache['cursor'] is! String) {
        return {};
      }
      for (final entry in (cache['entries'] as Map? ?? {}).values) {
        if (entry is! Map ||
            entry['signature'] is! String ||
            entry['at'] != null && entry['at'] is! int ||
            entry['done'] != null && entry['done'] is! bool) {
          return {};
        }
      }
      return cache;
    } on FormatException {
      return {};
    } on TypeError {
      return {};
    }
  }

  static String _historyVersion(List<ImportSnapshot> history) => jsonEncode([
    for (final snapshot in history)
      [
        snapshot.date.toIso8601String(),
        snapshot.driveExportId,
        snapshot.followers.length,
        snapshot.following.length,
        for (final file in snapshot.files ?? const <ImportedExportFile>[])
          file.fingerprint,
      ],
  ]);
}
