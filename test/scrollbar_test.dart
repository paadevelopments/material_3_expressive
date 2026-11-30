import 'package:flutter_test/flutter_test.dart';
import 'package:material_3_expressive/components/scrollbar/components/m3e_scrollbar_painter.dart';
import 'package:material_3_expressive/components/scrollbar/utils/m3e_scrollbar_geometry.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(
  Widget child, {
  TextDirection textDirection = TextDirection.ltr,
  Size size = const Size(300, 200),
}) {
  return MaterialApp(
    home: Directionality(
      textDirection: textDirection,
      child: M3ETheme(
        data: M3EThemeData.light(),
        child: Scaffold(
          body: Center(
            child: SizedBox.fromSize(size: size, child: child),
          ),
        ),
      ),
    ),
  );
}

Widget _scrollable(
  ScrollController controller, {
  Axis axis = Axis.vertical,
  double contentExtent = 1000,
}) {
  if (axis == Axis.horizontal) {
    return SingleChildScrollView(
      controller: controller,
      scrollDirection: Axis.horizontal,
      child: SizedBox(width: contentExtent, child: const SizedBox(height: 40)),
    );
  }
  return SingleChildScrollView(
    controller: controller,
    child: SizedBox(width: 100, height: contentExtent),
  );
}

M3EScrollbarPainter _scrollbarPainter(WidgetTester tester) {
  return tester
      .widgetList<CustomPaint>(
        find.descendant(
          of: find.byType(M3EScrollbar),
          matching: find.byType(CustomPaint),
        ),
      )
      .map((CustomPaint paint) => paint.painter)
      .whereType<M3EScrollbarPainter>()
      .single;
}

void main() {
  _registerThemeTests();
  _registerGeometryTests();
  _registerLayoutTests();
  _registerInteractionTests();
  _registerFadeTests();
  _registerDirectionalityTests();
  _registerColorTests();
}

void _registerThemeTests() {
  test('theme defaults match AndroidX values', _themeDefaultsMatchAndroidX);
  test('theme colors resolve to outline with state opacities', _themeColors);
  test('scrollbar theme integrates with M3EThemeData', _themeDataIntegration);
}

void _registerGeometryTests() {
  test('vertical geometry matches the scroll position', _verticalGeometry);
  test('horizontal geometry uses the bottom edge', _horizontalGeometry);
  test('thumb clamps to the minimum length', _thumbMinLength);
  test('thumb clamps to the maximum fraction', _thumbMaxLength);
  test('geometry hides when scrolling is not possible', _hiddenGeometry);
}

void _registerLayoutTests() {
  testWidgets('the overlay adds no gutter or layout shift', _noGutter);
  testWidgets('non-interactive scrollbars do not capture pointers', _noCapture);
}

void _registerInteractionTests() {
  testWidgets('interactive thumb drag reports a fraction', _dragFraction);
  testWidgets('interactive track press reports a fraction', _trackFraction);
  testWidgets(
    'press outside the track does not trigger callbacks',
    _pressOutsideTrack,
  );
  testWidgets(
    'hidden interactive scrollbar does not intercept a child tap',
    _hiddenInteractivePassesThrough,
  );
}

void _registerFadeTests() {
  testWidgets('fade shows on scroll and hides after the delay', _fadeBehavior);
  testWidgets('disabling fade keeps the bar visible', _fadeDisabled);
}

void _registerDirectionalityTests() {
  testWidgets('vertical RTL puts the bar on the left edge', _rtlVertical);
  testWidgets(
    'horizontal RTL places the thumb and drags in the scroll direction',
    _horizontalRtlDrag,
  );
}

void _registerColorTests() {
  testWidgets(
    'non-interactive instance colors win over theme',
    _nonInteractiveColors,
  );
  testWidgets('interactive instance colors win over theme', _interactiveColors);
}

void _themeDefaultsMatchAndroidX() {
  const M3EScrollbarTheme theme = M3EScrollbarTheme.defaults;
  expect(theme.nonInteractiveThickness, 4);
  expect(theme.interactiveThickness, 8);
  expect(theme.thumbMinLength, 24);
  expect(theme.thumbMaxLengthFraction, 0.9);
  expect(theme.mainAxisTrackInset, 2);
  expect(theme.nonInteractiveCrossAxisTrackInset, 0);
  expect(theme.interactiveCrossAxisTrackInset, 2);
  expect(theme.thumbOpacity, 0.7);
  expect(theme.hoveredThumbOpacity, 0.8);
  expect(theme.pressedThumbOpacity, 0.95);
  expect(theme.draggedThumbOpacity, 0.95);
  expect(theme.fadeDuration, const Duration(milliseconds: 250));
  expect(theme.fadeDelay, const Duration(milliseconds: 400));
  expect(theme.resolvedTrackColor.a, 0);
}

void _themeColors() {
  const M3EScrollbarTheme theme = M3EScrollbarTheme.defaults;
  final M3EColorScheme scheme = M3EThemeData.light().colorScheme;
  expect(theme.idleThumbColor(scheme), scheme.outline.withValues(alpha: 0.7));
  expect(
    theme.hoveredThumbColor(scheme),
    scheme.outline.withValues(alpha: 0.8),
  );
  expect(
    theme.pressedThumbColor(scheme),
    scheme.outline.withValues(alpha: 0.95),
  );
  expect(
    theme.draggedThumbColor(scheme),
    scheme.outline.withValues(alpha: 0.95),
  );
}

void _themeDataIntegration() {
  final data = M3EThemeData();
  expect(data.scrollbarTheme.nonInteractiveThickness, 4);
  final M3EThemeData custom = data.copyWith(
    scrollbarTheme: data.scrollbarTheme.copyWith(nonInteractiveThickness: 6),
  );
  expect(custom.scrollbarTheme.nonInteractiveThickness, 6);
  expect(data.copyWith().scrollbarTheme.interactiveThickness, 8);
}

void _verticalGeometry() {
  const geometry = M3EScrollbarGeometry(
    axis: Axis.vertical,
    viewportExtent: 200,
    contentExtent: 1000,
    scrollOffset: 0,
    maxScrollOffset: 800,
    thickness: 4,
    thumbMinLength: 24,
    thumbMaxLengthFraction: 0.9,
    mainAxisTrackInset: 2,
    crossAxisTrackInset: 0,
    textDirection: TextDirection.ltr,
  );
  expect(geometry.isVisible, isTrue);
  expect(geometry.trackExtent, 196);
  expect(geometry.thumbExtent, closeTo(39.2, 0.001));
  expect(geometry.thumbOffset, 2);
  expect(
    geometry.trackRect(const Size(300, 200)),
    const Rect.fromLTWH(296, 2, 4, 196),
  );
  expect(geometry.thumbRect(const Size(300, 200)).left, closeTo(296, 0.001));
  expect(geometry.thumbRect(const Size(300, 200)).width, 4);
  expect(geometry.thumbRect(const Size(300, 200)).height, closeTo(39.2, 0.001));

  const scrolled = M3EScrollbarGeometry(
    axis: Axis.vertical,
    viewportExtent: 200,
    contentExtent: 1000,
    scrollOffset: 800,
    maxScrollOffset: 800,
    thickness: 4,
    thumbMinLength: 24,
    thumbMaxLengthFraction: 0.9,
    mainAxisTrackInset: 2,
    crossAxisTrackInset: 0,
    textDirection: TextDirection.ltr,
  );
  expect(scrolled.thumbOffset, closeTo(158.8, 0.001));
}

void _horizontalGeometry() {
  const geometry = M3EScrollbarGeometry(
    axis: Axis.horizontal,
    viewportExtent: 200,
    contentExtent: 1000,
    scrollOffset: 0,
    maxScrollOffset: 800,
    thickness: 8,
    thumbMinLength: 24,
    thumbMaxLengthFraction: 0.9,
    mainAxisTrackInset: 2,
    crossAxisTrackInset: 2,
    textDirection: TextDirection.ltr,
  );
  expect(
    geometry.trackRect(const Size(300, 200)),
    const Rect.fromLTWH(2, 190, 196, 8),
  );
  final Rect thumb = geometry.thumbRect(const Size(300, 200));
  expect(thumb.left, 2);
  expect(thumb.top, 190);
  expect(thumb.width, closeTo(39.2, 0.001));
  expect(thumb.height, 8);
}

void _thumbMinLength() {
  const geometry = M3EScrollbarGeometry(
    axis: Axis.vertical,
    viewportExtent: 100,
    contentExtent: 1000,
    scrollOffset: 0,
    maxScrollOffset: 900,
    thickness: 4,
    thumbMinLength: 24,
    thumbMaxLengthFraction: 0.9,
    mainAxisTrackInset: 2,
    crossAxisTrackInset: 0,
    textDirection: TextDirection.ltr,
  );
  expect(geometry.thumbExtent, 24);
}

void _thumbMaxLength() {
  const geometry = M3EScrollbarGeometry(
    axis: Axis.vertical,
    viewportExtent: 950,
    contentExtent: 1000,
    scrollOffset: 0,
    maxScrollOffset: 50,
    thickness: 4,
    thumbMinLength: 24,
    thumbMaxLengthFraction: 0.9,
    mainAxisTrackInset: 2,
    crossAxisTrackInset: 0,
    textDirection: TextDirection.ltr,
  );
  expect(geometry.maxThumbExtent, closeTo(851.4, 0.001));
  expect(geometry.thumbExtent, closeTo(851.4, 0.001));
}

void _hiddenGeometry() {
  const noOverflow = M3EScrollbarGeometry(
    axis: Axis.vertical,
    viewportExtent: 200,
    contentExtent: 200,
    scrollOffset: 0,
    maxScrollOffset: 0,
    thickness: 4,
    thumbMinLength: 24,
    thumbMaxLengthFraction: 0.9,
    mainAxisTrackInset: 2,
    crossAxisTrackInset: 0,
    textDirection: TextDirection.ltr,
  );
  expect(noOverflow.isVisible, isFalse);

  const unbounded = M3EScrollbarGeometry(
    axis: Axis.vertical,
    viewportExtent: 200,
    contentExtent: double.infinity,
    scrollOffset: 0,
    maxScrollOffset: double.infinity,
    thickness: 4,
    thumbMinLength: 24,
    thumbMaxLengthFraction: 0.9,
    mainAxisTrackInset: 2,
    crossAxisTrackInset: 0,
    textDirection: TextDirection.ltr,
  );
  expect(unbounded.isVisible, isFalse);

  const shortTrack = M3EScrollbarGeometry(
    axis: Axis.vertical,
    viewportExtent: 20,
    contentExtent: 100,
    scrollOffset: 0,
    maxScrollOffset: 80,
    thickness: 4,
    thumbMinLength: 24,
    thumbMaxLengthFraction: 0.9,
    mainAxisTrackInset: 2,
    crossAxisTrackInset: 0,
    textDirection: TextDirection.ltr,
  );
  expect(shortTrack.isVisible, isFalse);
}

Future<void> _noGutter(WidgetTester tester) async {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    _host(
      M3EScrollbar.nonInteractive(
        controller: controller,
        isFadeEnabled: false,
        child: _scrollable(controller),
      ),
    ),
  );
  await tester.pump();

  final Rect scrollbar = tester.getRect(find.byType(M3EScrollbar));
  final Rect scrollable = tester.getRect(find.byType(SingleChildScrollView));
  expect(scrollbar, scrollable);
  expect(tester.getSize(find.byType(M3EScrollbar)), const Size(300, 200));
  expect(scrollbar.width, 300);
  expect(scrollbar.height, 200);
}

Future<void> _noCapture(WidgetTester tester) async {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  var taps = 0;
  await tester.pumpWidget(
    _host(
      M3EScrollbar.nonInteractive(
        controller: controller,
        isFadeEnabled: false,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => taps++,
          child: const SizedBox.expand(),
        ),
      ),
    ),
  );
  await tester.pump();

  final Rect host = tester.getRect(find.byType(M3EScrollbar));
  await tester.tapAt(Offset(host.right - 4, host.top + 4));
  await tester.pump();
  expect(taps, 1);
}

Future<void> _dragFraction(WidgetTester tester) async {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  double? dragged;
  await tester.pumpWidget(
    _host(
      M3EScrollbar.interactive(
        controller: controller,
        isFadeEnabled: false,
        onThumbDrag: (double fraction) => dragged = fraction,
        onTrackPress: (double fraction) {},
        child: _scrollable(controller),
      ),
    ),
  );
  await tester.pump();

  final M3EScrollbarPainter painter = _scrollbarPainter(tester);
  final Rect host = tester.getRect(find.byType(M3EScrollbar));
  final double thumbCenterY =
      host.top +
      painter.geometry.thumbOffset +
      painter.geometry.thumbExtent / 2;

  final TestGesture gesture = await tester.startGesture(
    Offset(host.right - 6, thumbCenterY),
  );
  await tester.pump();
  await gesture.moveBy(const Offset(0, 78.4));
  await tester.pump();
  await gesture.up();
  await tester.pump();

  expect(dragged, isNotNull);
  expect(dragged, closeTo(0.5, 0.01));
}

Future<void> _trackFraction(WidgetTester tester) async {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  double? pressed;
  await tester.pumpWidget(
    _host(
      M3EScrollbar.interactive(
        controller: controller,
        isFadeEnabled: false,
        onThumbDrag: (double fraction) {},
        onTrackPress: (double fraction) => pressed = fraction,
        child: _scrollable(controller),
      ),
    ),
  );
  await tester.pump();

  final Rect host = tester.getRect(find.byType(M3EScrollbar));
  final double trackTop = host.top + 2;
  await tester.tapAt(Offset(host.right - 6, trackTop + 196 * 0.75));
  await tester.pump();

  expect(pressed, isNotNull);
  expect(pressed, closeTo(0.8125, 0.01));
}

Future<void> _pressOutsideTrack(WidgetTester tester) async {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  double? dragged;
  double? pressed;
  await tester.pumpWidget(
    _host(
      M3EScrollbar.interactive(
        controller: controller,
        isFadeEnabled: false,
        onThumbDrag: (double fraction) => dragged = fraction,
        onTrackPress: (double fraction) => pressed = fraction,
        child: _scrollable(controller),
      ),
    ),
  );
  await tester.pump();

  final Rect host = tester.getRect(find.byType(M3EScrollbar));
  await tester.tapAt(Offset(host.right - 30, host.top + 100));
  await tester.pump();

  expect(pressed, isNull);
  expect(dragged, isNull);
}

Future<void> _hiddenInteractivePassesThrough(WidgetTester tester) async {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  var taps = 0;
  await tester.pumpWidget(
    _host(
      M3EScrollbar.interactive(
        controller: controller,
        onThumbDrag: (double fraction) {},
        onTrackPress: (double fraction) {},
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => taps++,
          child: _scrollable(controller),
        ),
      ),
    ),
  );
  await tester.pump();

  expect(_scrollbarPainter(tester).opacity, 0);
  final Rect host = tester.getRect(find.byType(M3EScrollbar));
  await tester.tapAt(Offset(host.right - 6, host.top + 100));
  await tester.pump();

  expect(taps, 1);
}

Future<void> _fadeBehavior(WidgetTester tester) async {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    _host(
      M3EScrollbar.nonInteractive(
        controller: controller,
        child: _scrollable(controller),
      ),
    ),
  );
  await tester.pump();

  expect(_scrollbarPainter(tester).opacity, 0);

  controller.jumpTo(100);
  await tester.pump();
  expect(_scrollbarPainter(tester).opacity, 1);

  await tester.pump(const Duration(milliseconds: 399));
  expect(_scrollbarPainter(tester).opacity, 1);

  await tester.pump(const Duration(milliseconds: 1));
  await tester.pumpAndSettle();
  expect(_scrollbarPainter(tester).opacity, 0);
}

Future<void> _fadeDisabled(WidgetTester tester) async {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    _host(
      M3EScrollbar.nonInteractive(
        controller: controller,
        isFadeEnabled: false,
        child: _scrollable(controller),
      ),
    ),
  );
  await tester.pump();
  expect(_scrollbarPainter(tester).opacity, 1);
}

Future<void> _rtlVertical(WidgetTester tester) async {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    _host(
      M3EScrollbar.interactive(
        controller: controller,
        isFadeEnabled: false,
        onThumbDrag: (double fraction) {},
        onTrackPress: (double fraction) {},
        child: _scrollable(controller),
      ),
      textDirection: TextDirection.rtl,
    ),
  );
  await tester.pump();

  final Rect track = _scrollbarPainter(tester).geometry
      .trackRect(const Size(300, 200));
  expect(track.left, 2);
  expect(track.right, 10);
}

Future<void> _horizontalRtlDrag(WidgetTester tester) async {
  final controller = ScrollController();
  addTearDown(controller.dispose);
  double? dragged;
  await tester.pumpWidget(
    _host(
      M3EScrollbar.interactive(
        controller: controller,
        axis: Axis.horizontal,
        isFadeEnabled: false,
        onThumbDrag: (double fraction) => dragged = fraction,
        onTrackPress: (double fraction) {},
        child: _scrollable(controller, axis: Axis.horizontal),
      ),
      textDirection: TextDirection.rtl,
    ),
  );
  await tester.pump();

  final painter = _scrollbarPainter(tester);
  final thumb = painter.geometry.thumbRect(const Size(300, 200));
  expect(thumb.left, closeTo(209.2, 0.01));
  expect(thumb.right, closeTo(298, 0.01));

  final host = tester.getRect(find.byType(M3EScrollbar));
  final gesture = await tester.startGesture(
    Offset(host.left + 253.6, host.bottom - 5),
  );
  await tester.pump();
  await gesture.moveBy(const Offset(-74, 0));
  await tester.pump();
  await gesture.up();
  await tester.pump();

  expect(dragged, isNotNull);
  expect(dragged, closeTo(74 / 207.2, 0.01));
}

Future<void> _nonInteractiveColors(WidgetTester tester) async {
  const thumb = Color(0xFF112233);
  const track = Color(0xFF445566);
  final controller = ScrollController();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    _host(
      M3EScrollbar.nonInteractive(
        controller: controller,
        isFadeEnabled: false,
        thumbColor: thumb,
        trackColor: track,
        child: _scrollable(controller),
      ),
    ),
  );
  await tester.pump();

  final painter = _scrollbarPainter(tester);
  expect(painter.thumbColor, thumb);
  expect(painter.trackColor, track);
}

Future<void> _interactiveColors(WidgetTester tester) async {
  const idle = Color(0xFF112233);
  const hovered = Color(0xFF223344);
  const pressed = Color(0xFF334455);
  const dragged = Color(0xFF445566);
  const track = Color(0xFF556677);
  final controller = ScrollController();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    _host(
      M3EScrollbar.interactive(
        controller: controller,
        isFadeEnabled: false,
        colors: const M3EScrollbarColors(
          thumbColor: idle,
          hoveredThumbColor: hovered,
          pressedThumbColor: pressed,
          draggedThumbColor: dragged,
          trackColor: track,
        ),
        onThumbDrag: (double fraction) {},
        onTrackPress: (double fraction) {},
        child: _scrollable(controller),
      ),
    ),
  );
  await tester.pump();

  final painter = _scrollbarPainter(tester);
  expect(painter.thumbColor, idle);
  expect(painter.trackColor, track);
}
