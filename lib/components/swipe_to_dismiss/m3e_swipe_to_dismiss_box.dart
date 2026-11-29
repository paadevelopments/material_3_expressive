import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:motor/motor.dart';

import 'enums/m3e_swipe_to_dismiss_box_value.dart';
import 'styles/m3e_swipe_to_dismiss_box_defaults.dart';

export 'enums/m3e_swipe_to_dismiss_box_value.dart';
export 'styles/m3e_swipe_to_dismiss_box_defaults.dart';

part 'controllers/m3e_swipe_to_dismiss_box_state.dart';

/// A container whose content can be swiped away to reveal a background.
///
/// The box matches the official Material 3 Expressive `SwipeToDismissBox`
/// semantics. The content slides horizontally over [backgroundContent] and
/// settles at [M3ESwipeToDismissBoxValue.startToEnd],
/// [M3ESwipeToDismissBoxValue.endToStart] or back at
/// [M3ESwipeToDismissBoxValue.settled].
///
/// Start and end are logical reading directions, so a start-to-end swipe moves
/// right in LTR and left in RTL. The background is sized to the content and
/// does not affect layout. The box snaps back when the drag does not cross the
/// state's positional threshold.
class M3ESwipeToDismissBox extends StatefulWidget {
  /// Creates a swipe-to-dismiss box.
  const M3ESwipeToDismissBox({
    required this.state,
    required this.backgroundContent,
    required this.content,
    this.enableDismissFromStartToEnd = true,
    this.enableDismissFromEndToStart = true,
    this.gesturesEnabled = true,
    this.onDismiss,
    super.key,
  });

  /// State that drives the offset, values and programmatic dismiss and reset.
  final M3ESwipeToDismissBoxState state;

  /// Content revealed behind [content] while it is swiped away.
  ///
  /// Use [M3ESwipeToDismissBoxState.dismissDirection] to show a different
  /// background per side. Wrap it in a [ListenableBuilder] on the state to
  /// rebuild while the content moves.
  final Widget backgroundContent;

  /// Content that slides over [backgroundContent].
  final Widget content;

  /// Whether a start-to-end swipe can dismiss the content.
  final bool enableDismissFromStartToEnd;

  /// Whether an end-to-start swipe can dismiss the content.
  final bool enableDismissFromEndToStart;

  /// Whether pointer drags move the content.
  ///
  /// Programmatic [M3ESwipeToDismissBoxState.dismiss] and
  /// [M3ESwipeToDismissBoxState.reset] still work when false. As in the
  /// official component, gestures are ignored while the box is dismissed.
  final bool gesturesEnabled;

  /// Called once the box settles in a dismissed direction.
  final ValueChanged<M3ESwipeToDismissBoxValue>? onDismiss;

  @override
  State<M3ESwipeToDismissBox> createState() => _M3ESwipeToDismissBoxState();
}

class _M3ESwipeToDismissBoxState extends State<M3ESwipeToDismissBox>
    with TickerProviderStateMixin {
  final GlobalKey _stackKey = GlobalKey();
  M3ESwipeToDismissBoxValue _lastSettled = M3ESwipeToDismissBoxValue.settled;
  double _measuredWidth = 0;
  bool _measureScheduled = false;

  @override
  void initState() {
    super.initState();
    _lastSettled = widget.state.settledValue;
    widget.state
      .._attach(this)
      ..addListener(_onStateChanged);
    if (_lastSettled != M3ESwipeToDismissBoxValue.settled) {
      _scheduleInitialDismiss();
    }
  }

  @override
  void didUpdateWidget(M3ESwipeToDismissBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.state, oldWidget.state)) {
      oldWidget.state
        ..removeListener(_onStateChanged)
        .._detach(this);
      _lastSettled = widget.state.settledValue;
      widget.state
        .._attach(this)
        ..addListener(_onStateChanged);
      if (_lastSettled != M3ESwipeToDismissBoxValue.settled) {
        _scheduleInitialDismiss();
      }
    }
  }

  @override
  void dispose() {
    widget.state
      ..removeListener(_onStateChanged)
      .._detach(this);
    super.dispose();
  }

  void _scheduleInitialDismiss() {
    final M3ESwipeToDismissBoxValue value = _lastSettled;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.state.settledValue != value) {
        return;
      }
      widget.onDismiss?.call(value);
    });
  }

  void _onStateChanged() {
    final M3ESwipeToDismissBoxValue settled = widget.state.settledValue;
    if (settled != _lastSettled) {
      _lastSettled = settled;
      if (settled != M3ESwipeToDismissBoxValue.settled) {
        widget.onDismiss?.call(settled);
      }
    }
    if (mounted) {
      setState(() {});
    }
  }

  void _scheduleMeasure() {
    if (_measureScheduled) {
      return;
    }
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      if (!mounted) {
        return;
      }
      final box = _stackKey.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) {
        return;
      }
      final double width = box.size.width;
      if (width != _measuredWidth) {
        setState(() => _measuredWidth = width);
      }
    });
  }

  void _handleDragStart(DragStartDetails details) {
    widget.state._handleDragStart();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    widget.state._handleDragUpdate(details.delta.dx * _directionSign);
  }

  void _handleDragEnd(DragEndDetails details) {
    final double velocity = (details.primaryVelocity ?? 0) * _directionSign;
    widget.state._handleDragEnd(velocity);
  }

  void _handleDragCancel() {
    widget.state._handleDragCancel();
  }

  double get _directionSign =>
      Directionality.of(context) == TextDirection.rtl ? -1 : 1;

  @override
  Widget build(BuildContext context) {
    _scheduleMeasure();
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double extent = _measuredWidth > 0
            ? _measuredWidth
            : (constraints.maxWidth.isFinite ? constraints.maxWidth : 0);
        widget.state._updateConfiguration(
          extent: extent,
          enableStartToEnd: widget.enableDismissFromStartToEnd,
          enableEndToStart: widget.enableDismissFromEndToStart,
        );
        final bool gesturesActive =
            widget.gesturesEnabled &&
            widget.state.settledValue == M3ESwipeToDismissBoxValue.settled;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: gesturesActive ? _handleDragStart : null,
          onHorizontalDragUpdate: gesturesActive ? _handleDragUpdate : null,
          onHorizontalDragEnd: gesturesActive ? _handleDragEnd : null,
          onHorizontalDragCancel: gesturesActive ? _handleDragCancel : null,
          child: Stack(
            key: _stackKey,
            children: <Widget>[
              Positioned.fill(child: widget.backgroundContent),
              Transform.translate(
                offset: Offset(widget.state.offset * _directionSign, 0),
                child: widget.content,
              ),
            ],
          ),
        );
      },
    );
  }
}
