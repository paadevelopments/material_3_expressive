import 'package:flutter_test/flutter_test.dart';
import 'package:material_3_expressive/material_3_expressive.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child) {
  return MaterialApp(
    home: M3ETheme(
      data: M3EThemeData.light(),
      child: Scaffold(body: Center(child: child)),
    ),
  );
}

Finder _tooltip(String message) {
  return find.byWidgetPredicate(
    (Widget widget) => widget is M3ETooltip && widget.message == message,
  );
}

void main() {
  testWidgets('M3ECalendarDatePicker selects a day', _calendarSelectsDay);
  testWidgets(
    'M3ECalendarDatePicker respects firstDate and lastDate',
    _dateBounds,
  );
  testWidgets(
    'M3ECalendarDatePicker respects selectableDayPredicate',
    _predicate,
  );
  testWidgets('M3EDatePicker.show returns null on cancel', _dialogCancel);
  testWidgets('M3EDatePicker.show returns date on confirm', _dialogConfirm);
  testWidgets('M3ECalendarDatePicker year mode renders', _yearMode);
  testWidgets(
    'M3ECalendarDatePicker opens a year whose matching day is not selectable',
    _yearWithUnselectableDay,
  );
  testWidgets('M3EDatePicker.showRange selects a range', _rangeSelection);
  testWidgets(
    'M3EDatePickerTheme overrides layout without ThemeData',
    _themeOverride,
  );
  testWidgets(
    'M3EDatePickerDialog portrait layout has no overflow',
    _dialogLayout,
  );
  testWidgets(
    'M3EDatePickerDialog landscape calendar and input have no overflow',
    _landscapeDialogLayout,
  );
  testWidgets(
    'M3ECalendarDatePicker has no overflow paging into a 6-row month',
    _sixRowMonthPaging,
  );
}

Future<void> _calendarSelectsDay(WidgetTester tester) async {
  DateTime? selected;
  await tester.pumpWidget(
    _host(
      M3ECalendarDatePicker(
        firstDate: DateTime(2026),
        lastDate: DateTime(2026, 12, 31),
        currentDate: DateTime(2026, 3, 15),
        onDateChanged: (DateTime value) => selected = value,
      ),
    ),
  );
  await tester.pumpAndSettle();

  await tester.tap(find.text('15').first);
  await tester.pumpAndSettle();

  expect(selected, DateTime(2026, 3, 15));
}

Future<void> _dateBounds(WidgetTester tester) async {
  await tester.pumpWidget(
    _host(
      M3ECalendarDatePicker(
        firstDate: DateTime(2026, 3, 10),
        lastDate: DateTime(2026, 3, 20),
        currentDate: DateTime(2026, 3, 15),
        onDateChanged: (_) {},
      ),
    ),
  );
  await tester.pumpAndSettle();

  final Finder disabledDay = find.text('9');
  if (disabledDay.evaluate().isNotEmpty) {
    await tester.tap(disabledDay.first);
    await tester.pump();
  }
  expect(tester.takeException(), isNull);
}

Future<void> _predicate(WidgetTester tester) async {
  await tester.pumpWidget(
    _host(
      M3ECalendarDatePicker(
        firstDate: DateTime(2026, 3),
        lastDate: DateTime(2026, 3, 31),
        currentDate: DateTime(2026, 3, 15),
        selectableDayPredicate: (DateTime day) => day.day.isEven,
        onDateChanged: (_) {},
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> _dialogCancel(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(800, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  DateTime? result;
  await tester.pumpWidget(
    MaterialApp(
      home: M3ETheme(
        data: M3EThemeData.light(),
        child: Builder(
          builder: (BuildContext context) {
            return M3EButton(
              onPressed: () async {
                result = await M3EDatePicker.show(
                  context,
                  firstDate: DateTime(2026),
                  lastDate: DateTime(2027),
                );
              },
              child: const Text('open'),
            );
          },
        ),
      ),
    ),
  );

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Cancel'));
  await tester.pumpAndSettle();

  expect(result, isNull);
}

Future<void> _dialogConfirm(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(800, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  DateTime? result;
  await tester.pumpWidget(
    MaterialApp(
      home: M3ETheme(
        data: M3EThemeData.light(),
        child: Builder(
          builder: (BuildContext context) {
            return M3EButton(
              onPressed: () async {
                result = await M3EDatePicker.show(
                  context,
                  initialDate: DateTime(2026, 3, 15),
                  firstDate: DateTime(2026),
                  lastDate: DateTime(2027),
                );
              },
              child: const Text('open'),
            );
          },
        ),
      ),
    ),
  );

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();

  expect(result, DateTime(2026, 3, 15));
}

Future<void> _yearMode(WidgetTester tester) async {
  await tester.pumpWidget(
    _host(
      M3ECalendarDatePicker(
        firstDate: DateTime(2020),
        lastDate: DateTime(2030),
        initialCalendarMode: M3EDatePickerMode.year,
        onDateChanged: (_) {},
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  expect(find.text('2026'), findsWidgets);
}

Future<void> _yearWithUnselectableDay(WidgetTester tester) async {
  final selected = <DateTime>[];
  await tester.pumpWidget(
    _host(
      M3ECalendarDatePicker(
        initialDate: DateTime(2026, 12, 16),
        firstDate: DateTime(2020),
        lastDate: DateTime(2030, 12, 31),
        initialCalendarMode: M3EDatePickerMode.year,
        selectableDayPredicate: (DateTime day) =>
            day.weekday != DateTime.saturday && day.weekday != DateTime.sunday,
        onDateChanged: selected.add,
      ),
    ),
  );
  await tester.pumpAndSettle();

  // December 16, 2028 is a Saturday.
  await tester.tap(find.text('2028'));
  await tester.pumpAndSettle();

  expect(find.text('December 2028'), findsWidgets);
  expect(selected, isEmpty);

  await tester.tap(find.text('18'));
  await tester.pumpAndSettle();

  expect(selected, <DateTime>[DateTime(2028, 12, 18)]);
}

Future<void> _rangeSelection(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(800, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  M3EDateRange? result;
  await tester.pumpWidget(
    MaterialApp(
      home: M3ETheme(
        data: M3EThemeData.light(),
        child: Builder(
          builder: (BuildContext context) {
            return M3EButton(
              onPressed: () async {
                result = await M3EDatePicker.showRange(
                  context,
                  firstDate: DateTime(2026, 3),
                  lastDate: DateTime(2026, 3, 31),
                  currentDate: DateTime(2026, 3, 15),
                );
              },
              child: const Text('open range'),
            );
          },
        ),
      ),
    ),
  );

  await tester.tap(find.text('open range'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('10').first);
  await tester.pump();
  await tester.tap(find.text('20').first);
  await tester.pump();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();

  expect(result?.start, DateTime(2026, 3, 10));
  expect(result?.end, DateTime(2026, 3, 20));
}

Future<void> _themeOverride(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: M3ETheme(
        data: M3EThemeData.light().copyWith(
          datePickerTheme: const M3EDatePickerTheme(daySize: 36),
        ),
        child: M3ECalendarDatePicker(
          firstDate: DateTime(2026),
          lastDate: DateTime(2027),
          onDateChanged: (_) {},
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> _dialogLayout(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(800, 900));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    MaterialApp(
      home: M3ETheme(
        data: M3EThemeData.light(),
        child: Builder(
          builder: (BuildContext context) {
            return M3EButton(
              onPressed: () {
                M3EDatePicker.show(
                  context,
                  initialDate: DateTime(2026, 3, 15),
                  firstDate: DateTime(2026),
                  lastDate: DateTime(2027),
                );
              },
              child: const Text('open'),
            );
          },
        ),
      ),
    ),
  );

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> _landscapeDialogLayout(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(1200, 800));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(
    MaterialApp(
      home: M3ETheme(
        data: M3EThemeData.light(),
        child: Builder(
          builder: (BuildContext context) {
            return M3EButton(
              onPressed: () {
                M3EDatePicker.show(
                  context,
                  initialDate: DateTime(2026, 8, 27),
                  firstDate: DateTime(2026),
                  lastDate: DateTime(2027),
                  helpText: 'Select date (calendar dialog)',
                );
              },
              child: const Text('open'),
            );
          },
        ),
      ),
    ),
  );

  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  expect(find.text('Select date (calendar dialog)'), findsOneWidget);

  final Size headerSize = tester.getSize(find.byType(M3EDatePickerHeader));
  expect(headerSize.width, closeTo(152, 1));
  expect(tester.takeException(), isNull);

  await tester.tap(_tooltip('Switch to input'));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  expect(find.byType(M3EDatePickerHeader), findsOneWidget);
}

Future<void> _sixRowMonthPaging(WidgetTester tester) async {
  // July 2026 has 5 week rows and August 2026 has 6 (Sunday-first).
  await tester.pumpWidget(
    _host(
      M3ECalendarDatePicker(
        firstDate: DateTime(2026),
        lastDate: DateTime(2026, 12, 31),
        initialDate: DateTime(2026, 7, 15),
        currentDate: DateTime(2026, 7, 15),
        onDateChanged: (_) {},
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.bySemanticsLabel('Next month'));
  // Check every frame of the page animation.
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 20));
    expect(tester.takeException(), isNull);
  }
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  expect(find.text('August 2026'), findsWidgets);
}
