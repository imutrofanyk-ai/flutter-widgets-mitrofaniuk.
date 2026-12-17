import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/widgets/custom_button.dart';

Widget wrap(Widget child) =>
    MaterialApp(home: Scaffold(body: Center(child: child)));

void main() {
  group('CustomButton Widget Tests', () {
    testWidgets('renders text', (tester) async {
      await tester.pumpWidget(
          wrap(CustomButton(text: 'Зберегти', onPressed: () {})));
      expect(find.text('Зберегти'), findsOneWidget);
    });

    testWidgets('calls onPressed when tapped', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
          wrap(CustomButton(text: 'Тап', onPressed: () => taps++)));
      await tester.tap(find.byType(CustomButton));
      await tester.pump();
      expect(taps, 1);
    });

    testWidgets('shows loading state and ignores taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(wrap(CustomButton(
        text: 'Тап',
        isLoading: true,
        onPressed: () => taps++,
      )));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Тап'), findsNothing);
      await tester.tap(find.byType(CustomButton));
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('outline style uses OutlinedButton', (tester) async {
      await tester.pumpWidget(wrap(CustomButton(
        text: 'Outline',
        style: CustomButtonStyle.outline,
        onPressed: () {},
      )));
      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });

    testWidgets('renders icon', (tester) async {
      await tester.pumpWidget(wrap(CustomButton(
        text: 'З іконкою',
        icon: const Icon(Icons.save),
        onPressed: () {},
      )));
      expect(find.byIcon(Icons.save), findsOneWidget);
    });

    testWidgets('is disabled when onPressed is null', (tester) async {
      await tester.pumpWidget(wrap(const CustomButton(text: 'Off')));
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    });
  });
}
