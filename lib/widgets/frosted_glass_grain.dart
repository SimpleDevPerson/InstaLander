import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';

/// Static monochrome grain over the blurred glass, below the navigation icons.
class FrostedGlassGrain extends StatelessWidget {
  const FrostedGlassGrain({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(
      child: CustomPaint(
        isComplex: true,
        painter: _GrainPainter(
          brightness: Theme.of(context).brightness,
          pixelRatio: MediaQuery.devicePixelRatioOf(context),
        ),
      ),
    ),
  );
}

class _GrainPainter extends CustomPainter {
  _GrainPainter({required this.brightness, required this.pixelRatio});

  final Brightness brightness;
  final double pixelRatio;
  Size? _size;
  Float32List _light = Float32List(0);
  Float32List _dark = Float32List(0);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    if (_size != size) {
      _size = size;
      // Reuse a deterministic pattern: no shimmer as the active tab moves.
      final random = Random(417);
      final count = (size.width * size.height * 0.4).round();
      _light = Float32List(count * 2);
      _dark = Float32List(count * 2);
      for (var i = 0; i < count * 2; i += 2) {
        _light[i] = random.nextDouble() * size.width;
        _light[i + 1] = random.nextDouble() * size.height;
        _dark[i] = random.nextDouble() * size.width;
        _dark[i + 1] = random.nextDouble() * size.height;
      }
    }
    final darkTheme = brightness == Brightness.dark;
    final paint = Paint()
      ..strokeWidth = (1.2 / pixelRatio).clamp(0.45, 0.8)
      ..strokeCap = StrokeCap.square
      ..isAntiAlias = false;
    canvas.drawRawPoints(
      PointMode.points,
      _dark,
      paint..color = Colors.black.withValues(alpha: darkTheme ? 0.024 : 0.028),
    );
    canvas.drawRawPoints(
      PointMode.points,
      _light,
      paint..color = Colors.white.withValues(alpha: darkTheme ? 0.04 : 0.032),
    );
  }

  @override
  bool shouldRepaint(_GrainPainter oldDelegate) =>
      oldDelegate.brightness != brightness ||
      oldDelegate.pixelRatio != pixelRatio;
}
