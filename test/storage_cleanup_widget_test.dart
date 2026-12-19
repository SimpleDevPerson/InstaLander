import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instalander/providers/app_provider.dart';
import 'package:instalander/services/storage_cleanup_service.dart';
import 'package:instalander/widgets/storage_cleanup.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CleanupProvider extends AppProvider {
  int cleans = 0;
  @override
  Future<StorageCleanupResult> cleanOldData() async {
    cleans++;
    return const StorageCleanupResult(7, 1024 * 1024);
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<CleanupProvider> open(WidgetTester tester) async {
    final provider = CleanupProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider<AppProvider>.value(
        value: provider,
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showStorageCleanupDialog(
                  context,
                  const StorageAssessment(80 * 1024 * 1024, 7),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    return provider;
  }

  testWidgets(
    'storage warning explains retention and cancellation never cleans data',
    (tester) async {
      final provider = await open(tester);
      expect(find.text('Libera spazio nell’app'), findsOneWidget);
      expect(find.textContaining('12 mesi'), findsWidgets);
      expect(
        (tester.widget<CheckboxListTile>(find.byType(CheckboxListTile))).value,
        isFalse,
      );
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();
      expect(provider.cleans, 0);
      expect(await StorageCleanupService.instance.automaticEnabled(), isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
      provider.dispose();
    },
  );

  testWidgets('cleanup and future automation require an explicit action', (
    tester,
  ) async {
    final provider = await open(tester);
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    expect(await StorageCleanupService.instance.automaticEnabled(), isFalse);
    await tester.tap(find.text('Pulisci dati vecchi'));
    await tester.pumpAndSettle();
    expect(provider.cleans, 1);
    expect(await StorageCleanupService.instance.automaticEnabled(), isTrue);
    expect(
      find.text('Pulizia completata. Importazioni eliminate: 7.'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    provider.dispose();
  });
}
