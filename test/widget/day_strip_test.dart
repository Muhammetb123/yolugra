import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yolugra/core/widgets/day_strip.dart';

import 'widgets_test.dart' show app;

void main() {
  final now = DateTime(2026, 12, 20, 9);
  final today = DateTime(2026, 12, 20);
  final tomorrow = DateTime(2026, 12, 21);

  Future<List<DateTime?>> pumpStrip(WidgetTester tester, DateTime? selected, {VoidCallback? onPickOther}) async {
    final picked = <DateTime?>[];
    await tester.pumpWidget(
      app(
        DayStrip(selected: selected, onSelected: picked.add, onPickOther: onPickOther ?? () {}, now: now),
        locale: const Locale('ru'),
      ),
    );
    return picked;
  }

  testWidgets('shows today and the next days', (tester) async {
    await pumpStrip(tester, null);
    expect(find.text('Сегодня'), findsOneWidget);
    for (final day in ['20', '21', '22', '23']) {
      expect(find.text(day), findsOneWidget);
    }
  });

  testWidgets('tapping a day selects it, tapping it again clears the date', (tester) async {
    var picked = await pumpStrip(tester, null);
    await tester.tap(find.text('21'));
    expect(picked, [tomorrow]);

    picked = await pumpStrip(tester, today);
    await tester.tap(find.text('20'));
    expect(picked, [null]);
  });

  testWidgets('a later date shows on the calendar tile and opens the picker', (tester) async {
    var opened = 0;
    await pumpStrip(tester, DateTime(2027, 1, 12), onPickOther: () => opened++);
    expect(find.byIcon(Icons.calendar_month_rounded), findsNothing);
    await tester.tap(find.text('12'));
    expect(opened, 1);
  });
}
