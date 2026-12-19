import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instalander/providers/app_provider.dart';
import 'package:instalander/screens/storage_screen.dart';
import 'package:instalander/services/profile_photo_service.dart';
import 'package:instalander/services/storage_cleanup_service.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ScreenStorage extends StorageCleanupService {
  int cacheClears = 0;
  @override
  Future<StorageBreakdown> breakdown() async => StorageBreakdown(
    importedBytes: 2 * 1024 * 1024,
    cacheBytes: cacheClears == 0 ? 1024 : 0,
    hasImports: true,
  );
  @override
  Future<void> clearDerivedCache() async {
    cacheClears++;
  }
}

class ScreenProvider extends AppProvider {
  int importClears = 0;
  @override
  Future<void> clearImportedData() async {
    importClears++;
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<(ScreenStorage, ScreenProvider, ProfilePhotoService)> open(
    WidgetTester tester,
  ) async {
    final storage = ScreenStorage();
    final app = ScreenProvider();
    final photos = ProfilePhotoService(
      download: (_, _) async => Uint8List(128),
    );
    await photos.load('profile', isNeeded: () => true);
    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>.value(
        value: app,
        child: MaterialApp(
          home: StorageScreen(service: storage, photos: photos),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return (storage, app, photos);
  }

  testWidgets(
    'storage screen clears independent caches without deleting imported data',
    (tester) async {
      final (storage, app, photos) = await open(tester);
      expect(find.text('Spazio e cronologia'), findsOneWidget);
      final cache = find.byKey(const ValueKey('storage-clear-cache'));
      await tester.ensureVisible(cache);
      await tester.pumpAndSettle();
      await tester.tap(cache);
      await tester.pumpAndSettle();
      expect(storage.cacheClears, 1);
      expect(app.importClears, 0);
      final preview = find.byKey(const ValueKey('storage-clear-photos'));
      await tester.ensureVisible(preview);
      await tester.pumpAndSettle();
      expect(find.text('RAM'), findsOneWidget);
      await tester.tap(preview);
      await tester.pumpAndSettle();
      expect(photos.cachedBytes, 0);
      expect(photos.cachedPhotoCount, 0);
      expect(app.importClears, 0);
      await tester.pumpWidget(const SizedBox.shrink());
      app.dispose();
    },
  );

  testWidgets(
    'import deletion requires confirmation and layout supports large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final storage = ScreenStorage();
      final app = ScreenProvider();
      await tester.pumpWidget(
        ChangeNotifierProvider<AppProvider>.value(
          value: app,
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.7)),
              child: child!,
            ),
            home: StorageScreen(service: storage),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final action = find.byKey(const ValueKey('storage-clear-imports'));
      await tester.ensureVisible(action);
      await tester.pumpAndSettle();
      await tester.tap(action);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();
      expect(app.importClears, 0);
      await tester.tap(action);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rimuovi'));
      await tester.pumpAndSettle();
      expect(app.importClears, 1);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      app.dispose();
    },
  );
}
