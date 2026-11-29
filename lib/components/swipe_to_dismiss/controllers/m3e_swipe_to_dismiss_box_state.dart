part of '../m3e_swipe_to_dismiss_box.dart';

/// Fling speed, in logical pixels per second, that dismisses without crossing
/// the positional threshold. Matches the official **125dp** constant.
const double _velocityThreshold = 125;

/// Drives a swipe-to-dismiss box.
///
/// The state owns the logical horizontal offset of the content, the settled,
/// current and target values, and the programmatic dismiss and reset actions.
/// One state belongs to one box. Dispose it when the box is no longer used.
///
/// The offset is measured in logical pixels and is positive toward the reading
/// direction end (right in LTR, left in RTL). [dismissDirection] reports that
/// logical direction.
class M3ESwipeToDismissBoxState extends ChangeNotifier {
  /// Creates a swipe-to-dismiss box state.
  ///
  /// [positionalThreshold] receives the full travel distance and returns the
  /// distance, in logical pixels, required to settle at a dismissed value. It
  /// defaults to **56** logical pixels.
  M3ESwipeToDismissBoxState({
    this.initialValue = M3ESwipeToDismissBoxValue.settled,
    double Function(double totalDistance)? positionalThreshold,
  }) : _currentValue = initialValue,
       _targetValue = initialValue,
       _settledValue = initialValue,
       _positionalThreshold =
           positionalThreshold ??
           M3ESwipeToDismissBoxDefaults.positionalThreshold;

  /// Value at construction. Used until the box is first laid out.
  final M3ESwipeToDismissBoxValue initialValue;

  /// The anchor closest to the current offset.
  ///
  /// During a drag this is the nearest anchor (settled at the midpoint, then
  /// the start-to-end or end-to-start anchor). When idle it equals
  /// [settledValue].
  M3ESwipeToDismissBoxValue get currentValue => _currentValue;

  /// The threshold-resolved target value.
  ///
  /// During a drag this follows the positional threshold. While a dismissal or
  /// reset animates it is the animation target. When idle it equals
  /// [currentValue].
  M3ESwipeToDismissBoxValue get targetValue => _targetValue;

  /// The value the box last settled at.
  M3ESwipeToDismissBoxValue get settledValue => _settledValue;

  /// The side the content is currently displaced toward, if any.
  M3ESwipeToDismissBoxValue get dismissDirection {
    if (_offset > 0) {
      return M3ESwipeToDismissBoxValue.startToEnd;
    }
    if (_offset < 0) {
      return M3ESwipeToDismissBoxValue.endToStart;
    }
    return M3ESwipeToDismissBoxValue.settled;
  }

  /// Fraction of the box width the content is currently displaced, in `0..1`.
  double get progress {
    if (_extent <= 0) {
      return 0;
    }
    return (_offset.abs() / _extent).clamp(0.0, 1.0);
  }

  /// Logical horizontal offset in logical pixels.
  ///
  /// Positive values move toward the reading direction end.
  double get offset => _offset;

  /// Positional threshold callback supplied at construction.
  double Function(double totalDistance) get positionalThreshold =>
      _positionalThreshold;

  /// Distance, in logical pixels, required to settle at a dismissed value for
  /// the box's current width.
  ///
  /// The box width (zero before layout) is passed to the positional threshold
  /// callback. The official default is a constant **56** logical pixels, so
  /// this can exceed the travel distance of a very narrow box.
  double get dismissThreshold => _positionalThreshold(_extent);

  final double Function(double totalDistance) _positionalThreshold;

  M3ESwipeToDismissBoxValue _currentValue;
  M3ESwipeToDismissBoxValue _targetValue;
  M3ESwipeToDismissBoxValue _settledValue;

  double _offset = 0;
  double _extent = 0;
  bool _enableStartToEnd = true;
  bool _enableEndToStart = true;
  bool _dragging = false;
  bool _disposed = false;

  TickerProvider? _vsync;
  SingleMotionController? _controller;
  Completer<void>? _animationCompleter;
  int _animationId = 0;

  /// Anchors the state to the box that owns it.
  void _attach(TickerProvider vsync) {
    _vsync = vsync;
    _offset = _anchorFor(_settledValue);
  }

  /// Releases the box binding when [vsync] is still the active one.
  void _detach(TickerProvider vsync) {
    if (!identical(_vsync, vsync)) {
      return;
    }
    _cancelAnimation();
    _vsync = null;
  }

  /// Applies the box width and enabled directions during layout.
  void _updateConfiguration({
    required double extent,
    required bool enableStartToEnd,
    required bool enableEndToStart,
  }) {
    final bool extentChanged = extent > 0 && extent != _extent;
    if (extentChanged) {
      _extent = extent;
    }
    final bool directionsChanged =
        enableStartToEnd != _enableStartToEnd ||
        enableEndToStart != _enableEndToStart;
    _enableStartToEnd = enableStartToEnd;
    _enableEndToStart = enableEndToStart;

    if (_dragging || (_controller?.isAnimating ?? false)) {
      return;
    }
    if (directionsChanged &&
        ((_settledValue == M3ESwipeToDismissBoxValue.startToEnd &&
                !_enableStartToEnd) ||
            (_settledValue == M3ESwipeToDismissBoxValue.endToStart &&
                !_enableEndToStart))) {
      _settleSilently(M3ESwipeToDismissBoxValue.settled);
      return;
    }
    if (extentChanged && _offset != _anchorFor(_settledValue)) {
      _offset = _anchorFor(_settledValue);
    }
  }

  /// Sets the value without animation and notifies listeners.
  Future<void> snapTo(M3ESwipeToDismissBoxValue targetValue) async {
    if (!_isEnabled(targetValue)) {
      return;
    }
    _cancelAnimation();
    _dragging = false;
    _setSettled(targetValue);
    notifyListeners();
  }

  /// Returns the box to [M3ESwipeToDismissBoxValue.settled] with animation.
  Future<void> reset() {
    return _animateTo(M3ESwipeToDismissBoxValue.settled);
  }

  /// Dismisses the box toward [direction] with animation.
  ///
  /// Passing [M3ESwipeToDismissBoxValue.settled] is equivalent to [reset].
  Future<void> dismiss(M3ESwipeToDismissBoxValue direction) {
    if (direction == M3ESwipeToDismissBoxValue.settled) {
      return reset();
    }
    if (!_isEnabled(direction)) {
      return Future<void>.value();
    }
    return _animateTo(direction);
  }

  /// Begins a pointer drag.
  void _handleDragStart() {
    _cancelAnimation();
    _dragging = true;
    _currentValue = _settledValue;
    _targetValue = _settledValue;
    notifyListeners();
  }

  /// Moves the content by the logical [delta].
  void _handleDragUpdate(double delta) {
    if (!_dragging) {
      return;
    }
    final double min = _enableEndToStart ? -_extent : 0;
    final double max = _enableStartToEnd ? _extent : 0;
    final double next = (_offset + delta).clamp(min, max);
    if (next == _offset) {
      return;
    }
    _offset = next;
    _currentValue = _nearestValueForOffset(next);
    _targetValue = _valueForOffset(next);
    notifyListeners();
  }

  /// Settles after a drag, using [logicalVelocity] in logical pixels per
  /// second.
  void _handleDragEnd(double logicalVelocity) {
    if (!_dragging) {
      return;
    }
    _dragging = false;
    final M3ESwipeToDismissBoxValue target = _resolveTarget(logicalVelocity);
    _animateTo(
      target,
      velocity: target == M3ESwipeToDismissBoxValue.settled
          ? 0
          : logicalVelocity,
    );
  }

  /// Returns to the settled anchor after a cancelled drag.
  void _handleDragCancel() {
    if (!_dragging) {
      return;
    }
    _dragging = false;
    _animateTo(_settledValue);
  }

  M3ESwipeToDismissBoxValue _resolveTarget(double logicalVelocity) {
    if (logicalVelocity.abs() >= _velocityThreshold) {
      final M3ESwipeToDismissBoxValue flingTarget = logicalVelocity > 0
          ? M3ESwipeToDismissBoxValue.startToEnd
          : M3ESwipeToDismissBoxValue.endToStart;
      if (_isEnabled(flingTarget)) {
        return flingTarget;
      }
    }
    return _valueForOffset(_offset);
  }

  M3ESwipeToDismissBoxValue _valueForOffset(double offset) {
    if (_extent <= 0) {
      return M3ESwipeToDismissBoxValue.settled;
    }
    final double threshold = dismissThreshold;
    if (offset >= threshold && _enableStartToEnd) {
      return M3ESwipeToDismissBoxValue.startToEnd;
    }
    if (offset <= -threshold && _enableEndToStart) {
      return M3ESwipeToDismissBoxValue.endToStart;
    }
    return M3ESwipeToDismissBoxValue.settled;
  }

  M3ESwipeToDismissBoxValue _nearestValueForOffset(double offset) {
    if (_extent <= 0) {
      return M3ESwipeToDismissBoxValue.settled;
    }
    final double midpoint = _extent / 2;
    if (offset > midpoint && _enableStartToEnd) {
      return M3ESwipeToDismissBoxValue.startToEnd;
    }
    if (offset < -midpoint && _enableEndToStart) {
      return M3ESwipeToDismissBoxValue.endToStart;
    }
    return M3ESwipeToDismissBoxValue.settled;
  }

  bool _isEnabled(M3ESwipeToDismissBoxValue value) {
    return switch (value) {
      M3ESwipeToDismissBoxValue.startToEnd => _enableStartToEnd,
      M3ESwipeToDismissBoxValue.endToStart => _enableEndToStart,
      M3ESwipeToDismissBoxValue.settled => true,
    };
  }

  double _anchorFor(M3ESwipeToDismissBoxValue value) {
    return switch (value) {
      M3ESwipeToDismissBoxValue.startToEnd => _extent,
      M3ESwipeToDismissBoxValue.endToStart => -_extent,
      M3ESwipeToDismissBoxValue.settled => 0,
    };
  }

  Future<void> _animateTo(
    M3ESwipeToDismissBoxValue requestedTarget, {
    double velocity = 0,
  }) {
    var target = requestedTarget;
    if (!_isEnabled(target)) {
      target = M3ESwipeToDismissBoxValue.settled;
    }

    _cancelAnimation();
    _dragging = false;
    _currentValue = _nearestValueForOffset(_offset);
    _targetValue = target;
    final double targetOffset = _anchorFor(target);
    if (targetOffset == _offset) {
      _setSettled(target);
      notifyListeners();
      return Future<void>.value();
    }

    final TickerProvider? vsync = _vsync;
    if (vsync == null) {
      _offset = targetOffset;
      _setSettled(target);
      notifyListeners();
      return Future<void>.value();
    }

    notifyListeners();
    final completer = Completer<void>();
    _animationCompleter = completer;
    final int id = ++_animationId;
    late final SingleMotionController controller;
    controller = SingleMotionController(
      motion: const MaterialSpringMotion.expressiveSpatialDefault(
        snapToEnd: true,
      ),
      vsync: vsync,
      initialValue: _offset,
    );
    _controller = controller;
    controller
      ..addListener(() {
        if (id != _animationId || _disposed) {
          return;
        }
        _offset = controller.value;
        _currentValue = _nearestValueForOffset(_offset);
        notifyListeners();
      })
      ..addStatusListener((AnimationStatus status) {
        if (id != _animationId) {
          return;
        }
        if (status == AnimationStatus.completed ||
            status == AnimationStatus.dismissed) {
          _controller = null;
          controller.dispose();
          _offset = targetOffset;
          _setSettled(target);
          notifyListeners();
          _completeAnimation();
        }
      })
      ..animateTo(targetOffset, withVelocity: velocity);
    return completer.future;
  }

  void _setSettled(M3ESwipeToDismissBoxValue value) {
    _offset = _anchorFor(value);
    _currentValue = value;
    _targetValue = value;
    _settledValue = value;
  }

  void _settleSilently(M3ESwipeToDismissBoxValue value) {
    _setSettled(value);
  }

  void _cancelAnimation() {
    _animationId++;
    _controller?.dispose();
    _controller = null;
    _completeAnimation();
  }

  void _completeAnimation() {
    final Completer<void>? completer = _animationCompleter;
    _animationCompleter = null;
    if (completer != null && !completer.isCompleted) {
      completer.complete();
    }
  }

  @override
  void dispose() {
    if (_disposed) {
      return;
    }
    _disposed = true;
    _cancelAnimation();
    super.dispose();
  }
}
