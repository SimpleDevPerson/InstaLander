import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instalander/models/debug_app_state.dart';
import 'package:instalander/models/user.dart';
import 'package:instalander/services/app_state_service.dart';
import 'package:instalander/services/data_service.dart';
import 'package:instalander/services/history_service.dart';
import 'package:instalander/services/storage_cleanup_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Directory directory;
  late StorageCleanupService service;
  var fixture = 0;
  var clock = DateTime(2026, 12, 18);
  List<int> profiles(List<String> users) => utf8.encode(
    '${jsonEncode([
      for (final user in users) {
          'string_list_data': [
            {'value': user, 'timestamp': user.length},
          ],
        },
    ])}\n${' ' * fixture++}',
  );
  Future<void> import(
    DateTime date,
    List<String> users, {
    bool first = false,
    bool automatic = false,
  }) => HistoryService.importFiles(
    {
      'followers_1.json': profiles(users),
      if (first) 'following.json': profiles(['kept', 'once', 'never', 'other']),
    },
    date: date,
    path: directory.path,
    autoWhitelistOnImport: automatic,
  );
  Future<void> seed() async {
    await import(DateTime(2024, 1, 1), ['kept', 'once'], first: true);
    await import(DateTime(2024, 2, 1), ['kept']);
    await import(DateTime(2024, 3, 1), ['kept', 'historical']);
    await import(DateTime(2026, 3, 1), ['kept', 'current']);
    await import(DateTime(2026, 9, 1), ['kept', 'current', 'latest']);
    await import(DateTime(2026, 12, 1), ['kept', 'latest']);
    await DataService.saveWhitelist({'manual'});
  }

  setUp(() async {
    directory = await Directory('build').createTemp('storage-test-');
    clock = DateTime(2026, 12, 18);
    fixture = 0;
    SharedPreferences.setMockInitialValues({});
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => directory.absolute.path,
    );
    service = StorageCleanupService(
      path: directory.path,
      now: () => clock,
      thresholdBytes: 1,
    );
  });
  tearDown(() async {
    messenger.setMockMethodCallHandler(channel, null);
    await directory.delete(recursive: true);
  });

  test(
    'cleanup preserves current data, whitelist and the newest comparison',
    () async {
      await seed();
      final before = DataService.loadAppDataFromDirectory((
        directory.path,
        SortOption.dateDesc,
        null,
      ));
      final comparison = (await HistoryService.loadTimeline(
        path: directory.path,
      )).first;
      final usage = await service.inspect(force: true);
      expect(usage!.oldImports, 2);
      await File(
        '${directory.path}/followers_legacy.json',
      ).writeAsString('legacy');
      await File('${directory.path}/do-not-delete.zip').writeAsString('keep');
      final result = await service.clean();
      expect(result.removedImports, 2);
      expect(result.freedBytes, greaterThan(0));
      final after = DataService.loadAppDataFromDirectory((
        directory.path,
        SortOption.dateDesc,
        null,
      ));
      expect(after.followers, before.followers);
      expect(after.following, before.following);
      expect(after.whitelist, before.whitelist);
      final current = (await HistoryService.loadTimeline(
        path: directory.path,
      )).first;
      expect(current.previousDate, comparison.previousDate);
      expect(current.currentDate, comparison.currentDate);
      expect(
        current.users.map((user) => user.username),
        comparison.users.map((user) => user.username),
      );
      expect(
        await File('${directory.path}/followers_legacy.json').exists(),
        isFalse,
      );
      expect(
        await File('${directory.path}/do-not-delete.zip').readAsString(),
        'keep',
      );
    },
  );

  test(
    'historical followers remain visible in the report after future imports',
    () async {
      await seed();
      await service.clean();
      await import(DateTime(2027, 1, 1), [
        'kept',
        'latest',
        'after',
      ], automatic: true);
      final loaded = DataService.loadAppDataFromDirectory((
        directory.path,
        SortOption.dateDesc,
        null,
      ));
      expect(loaded.whitelist, containsAll(['manual', 'never', 'other']));
      expect(loaded.whitelist, isNot(contains('once')));
      expect(
        loaded.nonFollowers.map((user) => user.username),
        contains('once'),
      );
    },
  );

  test(
    'deleting a retained file still preserves inherited following data',
    () async {
      await seed();
      await service.clean();
      final latest = (await HistoryService.listImportedFiles(
        path: directory.path,
      )).first;
      await HistoryService.removeImportedFile(latest, path: directory.path);
      final history = await HistoryService.load(path: directory.path);
      expect(history.first.checkpoint, isTrue);
      expect(
        history.last.following.keys,
        containsAll(['kept', 'once', 'never', 'other']),
      );
      expect(
        history.last.followers.keys,
        containsAll(['kept', 'current', 'latest']),
      );
    },
  );

  test(
    'even if everything is old the last two follower imports are retained',
    () async {
      await import(DateTime(2024, 1, 1), ['one'], first: true);
      await import(DateTime(2024, 2, 1), ['two']);
      await import(DateTime(2024, 3, 1), ['three']);
      expect((await service.clean()).removedImports, 1);
      expect(await HistoryService.load(path: directory.path), hasLength(2));
      expect(
        await HistoryService.loadTimeline(path: directory.path),
        hasLength(1),
      );
    },
  );

  test(
    'automatic cleanup requires opt-in and respects the storage threshold',
    () async {
      await seed();
      expect(await service.runAutomatic(force: true), isFalse);
      expect(await HistoryService.load(path: directory.path), hasLength(6));
      await service.setAutomatic(true);
      final belowThreshold = StorageCleanupService(
        path: directory.path,
        thresholdBytes: 1 << 30,
      );
      expect(await belowThreshold.runAutomatic(force: true), isFalse);
      expect(await service.runAutomatic(force: true), isTrue);
      expect(await HistoryService.load(path: directory.path), hasLength(4));
    },
  );

  test(
    'storage warnings are deferred for a week and thresholds use disk data',
    () async {
      await seed();
      expect(await service.promptAssessment(), isNotNull);
      await service.markPromptShown();
      service.dataChanged();
      expect(await service.promptAssessment(), isNull);
      clock = clock.add(const Duration(days: 8));
      expect(await service.promptAssessment(), isNotNull);
    },
  );

  test(
    'backup restores pruning metadata, checkpoints and automatic cleanup preference',
    () async {
      await seed();
      await service.clean();
      await service.setAutomatic(true);
      final transfer = AppStateService(path: directory.path);
      final backup = AppStateArchive.decode(
        await transfer.exportState(const DebugAppState()),
      );
      await service.setAutomatic(false);
      await transfer.restoreState(backup, const DebugAppState());
      expect(await service.automaticEnabled(), isTrue);
      expect(
        (await HistoryService.load(path: directory.path)).first.checkpoint,
        isTrue,
      );
      await import(DateTime(2027, 1, 1), [
        'kept',
        'latest',
        'after',
      ], automatic: true);
      expect(await DataService.loadWhitelist(), isNot(contains('once')));
    },
  );

  test('cleanup never modifies data while a restore is pending', () async {
    await seed();
    final file = File('${directory.path}/${HistoryService.fileName}');
    final before = await file.readAsString();
    await Directory('${directory.path}/.instalander-state-restore').create();
    expect(await service.inspect(force: true), isNull);
    await expectLater(service.clean(), throwsStateError);
    expect(await file.readAsString(), before);
  });

  test(
    'storage breakdown separates imports from derived cache and ignores unrelated files',
    () async {
      await seed();
      await File(
        '${directory.path}/import_current.cache',
      ).writeAsString('cache');
      await File('${directory.path}/private-other.bin').writeAsString('other');
      final usage = await service.breakdown();
      expect(
        usage.importedBytes,
        await File('${directory.path}/${HistoryService.fileName}').length(),
      );
      expect(usage.cacheBytes, 5);
      expect(usage.hasImports, isTrue);
      final before = await File(
        '${directory.path}/${HistoryService.fileName}',
      ).readAsString();
      await service.clearDerivedCache();
      expect((await service.breakdown()).cacheBytes, 0);
      expect(
        await File(
          '${directory.path}/${HistoryService.fileName}',
        ).readAsString(),
        before,
      );
      expect(await DataService.loadWhitelist(path: directory.path), {'manual'});
    },
  );

  test(
    'deleting imported data preserves whitelist, settings and unrelated files',
    () async {
      await seed();
      await File(
        '${directory.path}/followers_legacy.json',
      ).writeAsString('legacy');
      await File('${directory.path}/unrelated.zip').writeAsString('original');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('google_drive_email', 'kept@example.com');
      await service.clearImports();
      final loaded = DataService.loadAppDataFromDirectory((
        directory.path,
        SortOption.dateDesc,
        null,
      ));
      expect(loaded.followers, isEmpty);
      expect(loaded.following, isEmpty);
      expect(loaded.whitelist, {'manual'});
      expect((await service.breakdown()).diskBytes, 0);
      expect((await service.breakdown()).hasImports, isFalse);
      expect(prefs.getString('google_drive_email'), 'kept@example.com');
      expect(
        await File('${directory.path}/unrelated.zip').readAsString(),
        'original',
      );
      await import(DateTime(2026, 12, 19), ['fresh'], first: true);
      expect(await DataService.loadWhitelist(path: directory.path), {'manual'});
    },
  );

  test(
    'a checkpoint preserves confirmed renames when later files are removed',
    () async {
      await HistoryService.importFiles(
        {
          'followers_1.json': profiles(['old', 'kept']),
          'following.json': profiles(['old', 'kept']),
        },
        date: DateTime(2024, 1, 1),
        path: directory.path,
      );
      await import(DateTime(2024, 2, 1), ['old', 'kept']);
      await HistoryService.importFiles(
        {
          'followers_1.json': profiles(['new', 'kept']),
          'following.json': profiles(['old', 'kept']),
        },
        date: DateTime(2026, 1, 1),
        path: directory.path,
        resolveUsernameChanges: (_) async => {'old': 'new'},
      );
      await import(DateTime(2026, 3, 1), ['new', 'kept', 'extra']);
      await import(DateTime(2026, 12, 1), ['new', 'kept', 'latest']);
      clock = DateTime(2027, 2, 1);
      expect((await service.clean()).removedImports, 2);
      final first = (await HistoryService.load(path: directory.path)).first;
      expect(first.checkpoint, isTrue);
      expect(first.usernameChanges, {'old': 'new'});
      final file = (await HistoryService.listImportedFiles(
        path: directory.path,
      )).first;
      await HistoryService.removeImportedFile(file, path: directory.path);
      expect(
        (await HistoryService.load(path: directory.path)).last.following.keys,
        ['kept', 'new'],
      );
    },
  );
}
