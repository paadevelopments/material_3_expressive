import 'package:flutter/widgets.dart';

import '../../../foundations/foundations.dart';

/// Theme values for `M3EScrollbar`.
///
/// Values mirror the Material 3 Expressive AndroidX scrollbar defaults:
/// * Non-interactive: **4dp** thick, **0dp** cross-axis inset.
/// * Interactive: **8dp** thick, **2dp** cross-axis inset.
/// * Both: **24dp** minimum thumb, **0.9** maximum thumb fraction, **2dp**
///   main-axis inset, **250ms** fade over a **400ms** delay.
/// * Thumb: `outline` at **70%** idle, **80%** hovered, **95%** pressed or
///   dragged. The track is transparent.
@immutable
class M3EScrollbarTheme extends M3EThemeExtension<M3EScrollbarTheme> {
  /// Creates scrollbar theme values.
  const M3EScrollbarTheme({
    this.thumbMinLength = 24,
    this.thumbMaxLengthFraction = 0.9,
    this.mainAxisTrackInset = 2,
    this.nonInteractiveThickness = 4,
    this.interactiveThickness = 8,
    this.nonInteractiveCrossAxisTrackInset = 0,
    this.interactiveCrossAxisTrackInset = 2,
    this.thumbOpacity = 0.7,
    this.hoveredThumbOpacity = 0.8,
    this.pressedThumbOpacity = 0.95,
    this.draggedThumbOpacity = 0.95,
    this.fadeDuration = const Duration(milliseconds: 250),
    this.fadeDelay = const Duration(milliseconds: 400),
    this.thumbColor,
    this.trackColor,
  }) : assert(
         thumbMaxLengthFraction >= 0 && thumbMaxLengthFraction <= 1,
         'thumbMaxLengthFraction must be between 0 and 1',
       ),
       assert(thumbMinLength >= 0, 'thumbMinLength must not be negative'),
       assert(
         mainAxisTrackInset >= 0,
         'mainAxisTrackInset must not be negative',
       ),
       assert(
         nonInteractiveThickness >= 0,
         'nonInteractiveThickness must not be negative',
       ),
       assert(
         interactiveThickness >= 0,
         'interactiveThickness must not be negative',
       ),
       assert(
         nonInteractiveCrossAxisTrackInset >= 0,
         'nonInteractiveCrossAxisTrackInset must not be negative',
       ),
       assert(
         interactiveCrossAxisTrackInset >= 0,
         'interactiveCrossAxisTrackInset must not be negative',
       ),
       assert(
         thumbOpacity >= 0 && thumbOpacity <= 1,
         'thumbOpacity must be between 0 and 1',
       ),
       assert(
         hoveredThumbOpacity >= 0 && hoveredThumbOpacity <= 1,
         'hoveredThumbOpacity must be between 0 and 1',
       ),
       assert(
         pressedThumbOpacity >= 0 && pressedThumbOpacity <= 1,
         'pressedThumbOpacity must be between 0 and 1',
       ),
       assert(
         draggedThumbOpacity >= 0 && draggedThumbOpacity <= 1,
         'draggedThumbOpacity must be between 0 and 1',
       );

  /// Spec defaults.
  static const M3EScrollbarTheme defaults = M3EScrollbarTheme();

  /// Minimum thumb length along the main axis. The scrollbar is hidden when
  /// the track is shorter than this.
  final double thumbMinLength;

  /// Maximum thumb length as a fraction of the track length, in `0..1`.
  final double thumbMaxLengthFraction;

  /// Inset applied to both ends of the track along the main axis.
  final double mainAxisTrackInset;

  /// Thickness used by `M3EScrollbar.nonInteractive`.
  final double nonInteractiveThickness;

  /// Thickness used by `M3EScrollbar.interactive`.
  final double interactiveThickness;

  /// Cross-axis inset from the trailing edge for
  /// `M3EScrollbar.nonInteractive`.
  final double nonInteractiveCrossAxisTrackInset;

  /// Cross-axis inset from the trailing edge for `M3EScrollbar.interactive`.
  final double interactiveCrossAxisTrackInset;

  /// Idle thumb opacity.
  final double thumbOpacity;

  /// Hovered thumb opacity.
  final double hoveredThumbOpacity;

  /// Pressed thumb opacity.
  final double pressedThumbOpacity;

  /// Dragged thumb opacity.
  final double draggedThumbOpacity;

  /// Duration of the fade-out animation.
  final Duration fadeDuration;

  /// Delay before the fade-out starts.
  final Duration fadeDelay;

  /// Base thumb color. When null, uses [M3EColorScheme.outline].
  final Color? thumbColor;

  /// Track color. When null, the track is transparent.
  final Color? trackColor;

  /// Idle thumb color.
  Color idleThumbColor(M3EColorScheme scheme) =>
      _withOpacity(thumbColor ?? scheme.outline, thumbOpacity);

  /// Hovered thumb color.
  Color hoveredThumbColor(M3EColorScheme scheme) =>
      _withOpacity(thumbColor ?? scheme.outline, hoveredThumbOpacity);

  /// Pressed thumb color.
  Color pressedThumbColor(M3EColorScheme scheme) =>
      _withOpacity(thumbColor ?? scheme.outline, pressedThumbOpacity);

  /// Dragged thumb color.
  Color draggedThumbColor(M3EColorScheme scheme) =>
      _withOpacity(thumbColor ?? scheme.outline, draggedThumbOpacity);

  /// Resolved track color.
  Color get resolvedTrackColor => trackColor ?? const Color(0x00000000);

  Color _withOpacity(Color color, double opacity) =>
      color.withValues(alpha: color.a * opacity);

  @override
  M3EScrollbarTheme copyWith({
    double? thumbMinLength,
    double? thumbMaxLengthFraction,
    double? mainAxisTrackInset,
    double? nonInteractiveThickness,
    double? interactiveThickness,
    double? nonInteractiveCrossAxisTrackInset,
    double? interactiveCrossAxisTrackInset,
    double? thumbOpacity,
    double? hoveredThumbOpacity,
    double? pressedThumbOpacity,
    double? draggedThumbOpacity,
    Duration? fadeDuration,
    Duration? fadeDelay,
    Color? thumbColor,
    Color? trackColor,
  }) {
    return M3EScrollbarTheme(
      thumbMinLength: thumbMinLength ?? this.thumbMinLength,
      thumbMaxLengthFraction:
          thumbMaxLengthFraction ?? this.thumbMaxLengthFraction,
      mainAxisTrackInset: mainAxisTrackInset ?? this.mainAxisTrackInset,
      nonInteractiveThickness:
          nonInteractiveThickness ?? this.nonInteractiveThickness,
      interactiveThickness: interactiveThickness ?? this.interactiveThickness,
      nonInteractiveCrossAxisTrackInset:
          nonInteractiveCrossAxisTrackInset ??
          this.nonInteractiveCrossAxisTrackInset,
      interactiveCrossAxisTrackInset:
          interactiveCrossAxisTrackInset ?? this.interactiveCrossAxisTrackInset,
      thumbOpacity: thumbOpacity ?? this.thumbOpacity,
      hoveredThumbOpacity: hoveredThumbOpacity ?? this.hoveredThumbOpacity,
      pressedThumbOpacity: pressedThumbOpacity ?? this.pressedThumbOpacity,
      draggedThumbOpacity: draggedThumbOpacity ?? this.draggedThumbOpacity,
      fadeDuration: fadeDuration ?? this.fadeDuration,
      fadeDelay: fadeDelay ?? this.fadeDelay,
      thumbColor: thumbColor ?? this.thumbColor,
      trackColor: trackColor ?? this.trackColor,
    );
  }

  @override
  M3EScrollbarTheme lerp(M3EScrollbarTheme? other, double t) {
    if (other is! M3EScrollbarTheme) {
      return this;
    }
    return M3EScrollbarTheme(
      thumbMinLength: _lerp(thumbMinLength, other.thumbMinLength, t),
      thumbMaxLengthFraction: _lerp(
        thumbMaxLengthFraction,
        other.thumbMaxLengthFraction,
        t,
      ),
      mainAxisTrackInset: _lerp(
        mainAxisTrackInset,
        other.mainAxisTrackInset,
        t,
      ),
      nonInteractiveThickness: _lerp(
        nonInteractiveThickness,
        other.nonInteractiveThickness,
        t,
      ),
      interactiveThickness: _lerp(
        interactiveThickness,
        other.interactiveThickness,
        t,
      ),
      nonInteractiveCrossAxisTrackInset: _lerp(
        nonInteractiveCrossAxisTrackInset,
        other.nonInteractiveCrossAxisTrackInset,
        t,
      ),
      interactiveCrossAxisTrackInset: _lerp(
        interactiveCrossAxisTrackInset,
        other.interactiveCrossAxisTrackInset,
        t,
      ),
      thumbOpacity: _lerp(thumbOpacity, other.thumbOpacity, t),
      hoveredThumbOpacity: _lerp(
        hoveredThumbOpacity,
        other.hoveredThumbOpacity,
        t,
      ),
      pressedThumbOpacity: _lerp(
        pressedThumbOpacity,
        other.pressedThumbOpacity,
        t,
      ),
      draggedThumbOpacity: _lerp(
        draggedThumbOpacity,
        other.draggedThumbOpacity,
        t,
      ),
      fadeDuration: t < 0.5 ? fadeDuration : other.fadeDuration,
      fadeDelay: t < 0.5 ? fadeDelay : other.fadeDelay,
      thumbColor: Color.lerp(thumbColor, other.thumbColor, t),
      trackColor: Color.lerp(trackColor, other.trackColor, t),
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}
