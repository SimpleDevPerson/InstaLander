import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instalander/models/import_snapshot.dart';
import 'package:instalander/models/user.dart';
import 'package:instalander/models/username_change.dart';
import 'package:instalander/providers/app_provider.dart';
import 'package:instalander/services/data_service.dart';
import 'package:instalander/services/history_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

int _fixtureVersion = 0;

// Independent exports in these fixtures can have identical profiles while
// differing in their JSON bytes. The duplicate test reuses the same bytes.
List<int> profiles(List<String> names) => utf8.encode(
  '${jsonEncode([
    for (final name in names) {
        'string_list_data': [
          {'value': name, 'timestamp': 123},
        ],
      },
  ])}\n${' ' * _fixtureVersion++}',
);

void main() {
  late Directory directory;
  setUp(
    () async => directory = await Directory.systemTemp.createTemp(
      'instalander_history_',
    ),
  );
  tearDown(() async => directory.delete(recursive: true));

  AppDataSnapshot load() => DataService.loadAppDataFromDirectory((
    directory.path,
    SortOption.dateDesc,
    null,
  ));
  Future<List<UnfollowInterval>> loadTimeline() =>
      HistoryService.loadTimeline(path: directory.path);
  Future<void> import(
    Map<String, List<int>> files,
    int month, {
    ResolveUsernameChanges? resolve,
  }) => HistoryService.importFiles(
    files,
    date: DateTime(2026, month, 1),
    path: directory.path,
    resolveUsernameChanges: resolve,
  );

  test(
    'rejects the same followers file under a different name atomically',
    () async {
      final original = profiles(['saved']);
      await import({'followers_1.json': original}, 1);
      final state = File('${directory.path}/${HistoryService.fileName}');
      final before = await state.readAsString();
      await expectLater(
        import({
          'followers_2.json': original,
          'following.json': profiles(['ignored']),
        }, 2),
        throwsA(
          isA<DuplicateFollowerFileException>().having(
            (error) => error.name,
            'name',
            'followers_2.json',
          ),
        ),
      );
      expect(await state.readAsString(), before);
      expect(load().hasFollowingFile, isFalse);
    },
  );

  test(
    'removes one file in a batch and rebuilds inherited snapshots',
    () async {
      final original = profiles(['keep']);
      await import({
        'followers_1.json': profiles(['remove']),
        'followers_2.json': original,
        'following.json': profiles(['keep', 'remove']),
      }, 1);
      await import({
        'following.json': profiles(['keep', 'remove', 'new']),
      }, 2);
      Future<List<ImportFileEntry>> list() =>
          HistoryService.listImportedFiles(path: directory.path);
      Future<void> remove(ImportFileEntry entry) =>
          HistoryService.removeImportedFile(entry, path: directory.path);
      final files = await list();
      expect(files.map((entry) => entry.name), [
        'following.json',
        'followers_1.json',
        'followers_2.json',
        'following.json',
      ]);
      await remove(files[1]);
      expect(load().followers.keys, ['keep']);
      expect(load().nonFollowers.map((user) => user.username), [
        'remove',
        'new',
      ]);
      while ((await list()).isNotEmpty) {
        await remove((await list()).first);
      }
      expect(load().hasFollowersFile, isFalse);
      expect(load().hasFollowingFile, isFalse);
      await import({'followers_2.json': original}, 3);
      expect(load().followers.keys, ['keep']);
    },
  );

  test(
    'identifies legacy follower data and can remove the grouped import',
    () async {
      final original = profiles(['legacy']);
      await import({'followers.json': original}, 1);
      final file = File('${directory.path}/${HistoryService.fileName}');
      final state =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      (state['snapshots'] as List).single.remove('files');
      (state['snapshots'] as List).single.remove('fromGoogleDrive');
      await file.writeAsString(jsonEncode(state));

      await expectLater(
        import({
          'followers_1.json': profiles(['legacy']),
        }, 2),
        throwsA(isA<DuplicateFollowerFileException>()),
      );
      final entries = await HistoryService.listImportedFiles(
        path: directory.path,
      );
      expect(entries.single.name, isNull);
      expect(entries.single.fromGoogleDrive, isFalse);
      expect(
        (await HistoryService.load(
          path: directory.path,
        )).single.fromGoogleDrive,
        isFalse,
      );
      await HistoryService.removeImportedFile(
        entries.single,
        path: directory.path,
      );
      expect(load().hasFollowersFile, isFalse);
    },
  );

  test(
    'export artifacts remain available without contributing to counters',
    () async {
      await File(
        '${directory.path}/whitelist.txt',
      ).writeAsString('saved\nsaved__deleted__\n');
      await import({
        'followers.json': profiles(['mutual']),
        'following.json': profiles([
          'mutual',
          'visible',
          'visible__deleted__',
          'saved',
          'saved__deleted__',
        ]),
      }, 1);
      final data = load();
      expect(data.stats['visibleCount'], 1);
      expect(data.stats['notFollowingBackTotal'], 2);
      expect(data.stats['whitelist'], 1);
      expect(data.nonFollowers.map((user) => user.username), [
        'visible',
        'visible__deleted__',
      ]);
      expect(data.whitelist, {'saved', 'saved__deleted__'});
    },
  );

  test(
    'matches URL-only followers to following usernames after saving',
    () async {
      await import({
        'followers_1.json': utf8.encode(
          jsonEncode([
            {
              'title': '',
              'string_list_data': [
                {
                  'href': 'https://www.instagram.com/_u/Mario/',
                  'timestamp': 123,
                },
              ],
            },
          ]),
        ),
        'following.json': utf8.encode(
          jsonEncode({
            'relationships_following': [
              {'title': 'mario'},
              {'title': 'other'},
            ],
          }),
        ),
      }, 1);
      final data = load();
      expect(data.followers.keys, ['mario']);
      expect(data.following.keys, ['mario', 'other']);
      expect(data.nonFollowers.map((user) => user.username), ['other']);
      expect(data.stats['notFollowingBackTotal'], 1);
      expect(data.stats['followers'], 1);
      expect(data.hasFollowersFile && data.hasFollowingFile, isTrue);
    },
  );

  test(
    'confirmed rename preserves continuity and does not whitelist a mutual follower',
    () async {
      await import({
        'followers.json': profiles(['old', 'kept']),
        'following.json': profiles(['old', 'never']),
      }, 1);
      var prompted = false;
      await import(
        {
          'followers.json': profiles(['new', 'kept']),
        },
        2,
        resolve: (candidates) async {
          prompted = true;
          expect(candidates.single.previous.username, 'old');
          expect(candidates.single.possibleMatches.single.username, 'new');
          return {'old': 'new'};
        },
      );
      expect(prompted, isTrue);
      final data = load();
      expect(data.following.keys, ['never', 'new']);
      expect(data.whitelist, {'never'});
      expect((await loadTimeline()).single.users, isEmpty);
      expect((await loadTimeline()).single.newFollowerCount, 0);
      expect((await loadTimeline()).single.intermediateFollowerCount, 2);
      final rename = (await loadTimeline()).single.profiles.single;
      expect(rename.kind, TimelineProfileKind.renamed);
      expect(rename.previousUsername, 'old');
      expect(rename.user.username, 'new');
      expect(rename.user.timestamp, 123);
      final restored = await HistoryService.load(path: directory.path);
      expect(restored.first.followers.containsKey('old'), isTrue);
      expect(restored.last.usernameChanges, {'old': 'new'});
      await import({
        'followers.json': profiles(['kept']),
      }, 3);
      final timeline = await loadTimeline();
      expect(timeline.first.users.single.username, 'new');
      expect(timeline.last.users, isEmpty);
    },
  );

  test(
    'only a fresh following list can corroborate a possible deletion',
    () async {
      await import({
        'followers.json': profiles(['gone', 'unfollowed', 'later']),
        'following.json': profiles(['gone', 'unfollowed', 'later']),
      }, 1);
      await import({
        'followers.json': profiles(['later']),
        'following.json': profiles(['unfollowed', 'later']),
      }, 2);
      await import({'followers.json': profiles([])}, 3);

      final timeline = await loadTimeline();
      expect(timeline.first.profiles.single.kind, TimelineProfileKind.missing);
      expect(
        {
          for (final profile in timeline.last.profiles)
            profile.user.username: profile.kind,
        },
        {
          'gone': TimelineProfileKind.possiblyDeleted,
          'unfollowed': TimelineProfileKind.missing,
        },
      );
    },
  );

  for (final enabled in [false, true]) {
    test('automatic whitelist follows import preference: $enabled', () async {
      await File('${directory.path}/whitelist.txt').writeAsString('manual\n');
      await import({
        'followers.json': profiles(['kept', 'lost']),
        'following.json': profiles(['kept', 'lost', 'never']),
      }, 1);
      await HistoryService.importFiles(
        {
          'followers.json': profiles(['kept']),
        },
        date: DateTime(2026, 2, 1),
        path: directory.path,
        autoWhitelistOnImport: enabled,
      );
      final data = load();
      expect(data.whitelist, enabled ? {'manual', 'never'} : {'manual'});
      expect(data.followerSnapshotCount, 2);
      expect(data.followers.keys, ['kept']);
      expect(
        DataService.computeNonFollowers(
          data.followers,
          data.following,
          data.whitelist,
        ).map((user) => user.username).toSet(),
        enabled ? {'lost'} : {'lost', 'never'},
      );
    });
  }

  test(
    'detected unfollows stay visible across later imports unless excluded manually',
    () async {
      await File('${directory.path}/whitelist.txt').writeAsString('manual\n');
      await import({
        'followers.json': profiles(['lost', 'manual']),
        'following.json': profiles(['lost', 'manual', 'never']),
      }, 1);
      await import({'followers.json': profiles([])}, 2);
      await import({'followers.json': profiles([])}, 3);
      expect(load().nonFollowers.map((user) => user.username), ['lost']);
      expect(load().whitelist, {'manual', 'never'});
    },
  );

  test(
    'a former automatic exclusion expires when that account follows back',
    () async {
      await import({
        'followers.json': profiles([]),
        'following.json': profiles(['account']),
      }, 1);
      await import({'followers.json': profiles([])}, 2);
      expect(load().whitelist, {'account'});
      await import({
        'followers.json': profiles(['account']),
      }, 3);
      expect(load().whitelist, isEmpty);
      await import({'followers.json': profiles([])}, 4);
      expect(load().nonFollowers.map((user) => user.username), ['account']);
    },
  );

  test('confirmed rename moves a manual whitelist entry', () async {
    await File('${directory.path}/whitelist.txt').writeAsString('old\n');
    await import({
      'followers.json': profiles(['old']),
      'following.json': profiles(['old']),
    }, 1);
    await import(
      {
        'followers.json': profiles(['new']),
        'following.json': profiles(['new']),
      },
      2,
      resolve: (_) async => {'old': 'new'},
    );
    expect(load().whitelist, {'new'});
    expect(load().following.keys, ['new']);
  });

  test(
    'cancel leaves saved data unchanged; ignored candidates remain unfollows',
    () async {
      await import({
        'followers.json': profiles(['old']),
      }, 1);
      final file = File('${directory.path}/${HistoryService.fileName}');
      final before = await file.readAsString();
      await import(
        {
          'followers.json': profiles(['new']),
        },
        2,
        resolve: (_) async => null,
      );
      expect(await file.readAsString(), before);
      await import(
        {
          'followers.json': profiles(['new']),
        },
        2,
        resolve: (_) async => {},
      );
      final restored = await HistoryService.load(path: directory.path);
      expect(restored.last.usernameChanges, isEmpty);
      expect((await loadTimeline()).single.users.single.username, 'old');
    },
  );

  test(
    'ambiguous matches need one-to-one confirmation and invalid choices cannot commit',
    () async {
      await import({
        'followers.json': profiles(['old1', 'old2']),
      }, 1);
      final file = File('${directory.path}/${HistoryService.fileName}');
      final before = await file.readAsString();
      await expectLater(
        import(
          {
            'followers.json': profiles(['new1', 'new2']),
          },
          2,
          resolve: (candidates) async {
            expect(candidates, hasLength(2));
            expect(candidates.first.possibleMatches, hasLength(2));
            return {'old1': 'new1', 'old2': 'new1'};
          },
        ),
        throwsFormatException,
      );
      expect(await file.readAsString(), before);
      await expectLater(
        import(
          {
            'followers.json': profiles(['new1', 'new2']),
          },
          2,
          resolve: (_) async => {'old1': 'unrelated'},
        ),
        throwsFormatException,
      );
      expect(await file.readAsString(), before);
      await import(
        {
          'followers.json': profiles(['new1', 'new2']),
        },
        2,
        resolve: (_) async => {'old1': 'new1', 'old2': 'new2'},
      );
      expect((await loadTimeline()).single.users, isEmpty);
    },
  );

  test(
    'only missing and new names with identical positive timestamps are proposed',
    () {
      Map<String, InstagramUser> users(Map<String, int> times) => {
        for (final e in times.entries)
          e.key: InstagramUser(username: e.key, timestamp: e.value),
      };
      final candidates = UsernameChangeCandidate.find(
        users({'zero_old': 0, 'old': 123, 'different': 124, 'kept': 125}),
        users({
          'zero_new': 0,
          'new': 123,
          'nearby': 126,
          'kept': 125,
          'another': 125,
        }),
      );
      expect(candidates.single.previous.username, 'old');
      expect(candidates.single.possibleMatches.single.username, 'new');
    },
  );

  test(
    'persists old profiles and only excludes previously nonreciprocal accounts',
    () async {
      await import({
        'followers_1.json': profiles(['kept', 'lost', 'not_followed']),
        'following.json': profiles([
          'kept',
          'lost',
          'never_followed',
          'new_follower',
        ]),
      }, 1);
      expect(load().whitelist, isEmpty);
      await File('${directory.path}/ignored.json').writeAsString('invalid');
      await import({
        'followers_1.json': profiles(['kept', 'new_follower']),
        'following.json': profiles([
          'kept',
          'lost',
          'never_followed',
          'new_follower',
        ]),
      }, 2);
      final data = load();
      expect(data.followers.keys, ['kept', 'new_follower']);
      expect(data.whitelist, {'never_followed'});
      expect(data.nonFollowers.map((user) => user.username), ['lost']);
      final interval = (await loadTimeline()).single;
      expect(interval.users.map((u) => u.username), ['lost', 'not_followed']);
      expect(interval.previousDate, DateTime(2026, 1, 1));
      expect(interval.currentDate, DateTime(2026, 2, 1));
      final reloaded = await HistoryService.load(path: directory.path);
      expect(reloaded, hasLength(2));
      expect(reloaded.first.followers.keys, ['kept', 'lost', 'not_followed']);
      expect(reloaded.first.followers['lost']!.timestamp, 123);
    },
  );

  test(
    'treats multiple follower files as one snapshot and replaces old chunks',
    () async {
      await import({
        'followers_1.json': profiles(['first']),
        'followers_2.json': profiles(['second']),
      }, 1);
      expect(load().followerSnapshotCount, 1);
      await import({
        'followers.json': profiles(['first']),
      }, 2);
      expect(load().followers.keys, ['first']);
      expect((await loadTimeline()).single.users.single.username, 'second');
    },
  );

  test('following-only import never creates a follower comparison', () async {
    await import({
      'followers_1.json': profiles(['lost']),
      'following.json': profiles(['lost']),
    }, 1);
    await import({
      'following.json': profiles(['lost', 'other']),
    }, 2);
    expect(load().followers.keys, ['lost']);
    expect(load().whitelist, isEmpty);
    expect(load().followerSnapshotCount, 1);
    expect(await loadTimeline(), isEmpty);
    await import({'followers_1.json': profiles([])}, 3);
    expect(load().followers, isEmpty);
    expect(load().following.keys, ['lost', 'other']);
    expect(load().whitelist, {'other'});
    expect(load().nonFollowers.map((user) => user.username), ['lost']);
    final interval = (await loadTimeline()).single;
    expect(interval.previousDate, DateTime(2026, 1, 1));
    expect(interval.currentDate, DateTime(2026, 3, 1));
    expect(interval.users.single.username, 'lost');
  });

  test(
    'reloading the report refreshes the timeline after another import',
    () async {
      const channel = MethodChannel('plugins.flutter.io/path_provider');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (_) async => directory.path);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      SharedPreferences.setMockInitialValues({});

      await import({
        'followers.json': profiles(['first', 'second', 'kept']),
        'following.json': profiles(['first', 'second', 'kept', 'other']),
      }, 1);
      await import({
        'followers.json': profiles(['second', 'kept']),
      }, 2);

      final app = AppProvider();
      addTearDown(app.dispose);
      await app.initialize();
      expect(app.hasData, isTrue);
      final firstTimeline = app.savedTimeline!;
      expect((await firstTimeline).single.users.single.username, 'first');
      expect(app.savedTimeline, same(firstTimeline));

      await import({
        'followers.json': profiles(['kept']),
      }, 3);
      await app.loadJsonFiles(const []);
      final updated = (await app.savedTimeline)!;
      expect(updated.map((i) => i.users.single.username), ['second', 'first']);
    },
  );

  test('invalid import and backwards date preserve saved state', () async {
    await import({
      'followers_1.json': profiles(['safe']),
    }, 2);
    final file = File('${directory.path}/${HistoryService.fileName}');
    final before = await file.readAsString();
    for (final invalid in [
      utf8.encode('{bad'),
      utf8.encode('[{"invalid":true}]'),
    ]) {
      await expectLater(
        import({
          'followers_1.json': profiles(['changed']),
          'following.json': invalid,
        }, 3),
        throwsFormatException,
      );
      expect(await file.readAsString(), before);
    }
    await expectLater(
      import({
        'followers_1.json': profiles(['old']),
      }, 1),
      throwsFormatException,
    );
    expect(await file.readAsString(), before);
    await import({
      'followers_1.json': profiles(['safe']),
    }, 3);
    expect(load().followerSnapshotCount, 2);
  });

  test('migrates existing raw JSONs and keeps the manual whitelist', () async {
    final legacy = File('${directory.path}/followers_2.json');
    await legacy.writeAsBytes(profiles(['legacy']));
    await legacy.setLastModified(DateTime(2026, 1, 1));
    await File(
      '${directory.path}/following.json',
    ).writeAsBytes(profiles(['legacy', 'manual']));
    await File('${directory.path}/whitelist.txt').writeAsString('manual\n');
    await import({
      'followers_1.json': profiles(['current']),
    }, 2);
    final data = load();
    expect(data.followerSnapshotCount, 2);
    final interval = (await loadTimeline()).single;
    expect(interval.estimatedDate, isTrue);
    expect(interval.users.single.username, 'legacy');
    expect(data.followers.keys, ['current']);
    expect(data.whitelist, {'manual'});
    expect(data.nonFollowers.map((user) => user.username), ['legacy']);
  });
}
