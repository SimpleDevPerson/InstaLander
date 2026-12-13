import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instalander/l10n/app_strings.dart';
import 'package:instalander/providers/app_provider.dart';
import 'package:instalander/providers/theme_provider.dart';
import 'package:instalander/screens/settings_screen.dart';
import 'package:instalander/theme/app_theme.dart';
import 'package:instalander/widgets/drive_sync_settings.dart';
import 'package:instalander/widgets/settings_toggle_tile.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final (label, theme) in [
    ('Samsung light', AppTheme.samsungLightTheme),
    ('Samsung dark', AppTheme.samsungDarkTheme),
    ('Material light', AppTheme.lightTheme),
    ('Material dark', AppTheme.darkTheme),
  ]) {
    testWidgets('Drive card surfaces align with other settings in $label', (
      tester,
    ) async {
      final app = AppProvider();
      final themeProvider = ThemeProvider();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AppProvider>.value(value: app),
            ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
          ],
          child: MaterialApp(theme: theme, home: const SettingsScreen()),
        ),
      );
      await tester.pumpAndSettle();
      final drive = find.byKey(const ValueKey('drive-settings-card'));

      Rect surface(Finder card) => tester.getRect(
        find.descendant(of: card, matching: find.byType(Material)).first,
      );
      final referenceTile = find.byWidgetPredicate(
        (widget) =>
            widget is SettingsToggleTile &&
            widget.title == AppStrings.current.autoWhitelist,
      );
      await tester.scrollUntilVisible(referenceTile, 300);
      await tester.pumpAndSettle();
      final reference = find
          .ancestor(of: referenceTile, matching: find.byType(Card))
          .first;
      final expected = surface(reference);
      await tester.scrollUntilVisible(drive, 200);
      await tester.pumpAndSettle();
      final actual = surface(drive);
      expect(actual.left, expected.left);
      expect(actual.width, expected.width);

      final automatic = find.byType(DriveSyncSettingsCard);
      await tester.ensureVisible(automatic);
      await tester.pumpAndSettle();
      final automaticSurface = surface(automatic);
      expect(automaticSurface.left, expected.left);
      expect(automaticSurface.width, expected.width);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      app.dispose();
      themeProvider.dispose();
    });
  }
}
