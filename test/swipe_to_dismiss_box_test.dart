import 'package:flutter_test/flutter_test.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

const Key _contentKey = Key('swipe-content');
const Key _backgroundKey = Key('swipe-background');
const Color _seed = Color(0xFF6750A4);

Widget _host({
  required M3ESwipeToDismissBoxState state,
  double width = 400,
  bool enableStartToEnd = true,
  bool enableEndToStart = true,
  bool gesturesEnabled = true,
  TextDirection textDirection = TextDirection.ltr,
  ValueChanged<M3ESwipeToDismissBoxValue>? onDismiss,
}) {
  return M3EMaterialApp(
    data: M3EThemeData.light(seedColor: _seed),
    home: Scaffold(
      body: Center(
        child: Directionality(
          textDirection: textDirection,
          child: SizedBox(
            width: width,
            child: M3ESwipeToDismissBox(
              state: state,
              enableDismissFromStartToEnd: enableStartToEnd,
              enableDismissFromEndToStart: enableEndToStart,
              gesturesEnabled: gesturesEnabled,
              onDismiss: onDismiss,
              backgroundContent: const ColoredBox(
                key: _backgroundKey,
                color: Color(0xFF00FF00),
                child: Align(child: Text('Background')),
              ),
              content: const SizedBox(
                key: _contentKey,
                width: double.infinity,
                height: 56,
                child: ColoredBox(
                  color: Color(0xFFFFFFFF),
                  child: Center(child: Text('Content')),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<TestGesture> _startDrag(WidgetTester tester) {
  return tester.startGesture(
    tester.getCenter(find.byType(M3ESwipeToDismissBox)),
  );
}

Future<void> _moveBy(
  WidgetTester tester,
  TestGesture gesture,
  double dx, {
  int steps = 5,
}) async {
  for (var i = 0; i < steps; i++) {
    await gesture.moveBy(Offset(dx / steps, 0));
    await tester.pump();
  }
}

Future<void> _dragBy(WidgetTester tester, double dx) async {
  final TestGesture gesture = await _startDrag(tester);
  await _moveBy(tester, gesture, dx);
  await gesture.up();
  await tester.pumpAndSettle();
}

void main() {
  _registerLayoutTests();
  _registerDismissTests();
  _registerDirectionTests();
  _registerProgrammaticTests();
  _registerValueTests();
}

void _registerLayoutTests() {
  testWidgets('background fills the box and content does not change layout', (
    WidgetTester tester,
  ) async {
    final state = M3ESwipeToDismissBoxState();
    await tester.pumpWidget(_host(state: state));
    await tester.pumpAndSettle();

    final Size boxSize = tester.getSize(find.byType(M3ESwipeToDismissBox));
    expect(boxSize, const Size(400, 56));
    expect(tester.getSize(find.byKey(_backgroundKey)), boxSize);
    expect(tester.getSize(find.byKey(_contentKey)), boxSize);

    final TestGesture gesture = await _startDrag(tester);
    await _moveBy(tester, gesture, 40);
    expect(tester.getSize(find.byKey(_contentKey)), boxSize);
    expect(tester.getSize(find.byKey(_backgroundKey)), boxSize);
    expect(tester.getSize(find.byType(M3ESwipeToDismissBox)), boxSize);

    await gesture.up();
    await tester.pumpAndSettle();
    expect(state.settledValue, M3ESwipeToDismissBoxValue.settled);
  });

  testWidgets('snaps back below the positional threshold', (
    WidgetTester tester,
  ) async {
    final state = M3ESwipeToDismissBoxState();
    var dismissals = 0;
    await tester.pumpWidget(
      _host(state: state, onDismiss: (_) => dismissals++),
    );
    await tester.pumpAndSettle();

    expect(state.dismissThreshold, 56);

    final TestGesture gesture = await _startDrag(tester);
    await _moveBy(tester, gesture, 40);
    expect(state.dismissDirection, M3ESwipeToDismissBoxValue.startToEnd);
    expect(state.currentValue, M3ESwipeToDismissBoxValue.settled);
    expect(state.targetValue, M3ESwipeToDismissBoxValue.settled);
    expect(state.progress, closeTo(0.1, 0.05));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(state.settledValue, M3ESwipeToDismissBoxValue.settled);
    expect(state.currentValue, M3ESwipeToDismissBoxValue.settled);
    expect(state.offset, 0);
    expect(state.progress, 0);
    expect(dismissals, 0);
  });

  testWidgets('56 threshold can exceed a narrow box travel', (
    WidgetTester tester,
  ) async {
    final state = M3ESwipeToDismissBoxState();
    await tester.pumpWidget(_host(state: state, width: 40));
    await tester.pumpAndSettle();

    expect(state.dismissThreshold, 56);

    await _dragBy(tester, 40);
    expect(state.settledValue, M3ESwipeToDismissBoxValue.settled);
  });
}

void _registerDismissTests() {
  testWidgets('crosses the threshold and dismisses start to end', (
    WidgetTester tester,
  ) async {
    final state = M3ESwipeToDismissBoxState();
    final dismissed = <M3ESwipeToDismissBoxValue>[];
    await tester.pumpWidget(_host(state: state, onDismiss: dismissed.add));
    await tester.pumpAndSettle();

    final TestGesture gesture = await _startDrag(tester);
    await _moveBy(tester, gesture, 100);
    expect(state.dismissDirection, M3ESwipeToDismissBoxValue.startToEnd);
    expect(state.targetValue, M3ESwipeToDismissBoxValue.startToEnd);
    expect(state.currentValue, M3ESwipeToDismissBoxValue.settled);
    expect(state.progress, closeTo(0.25, 0.05));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(state.settledValue, M3ESwipeToDismissBoxValue.startToEnd);
    expect(state.offset, 400);
    expect(dismissed, <M3ESwipeToDismissBoxValue>[
      M3ESwipeToDismissBoxValue.startToEnd,
    ]);
  });

  testWidgets('dismisses end to start', (WidgetTester tester) async {
    final state = M3ESwipeToDismissBoxState();
    final dismissed = <M3ESwipeToDismissBoxValue>[];
    await tester.pumpWidget(_host(state: state, onDismiss: dismissed.add));
    await tester.pumpAndSettle();

    await _dragBy(tester, -260);

    expect(state.settledValue, M3ESwipeToDismissBoxValue.endToStart);
    expect(state.offset, -400);
    expect(dismissed, <M3ESwipeToDismissBoxValue>[
      M3ESwipeToDismissBoxValue.endToStart,
    ]);
  });

  testWidgets('velocity dismisses before the positional threshold', (
    WidgetTester tester,
  ) async {
    final state = M3ESwipeToDismissBoxState();
    await tester.pumpWidget(_host(state: state));
    await tester.pumpAndSettle();

    // The 50px travel stays below the 56px threshold; only the fling
    // dismisses.
    await tester.fling(
      find.byType(M3ESwipeToDismissBox),
      const Offset(50, 0),
      1200,
    );
    await tester.pumpAndSettle();

    expect(state.settledValue, M3ESwipeToDismissBoxValue.startToEnd);
    expect(state.offset, 400);
  });
}

void _registerDirectionTests() {
  testWidgets('RTL flips logical dismiss directions', (
    WidgetTester tester,
  ) async {
    final state = M3ESwipeToDismissBoxState();
    await tester.pumpWidget(
      _host(state: state, textDirection: TextDirection.rtl),
    );
    await tester.pumpAndSettle();

    final Rect before = tester.getRect(find.byKey(_contentKey));
    final TestGesture gesture = await _startDrag(tester);
    await _moveBy(tester, gesture, -250);
    final Rect during = tester.getRect(find.byKey(_contentKey));

    expect(state.dismissDirection, M3ESwipeToDismissBoxValue.startToEnd);
    expect(state.offset, greaterThan(0));
    expect(during.left, lessThan(before.left));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(state.settledValue, M3ESwipeToDismissBoxValue.startToEnd);
    expect(state.offset, 400);
  });

  testWidgets('RTL end-to-start swipe dismisses end to start', (
    WidgetTester tester,
  ) async {
    final state = M3ESwipeToDismissBoxState();
    await tester.pumpWidget(
      _host(state: state, textDirection: TextDirection.rtl),
    );
    await tester.pumpAndSettle();

    await _dragBy(tester, 260);

    expect(state.settledValue, M3ESwipeToDismissBoxValue.endToStart);
    expect(state.offset, -400);
  });

  testWidgets('gestures disabled ignores drags', (WidgetTester tester) async {
    final state = M3ESwipeToDismissBoxState();
    await tester.pumpWidget(_host(state: state, gesturesEnabled: false));
    await tester.pumpAndSettle();

    await _dragBy(tester, 300);

    expect(state.settledValue, M3ESwipeToDismissBoxValue.settled);
    expect(state.offset, 0);
  });

  testWidgets('enable flags block their own direction', (
    WidgetTester tester,
  ) async {
    final state = M3ESwipeToDismissBoxState();
    await tester.pumpWidget(_host(state: state, enableStartToEnd: false));
    await tester.pumpAndSettle();

    await _dragBy(tester, 300);
    expect(state.settledValue, M3ESwipeToDismissBoxValue.settled);

    await _dragBy(tester, -300);
    expect(state.settledValue, M3ESwipeToDismissBoxValue.endToStart);
  });
}

void _registerProgrammaticTests() {
  testWidgets('programmatic dismiss, snap and reset', (
    WidgetTester tester,
  ) async {
    final state = M3ESwipeToDismissBoxState();
    final dismissed = <M3ESwipeToDismissBoxValue>[];
    await tester.pumpWidget(_host(state: state, onDismiss: dismissed.add));
    await tester.pumpAndSettle();

    final Future<void> dismissFuture = state.dismiss(
      M3ESwipeToDismissBoxValue.endToStart,
    );
    await tester.pumpAndSettle();
    await dismissFuture;

    expect(state.settledValue, M3ESwipeToDismissBoxValue.endToStart);
    expect(state.offset, -400);
    expect(dismissed, <M3ESwipeToDismissBoxValue>[
      M3ESwipeToDismissBoxValue.endToStart,
    ]);

    await state.snapTo(M3ESwipeToDismissBoxValue.startToEnd);
    await tester.pumpAndSettle();
    expect(state.settledValue, M3ESwipeToDismissBoxValue.startToEnd);
    expect(state.offset, 400);

    final Future<void> resetFuture = state.reset();
    await tester.pumpAndSettle();
    await resetFuture;
    expect(state.settledValue, M3ESwipeToDismissBoxValue.settled);
    expect(state.offset, 0);
    expect(dismissed, <M3ESwipeToDismissBoxValue>[
      M3ESwipeToDismissBoxValue.endToStart,
      M3ESwipeToDismissBoxValue.startToEnd,
    ]);
  });
}

void _registerValueTests() {
  testWidgets('initial dismissed value anchors content and notifies', (
    WidgetTester tester,
  ) async {
    final state = M3ESwipeToDismissBoxState(
      initialValue: M3ESwipeToDismissBoxValue.endToStart,
    );
    final dismissed = <M3ESwipeToDismissBoxValue>[];
    await tester.pumpWidget(_host(state: state, onDismiss: dismissed.add));
    await tester.pumpAndSettle();

    expect(state.settledValue, M3ESwipeToDismissBoxValue.endToStart);
    expect(state.offset, -400);
    expect(dismissed, <M3ESwipeToDismissBoxValue>[
      M3ESwipeToDismissBoxValue.endToStart,
    ]);
  });

  testWidgets('currentValue follows the nearest anchor during a drag', (
    WidgetTester tester,
  ) async {
    final state = M3ESwipeToDismissBoxState();
    await tester.pumpWidget(_host(state: state));
    await tester.pumpAndSettle();

    final TestGesture gesture = await _startDrag(tester);
    await _moveBy(tester, gesture, 100);
    // Past the 56px threshold, but still nearest to the settled anchor.
    expect(state.targetValue, M3ESwipeToDismissBoxValue.startToEnd);
    expect(state.currentValue, M3ESwipeToDismissBoxValue.settled);

    await _moveBy(tester, gesture, 150);
    // Past the box midpoint, so the nearest anchor is start to end.
    expect(state.targetValue, M3ESwipeToDismissBoxValue.startToEnd);
    expect(state.currentValue, M3ESwipeToDismissBoxValue.startToEnd);
    expect(state.progress, closeTo(0.625, 0.05));

    await gesture.up();
    await tester.pumpAndSettle();
  });
}
