import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:instalander/theme/app_theme.dart';
import 'package:instalander/widgets/one_ui_segmented_selector.dart';

void main() {
  for (final (name, theme) in [
    ('One UI light', AppTheme.samsungLightTheme),
    ('One UI dark', AppTheme.samsungDarkTheme),
  ]) {
    testWidgets('Selector has no lingering touch tint in $name', (
      tester,
    ) async {
      var selected = 0;
      final boundaryKey = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            body: Center(
              child: RepaintBoundary(
                key: boundaryKey,
                child: SizedBox(
                  width: 320,
                  child: StatefulBuilder(
                    builder: (context, update) => OneUiSegmentedSelector<int>(
                      value: selected,
                      options: const [
                        SelectorOption(0, 'Profili'),
                        SelectorOption(1, 'File importati'),
                      ],
                      onChanged: (value) => update(() => selected = value),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      Future<List<int>> sample(int x, int y) async {
        final boundary =
            boundaryKey.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
        return (await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 1);
          final bytes = (await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          ))!;
          final start = (y * image.width + x) * 4;
          final pixel = List<int>.generate(
            4,
            (index) => bytes.getUint8(start + index),
          );
          image.dispose();
          return pixel;
        }))!;
      }

      final trackBefore = await sample(240, 13);
      final thumbBefore = await sample(80, 13);
      final target = find.widgetWithText(TextButton, 'File importati');
      final touch = await tester.startGesture(tester.getCenter(target));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        await sample(240, 13),
        trackBefore,
        reason: 'Pressing must not tint the track before the indicator arrives',
      );
      await touch.up();
      await tester.pumpAndSettle();
      expect(selected, 1);
      expect(await sample(240, 13), thumbBefore);
      expect(await sample(80, 13), trackBefore);

      final oldThumb = await sample(240, 13);
      final secondTouch = await tester.startGesture(tester.getCenter(target));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        await sample(240, 13),
        oldThumb,
        reason: 'Holding the active tab must not recolor the indicator',
      );
      await secondTouch.up();
      await tester.pumpAndSettle();
    });
  }
}
