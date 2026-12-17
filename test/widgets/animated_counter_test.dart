import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/widgets/animated_counter.dart';

Widget wrap(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

String valueText(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('counter_value'))).data!;

void main() {
  group('AnimatedCounter Tests', () {
    testWidgets('starts with initial value', (tester) async {
      await tester.pumpWidget(
          wrap(const AnimatedCounter(initialValue: 3, maxValue: 10)));
      expect(valueText(tester), '3');
      expect(find.text('3 / 10'), findsOneWidget);
    });

    testWidgets('increments and decrements', (tester) async {
      final changes = <int>[];
      await tester.pumpWidget(wrap(
          AnimatedCounter(maxValue: 5, onChanged: changes.add)));

      await tester.tap(find.byKey(const Key('counter_increment')));
      await tester.pumpAndSettle();
      expect(valueText(tester), '1');

      await tester.tap(find.byKey(const Key('counter_decrement')));
      await tester.pumpAndSettle();
      expect(valueText(tester), '0');
      expect(changes, [1, 0]);
    });

    testWidgets('cannot go below zero', (tester) async {
      await tester.pumpWidget(wrap(const AnimatedCounter(maxValue: 5)));
      await tester.tap(find.byKey(const Key('counter_decrement')));
      await tester.pumpAndSettle();
      expect(valueText(tester), '0');
    });

    testWidgets('stops at maxValue', (tester) async {
      await tester.pumpWidget(wrap(const AnimatedCounter(maxValue: 2)));
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.byKey(const Key('counter_increment')));
        await tester.pumpAndSettle();
      }
      expect(valueText(tester), '2');
    });
  });
}
