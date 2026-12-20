import 'package:flutter_test/flutter_test.dart';
import 'package:yolugra/core/widgets/price_button.dart';
import 'package:yolugra/features/trip_details/presentation/widgets/seat_picker.dart';

import 'widgets_test.dart' show app;

void main() {
  testWidgets('the seat picker shows a tile per free seat and reports the tapped one', (tester) async {
    final picked = <int>[];
    await tester.pumpWidget(app(SeatPicker(free: 3, selected: 1, onSelected: picked.add)));
    for (final n in ['1', '2', '3']) {
      expect(find.text(n), findsOneWidget);
    }
    expect(find.text('4'), findsNothing);
    await tester.tap(find.text('3'));
    expect(picked, [3]);
  });

  testWidgets('the seat picker keeps one tile when no seat is free', (tester) async {
    await tester.pumpWidget(app(SeatPicker(free: 0, selected: 1, onSelected: (_) {})));
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('the price button shows the price, or only the label without one', (tester) async {
    var taps = 0;
    await tester.pumpWidget(app(PriceButton(label: 'Send', price: '360 TMT', onPressed: () => taps++)));
    expect(find.text('360 TMT'), findsOneWidget);
    await tester.tap(find.text('Send'));
    expect(taps, 1);

    await tester.pumpWidget(app(PriceButton(label: 'Send', onPressed: () {})));
    expect(find.text('Send'), findsOneWidget);
    expect(find.text('360 TMT'), findsNothing);
  });
}
