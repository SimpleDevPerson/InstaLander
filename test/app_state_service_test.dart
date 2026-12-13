import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instalander/models/debug_app_state.dart';
import 'package:instalander/providers/app_provider.dart';
import 'package:instalander/services/app_state_service.dart';
import 'package:instalander/services/data_service.dart';
import 'package:instalander/services/history_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'google_drive_test.dart' show profiles;

Uint8List rewriteBackup(
  Uint8List bytes, {
  void Function(Map<String, dynamic>)? edit,
  bool corruptFile = false,
  bool invalidHistory = false,
  bool extraPath = false,
}) {
  final original = ZipDecoder().decodeBytes(bytes);
  final metadata =
      jsonDecode(
            utf8.decode(
              original.findFile(AppStateArchive.manifestName)!.readBytes()!,
            ),
          )
          as Map<String, dynamic>;
  edit?.call(metadata);
  final output = Archive();
  for (final file in original) {
    if (file.name == AppStateArchive.manifestName) continue;
    var content = file.readBytes()!;
    if (corruptFile) content = utf8.encode('corrupt');
    if (invalidHistory && file.name.endsWith(HistoryService.fileName)) {
      final history = jsonDecode(utf8.decode(content));
      history['snapshots'][0]['followers'][0]['timestamp'] = 'invalid';
      content = utf8.encode(jsonEncode(history));
      metadata['files'][HistoryService.fileName] = sha256
          .convert(content)
          .toString();
    }
    output.addFile(ArchiveFile(file.name, content.length, content));
  }
  final header = utf8.encode(jsonEncode(metadata));
  output.addFile(
    ArchiveFile(AppStateArchive.manifestName, header.length, header),
  );
  if (extraPath) {
    output.addFile(ArchiveFile('data/../escape.json', 2, utf8.encode('{}')));
  }
  return Uint8List.fromList(ZipEncoder().encode(output));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const native = MethodChannel('com.simpledevperson.instalander/app_state');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory directory;
  late AppStateService service;
  late Map<String, dynamic> nativeState;
  late List<String> operations;
  var failures = 0;
  var paused = false;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('instalander_backup_');
    service = AppStateService(path: directory.path);
    failures = 0;
    paused = false;
    operations = [];
    nativeState = {
      'follower_tracking': {
        'username': 'my_profile',
        'enabled': true,
        'count': 479,
        'lastCheck': 12345,
      },
      'monthly_instagram_reminder': {
        'enabled': true,
        'months': 3,
        'day': 10,
        'next': 12345678,
      },
      'drive_sync': {'enabled': false, 'background': false, 'interval': 'week'},
    };
    SharedPreferences.setMockInitialValues({
      'app_theme_style': 1,
      'app_brightness_mode': 2,
      'app_icon_style': 3,
      'app_language': 'it',
      'viewed_profiles': ['kept'],
      'debug_tools_enabled': true,
      'onboarding_completed_v2': true,
      'google_drive_email': 'test@example.com',
      'sdk_secret_token': 'never-export-this',
    });
    messenger.setMockMethodCallHandler(native, (call) async {
      operations.add(call.method);
      switch (call.method) {
        case 'capture':
          return jsonDecode(jsonEncode(nativeState));
        case 'pause':
          paused = true;
          return null;
        case 'restore':
          nativeState = Map<String, dynamic>.from(call.arguments as Map);
          if (failures > 0) {
            failures--;
            throw PlatformException(code: 'disk_failure');
          }
          paused = false;
          return null;
      }
      return null;
    });
    await HistoryService.importFiles(
      {
        'followers_1.json': profiles(['kept', 'lost']),
        'following.json': profiles(['kept', 'lost']),
      },
      date: DateTime(2026, 1, 1),
      path: directory.path,
    );
    await HistoryService.importFiles(
      {
        'followers_1.json': profiles(['kept']),
      },
      date: DateTime(2026, 2, 1),
      path: directory.path,
    );
    await File('${directory.path}/unrelated-cache.bin').writeAsString('keep');
  });
  tearDown(() async {
    messenger.setMockMethodCallHandler(native, null);
    await directory.delete(recursive: true);
  });

  Future<String> historyText() =>
      File('${directory.path}/${HistoryService.fileName}').readAsString();
  Future<void> replaceCurrent() => HistoryService.importFiles(
    {
      'followers_1.json': profiles(['replacement']),
      'following.json': profiles([]),
    },
    date: DateTime(2026, 3, 1),
    path: directory.path,
    restartHistory: true,
  );

  test(
    'backup restores imports, preferences, native schedules and complete debug fixtures',
    () async {
      final app = AppProvider()
        ..populateDebugReport()
        ..populateDebugTimeline()
        ..populateDebugWhitelist()
        ..populateDebugProfileChanges();
      addTearDown(app.dispose);
      final debug = app.captureDebugState();
      final before = await historyText();
      final modified = await File(
        '${directory.path}/${HistoryService.fileName}',
      ).lastModified();
      final bytes = await service.exportState(debug);
      final backup = AppStateArchive.decode(bytes);
      expect(backup.debug.toJson(), debug.toJson());
      expect(backup.preferences.containsKey('sdk_secret_token'), isFalse);
      expect(backup.files.keys, [HistoryService.fileName]);
      expect(backup.native['follower_tracking']['count'], 479);
      await replaceCurrent();
      final preferences = await SharedPreferences.getInstance();
      await preferences.setInt('app_theme_style', 0);
      nativeState = {
        'follower_tracking': {
          'username': 'other',
          'enabled': false,
          'count': 0,
        },
      };
      await service.restoreState(backup, const DebugAppState());
      expect(await historyText(), before);
      expect(preferences.getInt('app_theme_style'), 1);
      expect(preferences.getStringList('viewed_profiles'), ['kept']);
      expect(preferences.getString('sdk_secret_token'), 'never-export-this');
      expect(nativeState['follower_tracking']['count'], 479);
      expect(nativeState['monthly_instagram_reminder']['months'], 3);
      expect(
        await File(
          '${directory.path}/${HistoryService.fileName}',
        ).lastModified(),
        modified,
      );
      expect(
        await File('${directory.path}/unrelated-cache.bin').readAsString(),
        'keep',
      );
      expect(paused, isFalse);
      expect(
        operations,
        containsAllInOrder(['capture', 'capture', 'pause', 'restore']),
      );
      expect(
        await Directory(
          '${directory.path}/.instalander-state-restore',
        ).exists(),
        isFalse,
      );
    },
  );

  test(
    'corrupt, incompatible, forged or traversing archives are rejected before writes',
    () async {
      final bytes = await service.exportState(const DebugAppState());
      final before = await historyText();
      final operationsBefore = List.of(operations);
      for (final invalid in [
        Uint8List.fromList(utf8.encode('not a zip')),
        rewriteBackup(bytes, edit: (json) => json['version'] = 999),
        rewriteBackup(
          bytes,
          edit: (json) => json['preferences']['oauth_token'] = 'secret',
        ),
        rewriteBackup(
          bytes,
          edit: (json) => json['native']['google_credentials'] = {},
        ),
        rewriteBackup(
          bytes,
          edit: (json) => json['preferences']['app_icon_style'] = -1,
        ),
        rewriteBackup(bytes, corruptFile: true),
        rewriteBackup(bytes, invalidHistory: true),
        rewriteBackup(bytes, extraPath: true),
      ]) {
        expect(
          () => AppStateArchive.decode(invalid),
          throwsA(isA<AppStateException>()),
        );
      }
      expect(await historyText(), before);
      expect(operations, operationsBefore);
      expect(await File('${directory.path}/escape.json').exists(), isFalse);
    },
  );

  test(
    'failed native restore rolls files, preferences and native state back together',
    () async {
      final backup = AppStateArchive.decode(
        await service.exportState(const DebugAppState()),
      );
      await replaceCurrent();
      final preferences = await SharedPreferences.getInstance();
      await preferences.setInt('app_theme_style', 0);
      nativeState = {
        'follower_tracking': {
          'username': 'current',
          'count': 50,
          'enabled': false,
        },
      };
      final before = await historyText();
      failures = 1;
      await expectLater(
        service.restoreState(backup, const DebugAppState()),
        throwsA(isA<PlatformException>()),
      );
      expect(await historyText(), before);
      expect(preferences.getInt('app_theme_style'), 0);
      expect(nativeState['follower_tracking']['count'], 50);
      expect(paused, isFalse);
      expect(await service.recover(), isNull);
    },
  );

  test(
    'an interrupted restore retains its journal and is recoverable on startup',
    () async {
      final backup = AppStateArchive.decode(
        await service.exportState(const DebugAppState()),
      );
      await replaceCurrent();
      final before = await historyText();
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString('app_language', 'es');
      nativeState = {
        'follower_tracking': {
          'username': 'current',
          'count': 25,
          'enabled': false,
        },
      };
      failures = 2;
      await expectLater(
        service.restoreState(backup, const DebugAppState()),
        throwsA(isA<PlatformException>()),
      );
      expect(paused, isTrue);
      expect(
        await Directory(
          '${directory.path}/.instalander-state-restore',
        ).exists(),
        isTrue,
      );
      // Simulate process death after only part of the on-disk state was written.
      await File(
        '${directory.path}/${HistoryService.fileName}',
      ).writeAsString('partial');
      await preferences.setString('app_language', 'it');
      final recovered = await service.recover();
      expect(recovered, isNotNull);
      expect(await historyText(), before);
      expect(preferences.getString('app_language'), 'es');
      expect(nativeState['follower_tracking']['count'], 25);
      expect(paused, isFalse);
      expect(await service.recover(), isNull);
    },
  );

  test('legacy lists, whitelist and file dates are preserved', () async {
    await File('${directory.path}/${HistoryService.fileName}').delete();
    final raw = File('${directory.path}/followers_1.json');
    await raw.writeAsBytes(profiles(['legacy']));
    await raw.setLastModified(DateTime(2025, 1, 2));
    await File(
      '${directory.path}/following.json',
    ).writeAsBytes(profiles(['legacy', 'friend']));
    await File('${directory.path}/whitelist.txt').writeAsString('friend\n');
    final backup = AppStateArchive.decode(
      await service.exportState(const DebugAppState()),
    );
    await raw.writeAsBytes(profiles(['changed']));
    await service.restoreState(backup, const DebugAppState());
    final loaded = DataService.loadAppDataFromDirectory((
      directory.path,
      backup.debug.sort,
      null,
    ));
    expect(loaded.followers.keys, ['legacy']);
    expect(loaded.whitelist, {'friend'});
    expect(await raw.lastModified(), DateTime(2025, 1, 2));
  });
}
