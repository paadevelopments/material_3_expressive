import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../../foundations/foundations.dart';
import 'components/m3e_scrollbar_painter.dart';
import 'styles/m3e_scrollbar_colors.dart';
import 'styles/m3e_scrollbar_theme.dart';
import 'utils/m3e_scrollbar_geometry.dart';

export 'styles/m3e_scrollbar_colors.dart';
export 'styles/m3e_scrollbar_theme.dart';

/// An expressive scrollbar overlaid on a scrollable child.
///
/// [M3EScrollbar.nonInteractive] is visual only. [M3EScrollbar.interactive]
/// also accepts thumb drags and track presses, reporting the thumb position as
/// a fraction in `0..1`.
///
/// The scrollbar is drawn over the child without adding a gutter. For a
/// vertical scrollbar it sits on the trailing edge (right in LTR, left in RTL);
/// for a horizontal scrollbar it sits on the bottom edge.
///
/// It is visible only when the content is larger than the viewport and the
/// track can fit the minimum thumb length. With fading enabled it appears on
/// scroll and fades out after the theme delay; otherwise it stays visible.
///
/// Geometry and colors come from [M3EScrollbarTheme]. Geometry and colors can
/// also be overridden per widget.
class M3EScrollbar extends StatefulWidget {
  /// Creates a visual-only scrollbar.
  ///
  /// [thumbColor] and [trackColor] override the theme colors.
  const M3EScrollbar.nonInteractive({
    required this.controller,
    required this.child,
    this.axis = Axis.vertical,
    this.isFadeEnabled = true,
    this.fadeDuration,
    this.fadeDelay,
    this.thickness,
    this.thumbMinLength,
    this.thumbMaxLengthFraction,
    this.mainAxisTrackInset,
    this.crossAxisTrackInset,
    this.thumbColor,
    this.trackColor,
    super.key,
  }) : onThumbDrag = null,
       onTrackPress = null,
       colors = null,
       assert(
         thumbMinLength == null || thumbMinLength >= 0,
         'thumbMinLength must not be negative',
       ),
       assert(
         thickness == null || thickness >= 0,
         'thickness must not be negative',
       ),
       assert(
         thumbMaxLengthFraction == null ||
             (thumbMaxLengthFraction >= 0 && thumbMaxLengthFraction <= 1),
         'thumbMaxLengthFraction must be between 0 and 1',
       ),
       assert(
         mainAxisTrackInset == null || mainAxisTrackInset >= 0,
         'mainAxisTrackInset must not be negative',
       ),
       assert(
         crossAxisTrackInset == null || crossAxisTrackInset >= 0,
         'crossAxisTrackInset must not be negative',
       );

  /// Creates an interactive scrollbar.
  ///
  /// [onThumbDrag] receives the thumb start position along the track as a
  /// fraction in `0..1` while the thumb is dragged. [onTrackPress] receives the
  /// thumb position that centers the thumb on the pressed track location.
  /// [colors] overrides the theme state colors.
  const M3EScrollbar.interactive({
    required this.controller,
    required this.child,
    required this.onThumbDrag,
    required this.onTrackPress,
    this.axis = Axis.vertical,
    this.isFadeEnabled = true,
    this.fadeDuration,
    this.fadeDelay,
    this.thickness,
    this.thumbMinLength,
    this.thumbMaxLengthFraction,
    this.mainAxisTrackInset,
    this.crossAxisTrackInset,
    this.colors,
    super.key,
  }) : thumbColor = null,
       trackColor = null,
       assert(
         thumbMinLength == null || thumbMinLength >= 0,
         'thumbMinLength must not be negative',
       ),
       assert(
         thickness == null || thickness >= 0,
         'thickness must not be negative',
       ),
       assert(
         thumbMaxLengthFraction == null ||
             (thumbMaxLengthFraction >= 0 && thumbMaxLengthFraction <= 1),
         'thumbMaxLengthFraction must be between 0 and 1',
       ),
       assert(
         mainAxisTrackInset == null || mainAxisTrackInset >= 0,
         'mainAxisTrackInset must not be negative',
       ),
       assert(
         crossAxisTrackInset == null || crossAxisTrackInset >= 0,
         'crossAxisTrackInset must not be negative',
       );

  /// Controller attached to the scrollable in [child].
  final ScrollController controller;

  /// Scrollable content to decorate.
  final Widget child;

  /// Scroll axis. Vertical bars use the trailing edge; horizontal bars use the
  /// bottom edge.
  final Axis axis;

  /// Whether the bar shows on scroll and fades out while idle.
  final bool isFadeEnabled;

  /// Fade-out duration. Null uses [M3EScrollbarTheme.fadeDuration].
  final Duration? fadeDuration;

  /// Idle delay before fading out. Null uses [M3EScrollbarTheme.fadeDelay].
  final Duration? fadeDelay;

  /// Bar thickness. Null uses the variant's theme thickness.
  final double? thickness;

  /// Minimum thumb length. Null uses [M3EScrollbarTheme.thumbMinLength].
  final double? thumbMinLength;

  /// Maximum thumb length fraction. Null uses
  /// [M3EScrollbarTheme.thumbMaxLengthFraction].
  final double? thumbMaxLengthFraction;

  /// Main-axis inset at both track ends. Null uses
  /// [M3EScrollbarTheme.mainAxisTrackInset].
  final double? mainAxisTrackInset;

  /// Cross-axis inset from the trailing edge. Null uses the variant's theme
  /// inset.
  final double? crossAxisTrackInset;

  /// Visual-only thumb color. Null uses [M3EScrollbarTheme.idleThumbColor].
  final Color? thumbColor;

  /// Visual-only track color. Null uses [M3EScrollbarTheme.resolvedTrackColor].
  final Color? trackColor;

  /// Interactive thumb and track colors. Null fields fall back to
  /// [M3EScrollbarTheme].
  final M3EScrollbarColors? colors;

  /// Invoked with the thumb position fraction while dragging. Null for the
  /// non-interactive variant.
  final ValueChanged<double>? onThumbDrag;

  /// Invoked with the target thumb position fraction on a track press. Null for
  /// the non-interactive variant.
  final ValueChanged<double>? onTrackPress;

  /// Whether this scrollbar accepts pointer input.
  bool get isInteractive => onThumbDrag != null;

  @override
  State<M3EScrollbar> createState() => _M3EScrollbarState();
}

class _M3EScrollbarState extends State<M3EScrollbar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade;
  Timer? _fadeTimer;
  _ResolvedScrollbarStyle? _style;
  TextDirection _textDirection = TextDirection.ltr;
  double? _lastPixels;
  ScrollMetrics? _lastMetrics;

  int? _pointer;
  bool _isHoveringTrack = false;
  bool _isHoveringThumb = false;
  bool _isPressed = false;
  bool _isDragged = false;
  double? _dragStartOffsetInThumb;
  double? _trackPressAxis;

  Duration _fadeDuration = M3EScrollbarTheme.defaults.fadeDuration;
  Duration _fadeDelay = M3EScrollbarTheme.defaults.fadeDelay;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(
      vsync: this,
      value: widget.isFadeEnabled ? 0 : 1,
    );
    widget.controller.addListener(_handleControllerChanged);
    _lastPixels = _currentPixels();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void didUpdateWidget(M3EScrollbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleControllerChanged);
      widget.controller.addListener(_handleControllerChanged);
      _lastPixels = _currentPixels();
    }
    if (!widget.isFadeEnabled && _fade.value != 1) {
      _fadeTimer?.cancel();
      _fadeTimer = null;
      _fade.value = 1;
    } else if (widget.isFadeEnabled && !oldWidget.isFadeEnabled) {
      _fadeTimer?.cancel();
      _fadeTimer = null;
      _fade.value = 0;
    }
    if (widget.onThumbDrag == null) {
      _pointer = null;
      _isHoveringTrack = false;
      _isHoveringThumb = false;
      _isPressed = false;
      _isDragged = false;
      _dragStartOffsetInThumb = null;
      _trackPressAxis = null;
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleControllerChanged);
    _fadeTimer?.cancel();
    _fade.dispose();
    super.dispose();
  }

  double? _currentPixels() {
    if (!widget.controller.hasClients) {
      return null;
    }
    return widget.controller.position.pixels;
  }

  void _handleControllerChanged() {
    if (!widget.isFadeEnabled) {
      return;
    }
    final double? pixels = _currentPixels();
    if (pixels == null) {
      return;
    }
    if (pixels != _lastPixels) {
      _lastPixels = pixels;
      _show();
    }
  }

  void _cancelFadeTimer() {
    _fadeTimer?.cancel();
    _fadeTimer = null;
  }

  void _keepVisible() {
    _cancelFadeTimer();
    if (widget.isFadeEnabled && _fade.value != 1) {
      _fade.value = 1;
    }
  }

  void _show() {
    if (!widget.isFadeEnabled) {
      return;
    }
    _keepVisible();
    if (_isHoveringTrack || _pointer != null) {
      return;
    }
    _scheduleFadeOut();
  }

  void _scheduleFadeOut() {
    if (!widget.isFadeEnabled) {
      return;
    }
    _cancelFadeTimer();
    if (_isHoveringTrack || _pointer != null) {
      return;
    }
    _fadeTimer = Timer(_fadeDelay, () {
      _fadeTimer = null;
      if (!mounted || _isHoveringTrack || _pointer != null) {
        return;
      }
      _fade.animateTo(0, duration: _fadeDuration, curve: Curves.fastOutSlowIn);
    });
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.depth == 0 &&
        (notification is ScrollStartNotification ||
            notification is ScrollUpdateNotification)) {
      _show();
    }
    return false;
  }

  bool _handleMetricsNotification(ScrollMetricsNotification notification) {
    if (notification.depth != 0 || !mounted) {
      return false;
    }
    final ScrollMetrics metrics = notification.metrics;
    final ScrollMetrics? previous = _lastMetrics;
    final bool changed =
        previous == null ||
        previous.axis != metrics.axis ||
        previous.minScrollExtent != metrics.minScrollExtent ||
        previous.maxScrollExtent != metrics.maxScrollExtent ||
        previous.pixels != metrics.pixels ||
        previous.viewportDimension != metrics.viewportDimension;
    if (!changed) {
      return false;
    }
    _lastMetrics = metrics;
    setState(() {});
    return false;
  }

  _ResolvedScrollbarStyle _resolveStyle(M3EScrollbarTheme theme) {
    final bool interactive = widget.isInteractive;
    return _ResolvedScrollbarStyle(
      thickness:
          widget.thickness ??
          (interactive
              ? theme.interactiveThickness
              : theme.nonInteractiveThickness),
      thumbMinLength: widget.thumbMinLength ?? theme.thumbMinLength,
      thumbMaxLengthFraction:
          widget.thumbMaxLengthFraction ?? theme.thumbMaxLengthFraction,
      mainAxisTrackInset: widget.mainAxisTrackInset ?? theme.mainAxisTrackInset,
      crossAxisTrackInset:
          widget.crossAxisTrackInset ??
          (interactive
              ? theme.interactiveCrossAxisTrackInset
              : theme.nonInteractiveCrossAxisTrackInset),
      fadeDuration: widget.fadeDuration ?? theme.fadeDuration,
      fadeDelay: widget.fadeDelay ?? theme.fadeDelay,
    );
  }

  M3EScrollbarGeometry? _currentGeometry() {
    final _ResolvedScrollbarStyle? style = _style;
    if (style == null || !widget.controller.hasClients) {
      return null;
    }
    final ScrollPosition position = widget.controller.position;
    if (!position.hasContentDimensions ||
        !position.hasViewportDimension ||
        !position.hasPixels) {
      return null;
    }
    return M3EScrollbarGeometry.fromPosition(
      position,
      axis: widget.axis,
      thickness: style.thickness,
      thumbMinLength: style.thumbMinLength,
      thumbMaxLengthFraction: style.thumbMaxLengthFraction,
      mainAxisTrackInset: style.mainAxisTrackInset,
      crossAxisTrackInset: style.crossAxisTrackInset,
      textDirection: _textDirection,
    );
  }

  double _axisPosition(Offset localPosition, M3EScrollbarGeometry geometry) {
    final vertical = widget.axis == Axis.vertical;
    double position = vertical ? localPosition.dy : localPosition.dx;
    if (!vertical && geometry.textDirection == TextDirection.rtl) {
      position = geometry.trackExtent - position;
    }
    return position.clamp(0.0, geometry.trackExtent);
  }

  bool _isPointInThumb(Offset localPosition, M3EScrollbarGeometry geometry) {
    final double position = _axisPosition(localPosition, geometry);
    final double start = geometry.thumbStartOnTrack;
    return position >= start && position <= start + geometry.thumbExtent;
  }

  double _fractionForThumbStart(
    double thumbStart,
    M3EScrollbarGeometry geometry,
  ) {
    final double travel = geometry.maxThumbOffset;
    if (travel <= 0) {
      return 0;
    }
    return (thumbStart.clamp(0.0, travel) / travel).clamp(0.0, 1.0);
  }

  void _handleHover(PointerHoverEvent event) => _updateHover(event);

  void _handleEnter(PointerEnterEvent event) => _updateHover(event);

  void _updateHover(PointerEvent event) {
    final M3EScrollbarGeometry? geometry = _currentGeometry();
    final bool inThumb =
        geometry != null &&
        geometry.isVisible &&
        _isPointInThumb(event.localPosition, geometry);
    _keepVisible();
    if (!_isHoveringTrack || _isHoveringThumb != inThumb) {
      setState(() {
        _isHoveringTrack = true;
        _isHoveringThumb = inThumb;
      });
    }
  }

  void _handleExit(PointerExitEvent event) {
    if (!_isHoveringTrack && !_isHoveringThumb) {
      return;
    }
    setState(() {
      _isHoveringTrack = false;
      _isHoveringThumb = false;
    });
    _scheduleFadeOut();
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (!widget.isInteractive || _pointer != null) {
      return;
    }
    final M3EScrollbarGeometry? geometry = _currentGeometry();
    if (geometry == null || !geometry.isVisible) {
      return;
    }
    _pointer = event.pointer;
    _keepVisible();
    final double axis = _axisPosition(event.localPosition, geometry);
    if (_isPointInThumb(event.localPosition, geometry)) {
      _dragStartOffsetInThumb = (axis - geometry.thumbStartOnTrack).clamp(
        0.0,
        geometry.thumbExtent,
      );
      _trackPressAxis = null;
      setState(() {
        _isPressed = true;
        _isDragged = false;
      });
      return;
    }

    _dragStartOffsetInThumb = null;
    _trackPressAxis = axis;
    setState(() {
      _isPressed = false;
      _isDragged = false;
    });
    final double targetStart = (axis - geometry.thumbExtent / 2).clamp(
      0.0,
      geometry.maxThumbOffset,
    );
    widget.onTrackPress!(_fractionForThumbStart(targetStart, geometry));
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (_pointer != event.pointer || !widget.isInteractive) {
      return;
    }
    final M3EScrollbarGeometry? geometry = _currentGeometry();
    if (geometry == null || !geometry.isVisible) {
      return;
    }
    _keepVisible();
    final double axis = _axisPosition(event.localPosition, geometry);

    final double? dragOffset = _resolveDragOffset(geometry);
    if (dragOffset == null) {
      return;
    }

    if (!_isDragged) {
      setState(() => _isDragged = true);
    }
    final double targetStart = (axis - dragOffset).clamp(
      0.0,
      geometry.maxThumbOffset,
    );
    widget.onThumbDrag!(_fractionForThumbStart(targetStart, geometry));
  }

  /// Grab offset inside the thumb for the current drag. After a track press,
  /// the drag starts once the thumb has moved under the press point.
  double? _resolveDragOffset(M3EScrollbarGeometry geometry) {
    final double? dragOffset = _dragStartOffsetInThumb;
    if (dragOffset != null) {
      return dragOffset;
    }
    final double? pressAxis = _trackPressAxis;
    if (pressAxis == null) {
      return null;
    }
    final double start = geometry.thumbStartOnTrack;
    if (pressAxis < start || pressAxis > start + geometry.thumbExtent) {
      return null;
    }
    final double offset = (pressAxis - start).clamp(0.0, geometry.thumbExtent);
    _dragStartOffsetInThumb = offset;
    _trackPressAxis = null;
    return offset;
  }

  void _handlePointerEnd(PointerEvent event) {
    if (_pointer != event.pointer) {
      return;
    }
    _pointer = null;
    _dragStartOffsetInThumb = null;
    _trackPressAxis = null;
    if (_isPressed || _isDragged) {
      setState(() {
        _isPressed = false;
        _isDragged = false;
      });
    }
    _scheduleFadeOut();
  }

  @override
  Widget build(BuildContext context) {
    return M3EComponentTheme(
      builder: (BuildContext context) {
        final M3EThemeData theme = M3ETheme.of(context);
        final M3EScrollbarTheme scrollbarTheme = theme.scrollbarTheme;
        final _ResolvedScrollbarStyle style = _resolveStyle(scrollbarTheme);
        _style = style;
        _fadeDuration = style.fadeDuration;
        _fadeDelay = style.fadeDelay;
        _textDirection = Directionality.of(context);

        final repaint = Listenable.merge(<Listenable>[
          widget.controller,
          _fade,
        ]);

        return Stack(
          fit: StackFit.passthrough,
          children: <Widget>[
            NotificationListener<ScrollMetricsNotification>(
              onNotification: _handleMetricsNotification,
              child: NotificationListener<ScrollNotification>(
                onNotification: _handleScrollNotification,
                child: widget.child,
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: AnimatedBuilder(
                    animation: repaint,
                    builder: (BuildContext context, Widget? child) {
                      return _buildPaint(theme);
                    },
                  ),
                ),
              ),
            ),
            if (widget.isInteractive) _buildInteractionLayer(repaint),
          ],
        );
      },
    );
  }

  Widget _buildPaint(M3EThemeData theme) {
    final M3EScrollbarGeometry? geometry = _currentGeometry();
    if (geometry == null || !geometry.isVisible) {
      return const SizedBox.shrink();
    }
    final M3EScrollbarTheme scrollbarTheme = theme.scrollbarTheme;
    final Color trackColor = widget.isInteractive
        ? widget.colors?.trackColor ?? scrollbarTheme.resolvedTrackColor
        : widget.trackColor ?? scrollbarTheme.resolvedTrackColor;

    return CustomPaint(
      size: Size.infinite,
      painter: M3EScrollbarPainter(
        geometry: geometry,
        thumbColor: _thumbColor(scrollbarTheme, theme.colorScheme),
        trackColor: trackColor,
        opacity: widget.isFadeEnabled ? _fade.value : 1,
      ),
    );
  }

  Color _thumbColor(M3EScrollbarTheme scrollbarTheme, M3EColorScheme scheme) {
    final M3EScrollbarColors? customColors = widget.colors;
    if (!widget.isInteractive) {
      return widget.thumbColor ?? scrollbarTheme.idleThumbColor(scheme);
    }
    if (_isDragged) {
      return customColors?.draggedThumbColor ??
          scrollbarTheme.draggedThumbColor(scheme);
    }
    if (_isPressed) {
      return customColors?.pressedThumbColor ??
          scrollbarTheme.pressedThumbColor(scheme);
    }
    if (_isHoveringThumb) {
      return customColors?.hoveredThumbColor ??
          scrollbarTheme.hoveredThumbColor(scheme);
    }
    return customColors?.thumbColor ?? scrollbarTheme.idleThumbColor(scheme);
  }

  Widget _buildInteractionLayer(Listenable repaint) {
    final _ResolvedScrollbarStyle style = _style!;
    final vertical = widget.axis == Axis.vertical;
    return PositionedDirectional(
      top: vertical ? style.mainAxisTrackInset : null,
      bottom: vertical ? style.mainAxisTrackInset : style.crossAxisTrackInset,
      start: vertical ? null : style.mainAxisTrackInset,
      end: vertical ? style.crossAxisTrackInset : style.mainAxisTrackInset,
      width: vertical ? style.thickness : null,
      height: vertical ? null : style.thickness,
      child: AnimatedBuilder(
        animation: repaint,
        builder: (BuildContext context, Widget? child) {
          final M3EScrollbarGeometry? geometry = _currentGeometry();
          if (geometry == null || !geometry.isVisible) {
            return const SizedBox.shrink();
          }
          final bool acceptsPointer =
              !widget.isFadeEnabled || _fade.value > 0 || _isHoveringTrack;
          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              IgnorePointer(
                ignoring: !acceptsPointer,
                child: Listener(
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: _handlePointerDown,
                  onPointerMove: _handlePointerMove,
                  onPointerUp: _handlePointerEnd,
                  onPointerCancel: _handlePointerEnd,
                  child: const SizedBox.expand(),
                ),
              ),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                opaque: false,
                hitTestBehavior: HitTestBehavior.translucent,
                onEnter: _handleEnter,
                onHover: _handleHover,
                onExit: _handleExit,
                child: const SizedBox.expand(),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ResolvedScrollbarStyle {
  const _ResolvedScrollbarStyle({
    required this.thickness,
    required this.thumbMinLength,
    required this.thumbMaxLengthFraction,
    required this.mainAxisTrackInset,
    required this.crossAxisTrackInset,
    required this.fadeDuration,
    required this.fadeDelay,
  });

  final double thickness;
  final double thumbMinLength;
  final double thumbMaxLengthFraction;
  final double mainAxisTrackInset;
  final double crossAxisTrackInset;
  final Duration fadeDuration;
  final Duration fadeDelay;
}
