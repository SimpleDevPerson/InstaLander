import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instalander/models/debug_app_state.dart';
import 'package:instalander/providers/app_provider.dart';
import 'package:instalander/services/app_state_service.dart';
import 'package:instalander/services/data_service.dart';
import 'package:instalander/services/drive_auto_import_service.dart';
import 'package:instalander/services/google_drive_service.dart';
import 'package:instalander/services/history_service.dart';
import 'package:instalander/services/history_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

List<int> profiles(List<String> users) => utf8.encode(
  jsonEncode([
    for (final name in users)
      {
        'string_list_data': [
          {'value': name, 'timestamp': 1},
        ],
      },
  ]),
);

class ReceiptDrive extends GoogleDriveService {
  int inspections = 0;
  final inspectedIds = <String>[];
  final items = List.generate(
    12,
    (i) => DriveItem(
      id: 'export-$i',
      name: 'meta-2026-Jan-${(i + 2).toString().padLeft(2, '0')}-00-00-00',
      mimeType: 'application/vnd.google-apps.folder',
    ),
  );
  @override
  bool get connected => true;
  @override
  String? get email => 'test@example.com';
  @override
  Future<void> restore() async {}
  @override
  Future<List<DriveItem>> discoverExports() async => items.reversed.toList();
  @override
  Future<DriveExportPlan> inspectExport(DriveItem item) async {
    inspections++;
    inspectedIds.add(item.id);
    return DriveExportPlan(item, const []);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const paths = MethodChannel('plugins.flutter.io/path_provider');
  const native = MethodChannel('com.simpledevperson.instalander/app_state');
  const sync = MethodChannel('com.simpledevperson.instalander/drive_sync');
  late Directory directory;
  setUp(() async {
    directory = await Directory('build').createTemp('audit-probe-');
    messenger.setMockMethodCallHandler(
      paths,
      (_) async => directory.absolute.path,
    );
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() async {
    await HistoryService.write(() async {});
    messenger.setMockMethodCallHandler(paths, null);
    messenger.setMockMethodCallHandler(native, null);
    messenger.setMockMethodCallHandler(sync, null);
    await directory.delete(recursive: true);
  });
  Future<void> baseline() => HistoryService.importFiles(
    {
      'followers_1.json': profiles(['kept']),
      'following.json': profiles(['kept', 'existing', 'added']),
    },
    date: DateTime(2026, 1, 1),
    path: directory.absolute.path,
  );

  test(
    'backup restores the whitelist overlay and subsequent imports keep manual entries',
    () async {
      await baseline();
      await DataService.updateWhitelist(add: {'manual'});
      final service = AppStateService(path: directory.absolute.path);
      final backup = AppStateArchive.decode(
        await service.exportState(const DebugAppState()),
      );
      expect(backup.files.keys, contains(HistoryStore.whitelistName));
      await DataService.updateWhitelist(clear: true);
      await service.restoreState(backup, const DebugAppState());
      expect(await DataService.loadWhitelist(), {'manual'});
      await HistoryService.importFiles(
        {
          'followers_1.json': profiles(['kept', 'existing']),
        },
        date: DateTime(2026, 1, 2),
        path: directory.absolute.path,
      );
      expect(await DataService.loadWhitelist(), contains('manual'));
    },
  );

  test(
    'an interrupted reset is finished on recovery rather than restoring old data',
    () async {
      await baseline();
      var fail = true;
      messenger.setMockMethodCallHandler(native, (call) async {
        if (call.method == 'restore' && fail) {
          throw PlatformException(code: 'disk_failure');
        }
        return null;
      });
      final service = AppStateService(path: directory.absolute.path);
      await expectLater(
        service.clearState(),
        throwsA(isA<PlatformException>()),
      );
      fail = false;
      expect(await service.recover(), isNotNull);
      expect(await HistoryService.load(path: directory.absolute.path), isEmpty);
      expect(await service.recover(), isNull);
    },
  );

  test(
    'whitelist edits do not rewrite history and keep automatic exclusions coherent',
    () async {
      await baseline();
      await HistoryService.importFiles(
        {
          'followers_1.json': profiles(['kept', 'next']),
        },
        date: DateTime(2026, 1, 2),
        path: directory.absolute.path,
      );
      final historyFile = File('${directory.path}/${HistoryService.fileName}');
      final before = await historyFile.readAsString();
      expect(
        await DataService.loadWhitelist(),
        containsAll(['existing', 'added']),
      );
      await DataService.updateWhitelist(remove: {'existing'}, add: {'manual'});
      expect(await historyFile.readAsString(), before);
      final overlay = jsonDecode(
        await File(
          '${directory.path}/${HistoryStore.whitelistName}',
        ).readAsString(),
      );
      expect(overlay['automaticWhitelist'], isNot(contains('existing')));
      await HistoryService.importFiles(
        {
          'followers_1.json': profiles(['kept', 'added']),
        },
        date: DateTime(2026, 1, 3),
        path: directory.absolute.path,
      );
      final updated = await DataService.loadWhitelist();
      expect(updated, contains('manual'));
      expect(updated, isNot(contains('added')));
    },
  );

  test('whitelist edits preserve a newer persisted whitelist', () async {
    await baseline();
    await DataService.saveWhitelist({'existing'});
    final app = AppProvider();
    addTearDown(app.dispose);
    await app.initialize();
    expect(app.whitelist, {'existing'});
    // Another writer has committed, but its UI refresh has not completed yet.
    await DataService.saveWhitelist({'existing', 'external'});
    app.addToWhitelist('added');
    await app.refreshImportedData();
    final persisted = await DataService.loadWhitelist();
    expect(persisted, {'existing', 'external', 'added'});
    expect(app.whitelist, persisted);
  });

  test(
    'rapid whitelist edits commit in order and refresh does not resurrect removals',
    () async {
      await baseline();
      final app = AppProvider();
      addTearDown(app.dispose);
      await app.initialize();
      app.addToWhitelist('existing');
      app.addToWhitelist('added');
      app.removeFromWhitelist('existing');
      await app.refreshImportedData();
      expect(await DataService.loadWhitelist(), {'added'});
      expect(app.whitelist, {'added'});
      final imports = app.savedImports;
      await app.refreshImportedData();
      expect(app.savedImports, same(imports));
    },
  );

  test(
    'reset discards a failed restore journal and prevents resurrection',
    () async {
      await baseline();
      var failures = 0;
      messenger.setMockMethodCallHandler(native, (call) async {
        if (call.method == 'capture') return <String, dynamic>{};
        if (call.method == 'restore' && failures-- > 0) {
          throw PlatformException(code: 'disk_failure');
        }
        return null;
      });
      final service = AppStateService(path: directory.absolute.path);
      final backup = AppStateArchive.decode(
        await service.exportState(const DebugAppState()),
      );
      failures = 2;
      await expectLater(
        service.restoreState(backup, const DebugAppState()),
        throwsA(isA<PlatformException>()),
      );
      await DataService.clearAppData();
      expect(
        await File('${directory.path}/${HistoryService.fileName}').exists(),
        isFalse,
      );
      await (await SharedPreferences.getInstance()).clear();
      expect(await service.recover(), isNull);
      expect(await HistoryService.load(path: directory.absolute.path), isEmpty);
    },
  );

  test('Drive bounds receipt inspections and advances its cursor', () async {
    await baseline();
    final drive = ReceiptDrive();
    SharedPreferences.setMockInitialValues({
      'google_drive_auto_state': jsonEncode({
        'email': drive.email,
        'entries': {
          for (final item in drive.items)
            item.id: {
              'done': true,
              'signature': DriveExportPlan(item, const []).signature,
            },
        },
      }),
    });
    messenger.setMockMethodCallHandler(sync, (call) async {
      switch (call.method) {
        case 'state':
          return {
            'enabled': true,
            'background': true,
            'interval': 'day',
            'email': drive.email,
          };
        case 'claim':
          return 'lease';
        case 'valid':
          return true;
        default:
          return null;
      }
    });
    final service = DriveAutoImportService(
      drive: drive,
      historyPath: directory.absolute.path,
    );
    final result = await service.run(force: true);
    expect(result.imported, 0);
    expect(drive.inspections, 4);
    expect(result.pending, isFalse);
    await service.run(force: true);
    expect(drive.inspections, 8);
    await service.run(force: true);
    expect(drive.inspections, 12);
    expect(drive.inspectedIds.toSet(), hasLength(12));
  });

  test(
    'multipart update accepts an unchanged part but rejects a complete duplicate',
    () async {
      await HistoryService.importFiles(
        {
          'followers_1.json': profiles(['first']),
          'followers_2.json': profiles(['second']),
          'following.json': profiles(['first', 'second']),
        },
        date: DateTime(2026, 1, 1),
        path: directory.absolute.path,
      );
      final update = {
        'followers_1.json': profiles(['first']),
        'followers_2.json': profiles(['third']),
      };
      await HistoryService.importFiles(
        update,
        date: DateTime(2026, 1, 2),
        path: directory.absolute.path,
      );
      expect(
        (await HistoryService.load(
          path: directory.absolute.path,
        )).last.followers.keys,
        ['first', 'third'],
      );
      await expectLater(
        HistoryService.importFiles(
          update,
          date: DateTime(2026, 1, 3),
          path: directory.absolute.path,
        ),
        throwsA(isA<DuplicateFollowerFileException>()),
      );
      expect(
        await HistoryService.load(path: directory.absolute.path),
        hasLength(2),
      );
      final subset = {
        'followers_1.json': profiles(['first']),
      };
      await expectLater(
        HistoryService.importFiles(
          subset,
          date: DateTime(2026, 1, 4),
          path: directory.absolute.path,
        ),
        throwsA(isA<DuplicateFollowerFileException>()),
      );
      await HistoryService.importFiles(
        subset,
        date: DateTime(2026, 1, 4),
        path: directory.absolute.path,
        completeExport: true,
      );
      expect(
        (await HistoryService.load(
          path: directory.absolute.path,
        )).last.followers.keys,
        ['first'],
      );
    },
  );
}
