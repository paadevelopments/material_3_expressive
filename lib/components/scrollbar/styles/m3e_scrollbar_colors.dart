import 'package:flutter/widgets.dart';

/// Per-instance color overrides for an interactive `M3EScrollbar`.
///
/// Null fields fall back to `M3EScrollbarTheme`.
@immutable
class M3EScrollbarColors {
  /// Creates an interactive scrollbar color set.
  const M3EScrollbarColors({
    this.thumbColor,
    this.hoveredThumbColor,
    this.pressedThumbColor,
    this.draggedThumbColor,
    this.trackColor,
  });

  /// Idle thumb color.
  final Color? thumbColor;

  /// Thumb color while hovered.
  final Color? hoveredThumbColor;

  /// Thumb color while pressed.
  final Color? pressedThumbColor;

  /// Thumb color while dragged.
  final Color? draggedThumbColor;

  /// Track color.
  final Color? trackColor;

  /// Returns a copy with the given fields replaced.
  M3EScrollbarColors copyWith({
    Color? thumbColor,
    Color? hoveredThumbColor,
    Color? pressedThumbColor,
    Color? draggedThumbColor,
    Color? trackColor,
  }) {
    return M3EScrollbarColors(
      thumbColor: thumbColor ?? this.thumbColor,
      hoveredThumbColor: hoveredThumbColor ?? this.hoveredThumbColor,
      pressedThumbColor: pressedThumbColor ?? this.pressedThumbColor,
      draggedThumbColor: draggedThumbColor ?? this.draggedThumbColor,
      trackColor: trackColor ?? this.trackColor,
    );
  }

  /// Interpolates between this and [other].
  M3EScrollbarColors lerp(M3EScrollbarColors other, double t) {
    return M3EScrollbarColors(
      thumbColor: Color.lerp(thumbColor, other.thumbColor, t),
      hoveredThumbColor: Color.lerp(
        hoveredThumbColor,
        other.hoveredThumbColor,
        t,
      ),
      pressedThumbColor: Color.lerp(
        pressedThumbColor,
        other.pressedThumbColor,
        t,
      ),
      draggedThumbColor: Color.lerp(
        draggedThumbColor,
        other.draggedThumbColor,
        t,
      ),
      trackColor: Color.lerp(trackColor, other.trackColor, t),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is M3EScrollbarColors &&
        other.thumbColor == thumbColor &&
        other.hoveredThumbColor == hoveredThumbColor &&
        other.pressedThumbColor == pressedThumbColor &&
        other.draggedThumbColor == draggedThumbColor &&
        other.trackColor == trackColor;
  }

  @override
  int get hashCode => Object.hash(
    thumbColor,
    hoveredThumbColor,
    pressedThumbColor,
    draggedThumbColor,
    trackColor,
  );
}
