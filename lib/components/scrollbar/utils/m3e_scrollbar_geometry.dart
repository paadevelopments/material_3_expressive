import 'package:flutter/widgets.dart';

/// Resolved geometry for one frame of scrollbar painting.
///
/// Main-axis values are measured from the start edge of the track. For a
/// vertical scrollbar that is the top; for a horizontal LTR scrollbar it is
/// the left; for a horizontal RTL scrollbar it is the right.
@immutable
class M3EScrollbarGeometry {
  /// Creates scrollbar geometry from scroll metrics.
  const M3EScrollbarGeometry({
    required this.axis,
    required this.viewportExtent,
    required this.contentExtent,
    required this.scrollOffset,
    required this.maxScrollOffset,
    required this.thickness,
    required this.thumbMinLength,
    required this.thumbMaxLengthFraction,
    required this.mainAxisTrackInset,
    required this.crossAxisTrackInset,
    required this.textDirection,
  });

  /// Resolves geometry from a live [ScrollPosition].
  factory M3EScrollbarGeometry.fromPosition(
    ScrollPosition position, {
    required Axis axis,
    required double thickness,
    required double thumbMinLength,
    required double thumbMaxLengthFraction,
    required double mainAxisTrackInset,
    required double crossAxisTrackInset,
    required TextDirection textDirection,
  }) {
    final double minScrollExtent = position.minScrollExtent;
    final double maxScrollExtent = position.maxScrollExtent;
    final double viewportExtent = position.viewportDimension;
    final double maxScrollOffset = maxScrollExtent - minScrollExtent;
    return M3EScrollbarGeometry(
      axis: axis,
      viewportExtent: viewportExtent,
      contentExtent: maxScrollOffset + viewportExtent,
      scrollOffset: position.pixels - minScrollExtent,
      maxScrollOffset: maxScrollOffset,
      thickness: thickness,
      thumbMinLength: thumbMinLength,
      thumbMaxLengthFraction: thumbMaxLengthFraction,
      mainAxisTrackInset: mainAxisTrackInset,
      crossAxisTrackInset: crossAxisTrackInset,
      textDirection: textDirection,
    );
  }

  /// Scroll axis.
  final Axis axis;

  /// Viewport size along [axis].
  final double viewportExtent;

  /// Scrollable content size along [axis].
  final double contentExtent;

  /// Current scroll offset from the minimum scroll extent.
  final double scrollOffset;

  /// Maximum scroll offset (`maxScrollExtent - minScrollExtent`).
  final double maxScrollOffset;

  /// Scrollbar thickness across the main axis.
  final double thickness;

  /// Minimum thumb length.
  final double thumbMinLength;

  /// Maximum thumb length as a fraction of the track length.
  final double thumbMaxLengthFraction;

  /// Track inset at both ends of the main axis.
  final double mainAxisTrackInset;

  /// Track inset from the trailing cross-axis edge.
  final double crossAxisTrackInset;

  /// Direction used to place vertical bars and reverse horizontal ones.
  final TextDirection textDirection;

  /// Whether the scrollbar has enough content and track length to be drawn.
  bool get isVisible {
    if (!viewportExtent.isFinite || viewportExtent <= 0) {
      return false;
    }
    if (!contentExtent.isFinite || contentExtent <= viewportExtent) {
      return false;
    }
    if (!maxScrollOffset.isFinite || maxScrollOffset <= 0) {
      return false;
    }
    final double track = trackExtent;
    return track > 0 && track >= thumbMinLength;
  }

  /// Track length along the main axis after applying both insets.
  double get trackExtent {
    if (!viewportExtent.isFinite) {
      return 0;
    }
    return viewportExtent - mainAxisTrackInset * 2;
  }

  /// Largest thumb length allowed by the maximum fraction.
  double get maxThumbExtent {
    final double fractionLength = trackExtent * thumbMaxLengthFraction;
    return fractionLength < thumbMinLength ? thumbMinLength : fractionLength;
  }

  /// Resolved thumb length along the main axis.
  double get thumbExtent {
    if (trackExtent <= 0 || !contentExtent.isFinite || contentExtent <= 0) {
      return 0;
    }
    final double proportional = trackExtent * viewportExtent / contentExtent;
    return proportional.clamp(thumbMinLength, maxThumbExtent);
  }

  /// Thumb start measured from the viewport start edge, including the inset.
  double get thumbOffset {
    final double travel = trackExtent - thumbExtent;
    if (travel <= 0 || maxScrollOffset <= 0) {
      return mainAxisTrackInset;
    }
    final double fraction = (scrollOffset / maxScrollOffset).clamp(0.0, 1.0);
    return mainAxisTrackInset + fraction * travel;
  }

  /// Thumb start measured from the track start, without the inset.
  double get thumbStartOnTrack => thumbOffset - mainAxisTrackInset;

  /// Available thumb travel along the main axis.
  double get maxThumbOffset {
    final double travel = trackExtent - thumbExtent;
    return travel < 0 ? 0 : travel;
  }

  /// Track rectangle inside [size].
  Rect trackRect(Size size) {
    if (axis == Axis.vertical) {
      final double x = textDirection == TextDirection.ltr
          ? size.width - crossAxisTrackInset - thickness
          : crossAxisTrackInset;
      return Rect.fromLTWH(x, mainAxisTrackInset, thickness, trackExtent);
    }
    final double y = size.height - crossAxisTrackInset - thickness;
    return Rect.fromLTWH(mainAxisTrackInset, y, trackExtent, thickness);
  }

  /// Thumb rectangle inside [size].
  Rect thumbRect(Size size) {
    if (axis == Axis.vertical) {
      final double x = textDirection == TextDirection.ltr
          ? size.width - crossAxisTrackInset - thickness
          : crossAxisTrackInset;
      return Rect.fromLTWH(x, thumbOffset, thickness, thumbExtent);
    }
    final double y = size.height - crossAxisTrackInset - thickness;
    final double x = textDirection == TextDirection.ltr
        ? thumbOffset
        : size.width - thumbOffset - thumbExtent;
    return Rect.fromLTWH(x, y, thumbExtent, thickness);
  }
}
