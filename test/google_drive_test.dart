import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instalander/models/import_snapshot.dart';
import 'package:instalander/models/username_change.dart';
import 'package:instalander/providers/app_provider.dart';
import 'package:instalander/screens/google_drive_screen.dart';
import 'package:instalander/services/data_service.dart';
import 'package:instalander/services/google_drive_service.dart';
import 'package:instalander/services/history_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

DriveResponse jsonResponse(Object value, {int status = 200}) =>
    (status: status, bytes: Uint8List.fromList(utf8.encode(jsonEncode(value))));

Map<String, Object> driveFile(
  String id,
  String name, {
  bool folder = false,
  String? date = '2026-01-02T10:00:00Z',
}) => {
  'id': id,
  'name': name,
  'mimeType': folder
      ? 'application/vnd.google-apps.folder'
      : 'application/octet-stream',
  'modifiedTime': ?date,
  'version': '1',
};

List<int> profiles(List<String> users) => utf8.encode(
  jsonEncode([
    for (final user in users)
      {
        'string_list_data': [
          {'value': user, 'timestamp': 1},
        ],
      },
  ]),
);

DriveItem folder(String id) =>
    DriveItem(id: id, name: id, mimeType: 'application/vnd.google-apps.folder');

class DriveImportProvider extends AppProvider {
  final imports = <ArchiveImportMode>[];
  @override
  bool get hasFollowersFile => false;
  @override
  bool get hasFollowingFile => false;
  @override
  bool get hasData => false;
  @override
  Future<void> loadDriveFiles(
    Map<String, List<int>> files, {
    required DateTime exportDate,
    required ArchiveImportMode mode,
    String? driveExportId,
    ResolveUsernameChanges? resolveUsernameChanges,
  }) async {
    imports.add(mode);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.simpledevperson.instalander/google_drive');
  const reminders = MethodChannel('com.simpledevperson.instalander/reminders');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final nativeCalls = <MethodCall>[];
  var authorizations = 0;
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'instagram_export_notice_shown': true,
    });
    nativeCalls.clear();
    authorizations = 0;
    messenger.setMockMethodCallHandler(reminders, (_) async => true);
    messenger.setMockMethodCallHandler(channel, (call) async {
      nativeCalls.add(call);
      if (call.method == 'authorize') return 'token-${++authorizations}';
      return null;
    });
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    messenger.setMockMethodCallHandler(reminders, null);
  });

  test(
    'a background session bounds network requests independently of folders',
    () async {
      var requests = 0;
      final service = GoogleDriveService(
        request: (_, _, _) async {
          requests++;
          return jsonResponse({'files': []});
        },
      );
      await expectLater(
        service.withSession(() async {
          for (var i = 0; i < 300; i++) {
            await service.listFolder('root');
          }
        }, bounded: true),
        throwsA(isA<DriveFailure>().having((e) => e.code, 'code', 'budget')),
      );
      expect(requests, 256);
      await service.listFolder('root');
      expect(requests, 257);
    },
  );

  test(
    'connect remembers account and folder, never persists access tokens, and disconnect revokes access',
    () async {
      final service = GoogleDriveService(
        request: (uri, token, limit) async => jsonResponse({
          'user': {'emailAddress': 'test@example.com'},
        }),
      );
      await service.connect();
      await service.rememberFolder('exports', 'Instagram exports');
      final restored = GoogleDriveService();
      await restored.restore();
      expect(restored.email, 'test@example.com');
      expect(restored.folderId, 'exports');
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getKeys().any((key) => '${prefs.get(key)}'.contains('token-')),
        isFalse,
      );
      await restored.disconnect();
      expect(nativeCalls.last.method, 'disconnect');
      expect((nativeCalls.last.arguments as Map)['email'], 'test@example.com');
      expect(
        prefs.getKeys().where((key) => key.startsWith('google_drive_')),
        isEmpty,
      );
      expect(restored.connected, isFalse);
    },
  );

  test(
    'refresh lists all pages without caching and filters unrelated files',
    () async {
      var requests = 0;
      final service = GoogleDriveService(
        request: (uri, token, limit) async {
          expect(uri.host, 'www.googleapis.com');
          expect(
            uri.queryParameters['q'],
            "'exports' in parents and trashed = false",
          );
          requests++;
          return jsonResponse(
            uri.queryParameters['pageToken'] == null
                ? {
                    'nextPageToken': 'page2',
                    'files': [
                      driveFile('photo', 'photo.jpg'),
                      driveFile('sub', 'new-export', folder: true),
                    ],
                  }
                : {
                    'files': [
                      driveFile('zip', 'new.zip'),
                      driveFile('json', 'followers_1.json'),
                    ],
                  },
          );
        },
      );
      expect((await service.listFolder('exports')).map((file) => file.id), [
        'sub',
        'zip',
        'json',
      ]);
      await service.listFolder('exports');
      expect(requests, 4);
    },
  );

  test(
    'discovers new Meta exports in root across pages, sorted by export date',
    () async {
      var refreshed = false;
      final service = GoogleDriveService(
        request: (uri, token, limit) async {
          expect(
            uri.queryParameters['q'],
            "'root' in parents and trashed = false and name contains 'meta-'",
          );
          if (uri.queryParameters['pageToken'] != null) {
            return jsonResponse({
              'files': [
                driveFile('latest', 'meta-2026-Dec-10-02-58-32', folder: true),
                if (refreshed)
                  driveFile('next', 'meta-2026-Dec-11-02-58-32.zip'),
              ],
            });
          }
          return jsonResponse({
            'nextPageToken': 'next',
            'files': [
              driveFile('old', 'meta-2026-Nov-30-02-58-32', folder: true),
              driveFile('private', 'Personal documents', folder: true),
              driveFile('invalid', 'meta-2026-Feb-30-02-58-32', folder: true),
              driveFile(
                'invalid-hour',
                'meta-2026-Dec-10-25-58-32',
                folder: true,
              ),
              driveFile('fake', 'meta-2026-Dec-10-02-58-32.json'),
            ],
          });
        },
      );
      await service.rememberFolder('old', 'Previous export');
      expect((await service.discoverExports()).map((item) => item.id), [
        'latest',
        'old',
      ]);
      refreshed = true;
      expect((await service.discoverExports()).map((item) => item.id), [
        'next',
        'latest',
        'old',
      ]);
    },
  );

  test('Meta folder imports its nested ZIP and uses the export date', () async {
    final archive = Archive()
      ..addFile(
        ArchiveFile(
          'connections/followers_and_following/followers_1.json',
          profiles(['kept']).length,
          profiles(['kept']),
        ),
      );
    final zipped = Uint8List.fromList(ZipEncoder().encode(archive));
    final service = GoogleDriveService(
      request: (uri, token, limit) async {
        if (uri.path.endsWith('/files')) {
          return jsonResponse({
            'files': [driveFile('zip', 'export.zip', date: null)],
          });
        }
        return (status: 200, bytes: zipped);
      },
    );
    final export = await service.readExport(
      const DriveItem(
        id: 'meta',
        name: 'meta-2026-Jan-02-02-58-32',
        mimeType: 'application/vnd.google-apps.folder',
      ),
    );
    expect(export.date, DateTime(2026, 1, 2));
    expect(export.files.keys, ['followers_1.json']);
  });

  test(
    'does not merge multiple ZIPs in a Meta folder or download partial selections',
    () async {
      final service = GoogleDriveService(
        request: (uri, token, limit) async {
          expect(uri.path, '/drive/v3/files');
          return jsonResponse({
            'files': [driveFile('a', 'one.zip'), driveFile('b', 'two.zip')],
          });
        },
      );
      await expectLater(
        service.readExport(folder('meta')),
        throwsA(
          isA<DriveFailure>().having(
            (error) => error.code,
            'code',
            'multipleExports',
          ),
        ),
      );
    },
  );

  test(
    'expired token is cleared and retried once with a fresh authorization',
    () async {
      final tokens = <String>[];
      final service = GoogleDriveService(
        request: (uri, token, limit) async {
          tokens.add(token);
          return jsonResponse({
            'files': [],
          }, status: tokens.length == 1 ? 401 : 200);
        },
      );
      await service.listFolder('root');
      expect(tokens, ['token-1', 'token-2']);
      expect(nativeCalls.map((call) => call.method), [
        'authorize',
        'clearToken',
        'authorize',
      ]);
    },
  );

  test('persistent unauthorized response stops after one retry', () async {
    var requests = 0;
    final service = GoogleDriveService(
      request: (uri, token, limit) async {
        requests++;
        return jsonResponse({}, status: 401);
      },
    );
    await expectLater(service.listFolder('root'), throwsA(isA<DriveFailure>()));
    expect(requests, 2);
  });

  test(
    'folder read collects multipart followers and following from the same export',
    () async {
      final service = GoogleDriveService(
        request: (uri, token, limit) async {
          if (uri.path.endsWith('/files')) {
            return jsonResponse({
              'files': uri.queryParameters['q']!.contains("'export'")
                  ? [
                      driveFile(
                        'connections',
                        'followers_and_following',
                        folder: true,
                      ),
                    ]
                  : [
                      driveFile('f1', 'followers_1.json'),
                      driveFile('f2', 'followers_2.json'),
                      driveFile('following', 'following.json'),
                    ],
            });
          }
          return (
            status: 200,
            bytes: Uint8List.fromList(profiles([uri.path.split('/').last])),
          );
        },
      );
      final export = await service.readExport(folder('export'));
      expect(export.files.keys, [
        'followers_1.json',
        'followers_2.json',
        'following.json',
      ]);
      expect(export.date, DateTime(2026, 1, 2));
    },
  );

  test('two export folders are never merged or downloaded together', () async {
    var downloads = 0;
    final service = GoogleDriveService(
      request: (uri, token, limit) async {
        if (!uri.path.endsWith('/files')) {
          downloads++;
          return jsonResponse({});
        }
        final parent = uri.queryParameters['q']!;
        return jsonResponse({
          'files': parent.contains("'root'")
              ? [
                  driveFile('older', 'older', folder: true),
                  driveFile('newer', 'newer', folder: true),
                ]
              : [driveFile('followers', 'followers_1.json')],
        });
      },
    );
    await expectLater(
      service.readExport(folder('root')),
      throwsA(
        isA<DriveFailure>().having((e) => e.code, 'code', 'multipleExports'),
      ),
    );
    expect(downloads, 0);
  });

  test(
    'ZIP content is decoded using the same importer as local archives',
    () async {
      final zip = Archive()
        ..add(
          ArchiveFile.string(
            'connections/followers_1.json',
            utf8.decode(profiles(['one'])),
          ),
        )
        ..add(
          ArchiveFile.string(
            'connections/following.json',
            utf8.decode(profiles(['one', 'two'])),
          ),
        );
      final bytes = Uint8List.fromList(ZipEncoder().encode(zip));
      final service = GoogleDriveService(
        request: (uri, token, limit) async => (status: 200, bytes: bytes),
      );
      final export = await service.readExport(
        const DriveItem(
          id: 'zip',
          name: 'instagram.zip',
          mimeType: 'application/zip',
        ),
      );
      expect(export.files.keys, ['followers_1.json', 'following.json']);
      expect(export.date, isNull);
      await expectLater(
        DataService.extractArchiveFiles(bytes, maxExpandedBytes: 1),
        throwsFormatException,
      );
    },
  );

  test(
    'missing or differing JSON dates require manual date selection',
    () async {
      for (final secondDate in [null, '2026-01-03T10:00:00Z']) {
        final service = GoogleDriveService(
          request: (uri, token, limit) async => uri.path.endsWith('/files')
              ? jsonResponse({
                  'files': [
                    driveFile('one', 'followers_1.json'),
                    driveFile('two', 'following.json', date: secondDate),
                  ],
                })
              : (status: 200, bytes: Uint8List.fromList(profiles(['one']))),
        );
        expect((await service.readExport(folder('export'))).date, isNull);
      }
    },
  );

  test(
    'oversized download is rejected before requesting file contents',
    () async {
      var requests = 0;
      final service = GoogleDriveService(
        request: (uri, token, limit) async {
          requests++;
          return jsonResponse({});
        },
      );
      await expectLater(
        service.readExport(
          const DriveItem(
            id: 'zip',
            name: 'export.zip',
            mimeType: 'application/zip',
            size: GoogleDriveService.maxDownloadBytes + 1,
          ),
        ),
        throwsA(isA<DriveFailure>().having((e) => e.code, 'code', 'tooLarge')),
      );
      expect(requests, 0);
    },
  );

  test(
    'Drive import preserves history and following, detects duplicate followers atomically',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'instalander_drive_',
      );
      const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
      messenger.setMockMethodCallHandler(
        pathChannel,
        (_) async => directory.path,
      );
      addTearDown(() async {
        messenger.setMockMethodCallHandler(pathChannel, null);
        await directory.delete(recursive: true);
      });
      final app = AppProvider();
      addTearDown(app.dispose);
      await app.loadDriveFiles(
        {
          'followers_1.json': profiles(['kept', 'lost']),
          'following.json': profiles(['kept', 'lost']),
        },
        exportDate: DateTime(2026, 1, 1),
        mode: ArchiveImportMode.all,
      );
      final current = {
        'followers_1.json': profiles(['kept']),
        'following.json': profiles(['replacement']),
      };
      await app.loadDriveFiles(
        current,
        exportDate: DateTime(2026, 2, 1),
        mode: ArchiveImportMode.followersOnly,
      );
      expect(app.errorMessage, isNull);
      expect(app.following.keys, ['kept', 'lost']);
      expect(app.followers.keys, ['kept']);
      expect(
        (await HistoryService.loadTimeline(
          path: directory.path,
        )).single.users.single.username,
        'lost',
      );
      expect(
        (await HistoryService.listImportedFiles(
          path: directory.path,
        )).every((file) => file.fromGoogleDrive),
        isTrue,
      );
      final state = File('${directory.path}/${HistoryService.fileName}');
      final before = await state.readAsString();
      await expectLater(
        app.loadDriveFiles(
          current,
          exportDate: DateTime(2026, 3, 1),
          mode: ArchiveImportMode.followersOnly,
        ),
        throwsA(isA<DuplicateFollowerFileException>()),
      );
      expect(await state.readAsString(), before);
      await app.loadDriveFiles(
        current,
        exportDate: DateTime(2026, 3, 1),
        mode: ArchiveImportMode.restart,
      );
      expect((await HistoryService.load(path: directory.path)), hasLength(1));
      expect(app.following.keys, ['replacement']);
      final imported = await HistoryService.listImportedFiles(
        path: directory.path,
      );
      await HistoryService.removeImportedFile(
        imported.first,
        path: directory.path,
      );
      expect(
        (await HistoryService.listImportedFiles(
          path: directory.path,
        )).single.fromGoogleDrive,
        isTrue,
      );
    },
  );

  testWidgets('Drive configuration errors leave the account disconnected', (
    tester,
  ) async {
    messenger.setMockMethodCallHandler(channel, (_) async {
      throw PlatformException(code: 'drive_not_configured');
    });
    final service = GoogleDriveService();
    await tester.pumpWidget(
      MaterialApp(home: GoogleDriveScreen(service: service)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('drive-connect')));
    await tester.pumpAndSettle();
    expect(find.textContaining('non è ancora configurato'), findsOneWidget);
    expect(service.connected, isFalse);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  test('manual Drive imports notify only after a committed update', () async {
    final directory = await Directory.systemTemp.createTemp(
      'drive-notification-',
    );
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    const sync = MethodChannel('com.simpledevperson.instalander/drive_sync');
    final notifications = <Object?>[];
    messenger.setMockMethodCallHandler(paths, (_) async => directory.path);
    messenger.setMockMethodCallHandler(sync, (call) async {
      if (call.method == 'notifyUpdated') notifications.add(call.arguments);
      return null;
    });
    addTearDown(() async {
      messenger.setMockMethodCallHandler(paths, null);
      messenger.setMockMethodCallHandler(sync, null);
      await directory.delete(recursive: true);
    });
    final app = AppProvider();
    addTearDown(app.dispose);
    final initial = {
      'followers_1.json': profiles(['old']),
      'following.json': profiles(['old']),
    };
    await app.loadDriveFiles(
      initial,
      exportDate: DateTime(2026, 1, 1),
      mode: ArchiveImportMode.all,
    );
    expect(notifications, [1]);
    await app.loadDriveFiles(
      {
        'followers_1.json': profiles(['new']),
      },
      exportDate: DateTime(2026, 1, 2),
      mode: ArchiveImportMode.followersOnly,
      resolveUsernameChanges: (_) async => null,
    );
    expect(notifications, [1]);
    expect(app.followers.keys, ['old']);
    await expectLater(
      app.loadDriveFiles(
        initial,
        exportDate: DateTime(2026, 1, 3),
        mode: ArchiveImportMode.all,
      ),
      throwsA(isA<DuplicateFollowerFileException>()),
    );
    expect(notifications, [1]);
  });

  testWidgets('Drive remains scrollable on a narrow screen with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({
      'google_drive_email': 'test@example.com',
    });
    final service = GoogleDriveService(
      request: (uri, token, limit) async => jsonResponse({'files': []}),
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: GoogleDriveScreen(service: service),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets(
    'Drive connection, folder browsing and grouped import are accessible on Android',
    (tester) async {
      final service = GoogleDriveService(
        request: (uri, token, limit) async {
          if (uri.path.endsWith('/about')) {
            return jsonResponse({
              'user': {'emailAddress': 'test@example.com'},
            });
          }
          if (uri.path.endsWith('/files')) {
            return jsonResponse({
              'files': uri.queryParameters['q']!.contains("'root'")
                  ? [driveFile('export', 'Instagram export', folder: true)]
                  : [
                      driveFile('one', 'followers_1.json'),
                      driveFile('two', 'following.json'),
                    ],
            });
          }
          return (status: 200, bytes: Uint8List.fromList(profiles(['kept'])));
        },
      );
      final app = DriveImportProvider();
      await tester.pumpWidget(
        ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(home: GoogleDriveScreen(service: service)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('drive-connect')));
      await tester.pumpAndSettle();
      expect(find.text('test@example.com'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.home_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Instagram export'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Importa questa esportazione'));
      await tester.pumpAndSettle();
      expect(app.imports, [ArchiveImportMode.all]);
      expect(
        find.text('Esportazione importata da Google Drive.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      app.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
  testWidgets(
    'reopening Drive discovers root exports and refresh finds a new folder for direct import',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'google_drive_email': 'test@example.com',
        'google_drive_folder': 'old',
      });
      var refreshed = false;
      final service = GoogleDriveService(
        request: (uri, token, limit) async {
          if (uri.path.endsWith('/files')) {
            final root = uri.queryParameters['q']!.contains("'root'");
            return jsonResponse({
              'files': root
                  ? [
                      driveFile(
                        'old',
                        'meta-2026-Jan-01-02-58-32',
                        folder: true,
                      ),
                      if (refreshed)
                        driveFile(
                          'new',
                          'meta-2026-Jan-02-02-58-32',
                          folder: true,
                        ),
                    ]
                  : [driveFile('followers', 'followers_1.json')],
            });
          }
          return (status: 200, bytes: Uint8List.fromList(profiles(['kept'])));
        },
      );
      final app = DriveImportProvider();
      await tester.pumpWidget(
        ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(home: GoogleDriveScreen(service: service)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('meta-2026-Jan-01-02-58-32'), findsOneWidget);
      refreshed = true;
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();
      final newest = find.text('meta-2026-Jan-02-02-58-32');
      expect(
        tester.getTopLeft(newest).dy,
        lessThan(tester.getTopLeft(find.text('meta-2026-Jan-01-02-58-32')).dy),
      );
      await tester.tap(newest);
      await tester.pumpAndSettle();
      expect(app.imports, [ArchiveImportMode.all]);
      expect(find.byType(DatePickerDialog), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      app.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
