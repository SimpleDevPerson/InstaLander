import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instalander/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const channel = MethodChannel('com.simpledevperson.instalander/app_icon');

  setUp(() => SharedPreferences.setMockInitialValues({'app_icon_style': 2}));

  testWidgets(
    'Dark icon is saved before the launcher changes and survives reload',
    (tester) async {
      final nativeUpdate = Completer<void>();
      final messenger = tester.binding.defaultBinaryMessenger;
      var changed = false;
      int? savedAtChange;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.arguments == 'glowDark' && !changed) {
          changed = true;
          savedAtChange = (await SharedPreferences.getInstance()).getInt(
            'app_icon_style',
          );
          await nativeUpdate.future;
        }
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final provider = ThemeProvider();
      await tester.pumpAndSettle();
      final update = provider.setAppIconStyle(AppIconStyle.glowDark);
      await tester.pump();
      expect(changed, isTrue);
      expect(savedAtChange, 3);
      nativeUpdate.complete();
      await update;
      expect(provider.appIconStyle, AppIconStyle.glowDark);
      final reloaded = ThemeProvider();
      await tester.pumpAndSettle();
      expect(reloaded.appIconStyle, AppIconStyle.glowDark);
      provider.dispose();
      reloaded.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('Failed icon changes restore the preference and can be retried', (
    tester,
  ) async {
    var fail = true;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.arguments == 'glowDark' && fail) {
        throw PlatformException(code: 'icon_update_failed');
      }
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final provider = ThemeProvider();
    await tester.pumpAndSettle();
    await expectLater(
      provider.setAppIconStyle(AppIconStyle.glowDark),
      throwsA(isA<PlatformException>()),
    );
    expect(provider.appIconStyle, AppIconStyle.white);
    expect((await SharedPreferences.getInstance()).getInt('app_icon_style'), 2);
    fail = false;
    await provider.setAppIconStyle(AppIconStyle.glowDark);
    expect(provider.appIconStyle, AppIconStyle.glowDark);
    expect((await SharedPreferences.getInstance()).getInt('app_icon_style'), 3);
    provider.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Startup and rapid icon choices are applied in order', (
    tester,
  ) async {
    final startup = Completer<void>();
    final calls = <Object?>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.arguments);
      if (calls.length == 1) await startup.future;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final provider = ThemeProvider();
    await tester.pump();
    final dark = provider.setAppIconStyle(AppIconStyle.glowDark);
    final white = provider.setAppIconStyle(AppIconStyle.white);
    await tester.pump();
    expect(calls, ['white']);
    startup.complete();
    await Future.wait([dark, white]);
    expect(calls, ['white', 'glowDark', 'white']);
    expect(provider.appIconStyle, AppIconStyle.white);
    expect((await SharedPreferences.getInstance()).getInt('app_icon_style'), 2);
    provider.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
