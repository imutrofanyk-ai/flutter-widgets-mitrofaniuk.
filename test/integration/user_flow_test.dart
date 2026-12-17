import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/main.dart';
import 'package:mobile_widgets_app/utils/constants.dart';

void main() {
  testWidgets('user adds product to cart and favorites, sees it in profile',
      (tester) async {
    await tester.pumpWidget(const MyApp(productsLoadDelay: Duration.zero));

    // Вкладка "Товари".
    await tester.tap(find.text('Товари'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50)); // завантаження "завершилось"
    await tester.pumpAndSettle();

    final first = mockProducts.first;

    // Додаємо в кошик -> бейдж у AppBar показує 1.
    await tester.tap(find.byKey(Key('add_to_cart_${first.id}')));
    await tester.pump();
    expect(find.byKey(const Key('cart_count')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('cart_count'))).data, '1');

    // Додаємо в обране.
    await tester.tap(find.byKey(const Key('favorite_button')).first);
    await tester.pump();

    // Вкладка "Профіль" показує обраний товар.
    await tester.tap(find.text('Профіль'));
    await tester.pumpAndSettle();
    expect(find.text('Обрані товари (1)'), findsOneWidget);
    expect(find.text(first.name), findsOneWidget);
  });
}
