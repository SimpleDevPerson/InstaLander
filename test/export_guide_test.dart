import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instalander/l10n/app_localizations.dart';
import 'package:instalander/screens/onboarding_screen.dart';

void main() {
  Future<void> openGuide(
    WidgetTester tester, {
    Locale locale = const Locale('it'),
    double textScale = 1,
    Brightness brightness = Brightness.light,
    required Future<void> Function() onComplete,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(brightness: brightness),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: OnboardingScreen(
          mode: OnboardingMode.instagramExport,
          onComplete: onComplete,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, String method) async {
    final card = find.byKey(ValueKey('export-method-title-$method'));
    await tester.scrollUntilVisible(card, method == 'drive' ? -200 : 200);
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Drive guide explains scheduling, complete JSON data and app import',
    (tester) async {
      var completed = 0;
      await openGuide(
        tester,
        onComplete: () async {
          completed++;
        },
      );
      expect(find.text('Google Drive'), findsOneWidget);
      final local = find.byKey(const ValueKey('export-method-title-local'));
      await tester.scrollUntilVisible(local, 200);
      await tester.ensureVisible(local);
      await tester.pumpAndSettle();
      expect(find.text('Locale'), findsOneWidget);
      expect(
        find.textContaining('giornaliere, settimanali o mensili'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Non richiede di collegare alcun account'),
        findsOneWidget,
      );
      expect(find.byType(PageView), findsNothing);
      await choose(tester, 'drive');
      final strings = AppLocalizations.of(
        tester.element(find.byType(OnboardingScreen)),
      );
      for (final (index, title) in [
        (1, strings.accountsCenterTitle),
        (2, strings.requestDataTitle),
        (3, strings.driveGuideDestinationTitle),
        (4, strings.driveGuideDataTitle),
        (5, strings.driveGuideStartTitle),
        (6, strings.driveGuideImportTitle),
      ]) {
        expect(find.text('$index/6'), findsOneWidget);
        expect(find.text(title).hitTestable(), findsOneWidget);
        if (index == 4) {
          expect(find.textContaining('«Sempre»'), findsOneWidget);
          expect(find.textContaining('JSON'), findsOneWidget);
        }
        if (index < 6) {
          await tester.tap(find.text(strings.next));
          await tester.pumpAndSettle();
        }
      }
      expect(find.textContaining('separata dalla frequenza'), findsOneWidget);
      expect(completed, 0);
      await tester.tap(find.text(strings.backToReport));
      await tester.pumpAndSettle();
      expect(completed, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Back returns to method selection and switching starts at step one',
    (tester) async {
      await openGuide(tester, onComplete: () async {});
      await choose(tester, 'drive');
      await tester.tap(find.text('Avanti'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('1/6'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Come vuoi esportare i dati?'), findsOneWidget);
      await choose(tester, 'local');
      expect(find.text('1/6'), findsOneWidget);
      await tester.tap(find.text('Cambia metodo'));
      await tester.pumpAndSettle();
      await choose(tester, 'drive');
      expect(find.text('1/6'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  for (final language in ['it', 'en', 'es']) {
    for (final brightness in Brightness.values) {
      testWidgets(
        'Export choice and Drive guide fit narrow large text $language $brightness',
        (tester) async {
          tester.view.physicalSize = const Size(320, 640);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          var completed = false;
          await openGuide(
            tester,
            locale: Locale(language),
            textScale: 2,
            brightness: brightness,
            onComplete: () async {
              completed = true;
            },
          );
          final strings = AppLocalizations.of(
            tester.element(find.byType(OnboardingScreen)),
          );
          expect(tester.takeException(), isNull);
          final local = find.byKey(const ValueKey('export-method-title-local'));
          await tester.scrollUntilVisible(local, 200);
          await tester.ensureVisible(local);
          await tester.pumpAndSettle();
          expect(local.hitTestable(), findsOneWidget);
          await choose(tester, 'drive');
          for (var index = 0; index < 5; index++) {
            await tester.tap(find.text(strings.next).hitTestable());
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
          final description = find.text(strings.driveGuideImportDescription);
          await tester.ensureVisible(description);
          await tester.pumpAndSettle();
          expect(description, findsOneWidget);
          expect(find.text(strings.backToReport).hitTestable(), findsOneWidget);
          await tester.tap(find.text(strings.backToReport));
          await tester.pumpAndSettle();
          expect(completed, isTrue);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets(
    'Method selection can be skipped without choosing or linking an account',
    (tester) async {
      var completed = false;
      await openGuide(
        tester,
        onComplete: () async {
          completed = true;
        },
      );
      await tester.tap(find.text('Salta'));
      await tester.pumpAndSettle();
      expect(completed, isTrue);
      expect(find.byType(PageView), findsNothing);
    },
  );
}
