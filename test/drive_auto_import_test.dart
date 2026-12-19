import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instalander/providers/app_provider.dart';
import 'package:instalander/services/drive_auto_import_service.dart';
import 'package:instalander/services/google_drive_service.dart';
import 'package:instalander/services/history_service.dart';
import 'package:instalander/widgets/drive_sync_settings.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'google_drive_test.dart' show profiles, jsonResponse, driveFile;

class SyncProvider extends AppProvider {
  @override
  bool get hasData => true;
  @override
  Future<void> refreshImportedData() async {}
}

class FakeSyncService extends DriveAutoImportService {
  DriveSyncSettings current = const DriveSyncSettings();
  @override
  Future<DriveSyncSettings> settings() async => current;
  @override
  Future<void> configure({
    required bool enabled,
    required bool background,
    required DriveSyncInterval interval,
  }) async {
    current = DriveSyncSettings(
      enabled: enabled,
      background: background,
      interval: interval,
    );
  }

  @override
  Future<DriveSyncResult> run({
    bool background = false,
    bool force = false,
  }) async => const DriveSyncResult();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.simpledevperson.instalander/drive_sync');
  const auth = MethodChannel('com.simpledevperson.instalander/google_drive');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory directory;
  late DateTime clock;
  late Map<String, dynamic> state;
  late List<MethodCall> calls;
  var active = false;
  var valid = true;
  var downloads = 0;
  var version = 1;
  var multipart = false;
  late List<String> users;
  late DriveAutoImportService service;
  Future<void> Function()? onDownload;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('instalander_sync_');
    clock = DateTime(2026, 2, 1);
    state = {
      'enabled': true,
      'background': true,
      'interval': 'day',
      'email': 'test@example.com',
    };
    calls = [];
    active = false;
    valid = true;
    downloads = 0;
    version = 1;
    multipart = false;
    users = ['kept'];
    onDownload = null;
    SharedPreferences.setMockInitialValues({
      'google_drive_email': 'test@example.com',
    });
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'state':
          return state;
        case 'claim':
          if (active) return null;
          active = true;
          return 'lease';
        case 'valid':
          return valid;
        case 'release':
          active = false;
          return null;
        case 'record':
          state['status'] = call.arguments;
          state['lastCheck'] = clock.millisecondsSinceEpoch;
          return null;
      }
      return null;
    });
    messenger.setMockMethodCallHandler(auth, (call) async {
      if (call.method == 'authorize') {
        expect((call.arguments as Map)['interactive'], isFalse);
        return 'token';
      }
      return null;
    });
    final drive = GoogleDriveService(
      interactive: false,
      request: (uri, token, limit) async {
        if (uri.path.endsWith('/files')) {
          final root = uri.queryParameters['q']!.contains("'root'");
          return jsonResponse({
            'files': root
                ? [
                    driveFile(
                      'base',
                      'meta-2026-Jan-01-00-00-00',
                      folder: true,
                    ),
                    driveFile(
                      'next',
                      'meta-2026-Jan-02-00-00-00',
                      folder: true,
                    ),
                  ]
                : [
                    {
                      ...driveFile('followers', 'followers_1.json'),
                      'size': '100',
                      'md5Checksum': '$version',
                    },
                    driveFile('following', 'following.json'),
                    if (multipart) driveFile('followers2', 'followers_2.json'),
                  ],
          });
        }
        expect(
          uri.path.endsWith('/followers') ||
              multipart && uri.path.endsWith('/followers2'),
          isTrue,
        );
        downloads++;
        await onDownload?.call();
        return (
          status: 200,
          bytes: Uint8List.fromList(
            profiles(uri.path.endsWith('/followers2') ? [] : users),
          ),
        );
      },
    );
    service = DriveAutoImportService(
      drive: drive,
      now: () => clock,
      historyPath: directory.path,
    );
    await HistoryService.importFiles(
      {
        'followers_1.json': profiles(['kept', 'lost']),
        'following.json': profiles(['kept', 'lost']),
      },
      date: DateTime(2026, 1, 1),
      driveExportId: 'base',
      fromGoogleDrive: true,
      path: directory.path,
    );
  });
  tearDown(() async {
    messenger.setMockMethodCallHandler(channel, null);
    messenger.setMockMethodCallHandler(auth, null);
    await directory.delete(recursive: true);
  });

  test(
    'automatic multipart import accepts unchanged parts and detects the lost profile',
    () async {
      multipart = true;
      await HistoryService.importFiles(
        {
          'followers_1.json': profiles(['kept']),
          'followers_2.json': profiles(['lost']),
          'following.json': profiles(['kept', 'lost']),
        },
        date: DateTime(2026, 1, 1),
        driveExportId: 'base',
        path: directory.path,
        restartHistory: true,
        fromGoogleDrive: true,
      );
      expect((await service.run(force: true)).pending, isTrue);
      clock = clock.add(const Duration(minutes: 20));
      expect((await service.run(force: true)).imported, 1);
      expect(
        (await HistoryService.load(path: directory.path)).last.followers.keys,
        ['kept'],
      );
      expect(
        (await HistoryService.loadTimeline(
          path: directory.path,
        )).single.users.single.username,
        'lost',
      );
      expect(downloads, 2);
    },
  );

  test(
    'two stable metadata checks import new followers once, preserving following and source',
    () async {
      final first = await service.run(force: true, background: true);
      expect(first.pending, isTrue);
      expect(downloads, 0);
      clock = clock.add(const Duration(minutes: 20));
      final second = await service.run(force: true, background: true);
      expect(second.imported, 1);
      expect(
        calls.where((call) => call.method == 'notifyUpdated').single.arguments,
        1,
      );
      final history = await HistoryService.load(path: directory.path);
      expect(history, hasLength(2));
      expect(history.last.following.keys, ['kept', 'lost']);
      expect(history.last.driveExportId, 'next');
      expect(history.last.fromGoogleDrive, isTrue);
      expect(
        (await HistoryService.loadTimeline(
          path: directory.path,
        )).single.users.single.username,
        'lost',
      );
      await service.run(force: true);
      expect(downloads, 1);
      expect(
        calls.where((call) => call.method == 'notifyUpdated'),
        hasLength(1),
      );
      expect(active, isFalse);
    },
  );

  test(
    'disabled foreground or background mode performs no network work or claims',
    () async {
      state['enabled'] = false;
      await service.run(force: true);
      expect(calls.map((call) => call.method), ['state']);
      state['enabled'] = true;
      state['background'] = false;
      calls.clear();
      await service.run(force: true, background: true);
      expect(calls.map((call) => call.method), ['state']);
      expect(downloads, 0);
    },
  );

  test(
    'foreground checks are throttled, while changed files restart their stability period',
    () async {
      await service.run();
      calls.clear();
      await service.run();
      expect(calls.map((call) => call.method), ['state']);
      clock = clock.add(const Duration(minutes: 20));
      version++;
      expect((await service.run(force: true)).pending, isTrue);
      expect(downloads, 0);
      clock = clock.add(const Duration(minutes: 20));
      expect((await service.run(force: true)).imported, 1);
    },
  );

  test(
    'unchanged exports get a receipt and avoid repeated downloads',
    () async {
      users = ['kept', 'lost'];
      await service.run(force: true);
      clock = clock.add(const Duration(minutes: 20));
      expect((await service.run(force: true)).imported, 0);
      expect(calls.where((call) => call.method == 'notifyUpdated'), isEmpty);
      await service.run(force: true);
      expect(downloads, 1);
      expect(await HistoryService.load(path: directory.path), hasLength(1));
      version++;
      expect((await service.run(force: true)).pending, isTrue);
    },
  );

  test(
    'possible rename awaits user confirmation and never rewrites history automatically',
    () async {
      users = ['kept', 'renamed']; // Same timestamp as the missing profile.
      await service.run(force: true);
      clock = clock.add(const Duration(minutes: 20));
      expect((await service.run(force: true)).imported, 0);
      expect(state['status'], 'attention');
      expect(await HistoryService.load(path: directory.path), hasLength(1));
    },
  );

  test('revoked lease and overlapping runs cannot write an export', () async {
    await service.run(force: true);
    clock = clock.add(const Duration(minutes: 20));
    active = true;
    await service.run(force: true);
    expect(downloads, 0);
    active = false;
    valid = false;
    await service.run(force: true);
    expect(downloads, 0);
    expect(await HistoryService.load(path: directory.path), hasLength(1));
    expect(active, isFalse);
  });

  test('cancellation during download prevents all history writes', () async {
    await service.run(force: true);
    clock = clock.add(const Duration(minutes: 20));
    onDownload = () async {
      valid = false;
    };
    await service.run(force: true);
    expect(await HistoryService.load(path: directory.path), hasLength(1));
    expect(active, isFalse);
  });

  test(
    'a file modified during download waits for another stable observation',
    () async {
      await service.run(force: true);
      clock = clock.add(const Duration(minutes: 20));
      onDownload = () async {
        version++;
      };
      final result = await service.run(force: true);
      expect(result.pending, isTrue);
      expect(result.imported, 0);
      expect(await HistoryService.load(path: directory.path), hasLength(1));
    },
  );

  testWidgets(
    'sync frequency remains readable with large text on a narrow phone',
    (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final fake = FakeSyncService()
        ..current = const DriveSyncSettings(enabled: true, background: true);
      final app = SyncProvider();
      await tester.pumpWidget(
        ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
            home: Scaffold(
              body: SingleChildScrollView(
                child: DriveSyncSettingsCard(isSamsung: false, service: fake),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final weekly = find.text('Ogni settimana');
      await tester.ensureVisible(weekly);
      await tester.tap(weekly);
      await tester.pumpAndSettle();
      expect(fake.current.interval, DriveSyncInterval.week);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      app.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  for (final samsung in [true, false]) {
    testWidgets(
      'sync settings offer foreground, background and all frequencies (Samsung: $samsung)',
      (tester) async {
        final fake = FakeSyncService();
        final app = SyncProvider();
        await tester.pumpWidget(
          ChangeNotifierProvider<AppProvider>.value(
            value: app,
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: DriveSyncSettingsCard(
                    isSamsung: samsung,
                    service: fake,
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('drive-sync-enabled')));
        await tester.pumpAndSettle();
        expect(fake.current.enabled, isTrue);
        expect(fake.current.background, isFalse);
        expect(find.text('Ogni giorno'), findsNothing);
        await tester.tap(find.byKey(const ValueKey('drive-sync-background')));
        await tester.pumpAndSettle();
        for (final (label, interval) in [
          ('Ogni giorno', DriveSyncInterval.day),
          ('Ogni settimana', DriveSyncInterval.week),
          ('Ogni mese', DriveSyncInterval.month),
        ]) {
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();
          expect(fake.current.interval, interval);
        }
        await tester.tap(find.byKey(const ValueKey('drive-sync-background')));
        await tester.pumpAndSettle();
        expect(fake.current.background, isFalse);
        expect(fake.current.enabled, isTrue);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        app.dispose();
      },
      variant: TargetPlatformVariant.only(TargetPlatform.android),
    );
  }
}
