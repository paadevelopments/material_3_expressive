import 'package:flutter/widgets.dart';

import '../utils/m3e_scrollbar_geometry.dart';

/// Paints the track and thumb for `M3EScrollbar`.
class M3EScrollbarPainter extends CustomPainter {
  /// Creates a scrollbar painter.
  const M3EScrollbarPainter({
    required this.geometry,
    required this.thumbColor,
    required this.trackColor,
    required this.opacity,
  });

  /// Resolved scrollbar geometry.
  final M3EScrollbarGeometry geometry;

  /// Thumb color before the fade [opacity] is applied.
  final Color thumbColor;

  /// Track color before the fade [opacity] is applied.
  final Color trackColor;

  /// Fade opacity in `0..1`.
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    if (!geometry.isVisible || opacity <= 0) {
      return;
    }

    final double fade = opacity.clamp(0.0, 1.0);
    final Color resolvedTrack = trackColor.withValues(
      alpha: trackColor.a * fade,
    );
    final Color resolvedThumb = thumbColor.withValues(
      alpha: thumbColor.a * fade,
    );

    if (resolvedTrack.a > 0) {
      canvas.drawRect(geometry.trackRect(size), Paint()..color = resolvedTrack);
    }

    if (resolvedThumb.a > 0) {
      final radius = Radius.circular(geometry.thickness / 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(geometry.thumbRect(size), radius),
        Paint()..color = resolvedThumb,
      );
    }
  }

  @override
  bool shouldRepaint(covariant M3EScrollbarPainter oldDelegate) {
    return oldDelegate.geometry != geometry ||
        oldDelegate.thumbColor != thumbColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.opacity != opacity;
  }
}
