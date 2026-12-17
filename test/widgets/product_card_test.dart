import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/models/product.dart';
import 'package:mobile_widgets_app/widgets/product_card.dart';

const product = Product(
  id: 'p1',
  name: 'Навушники',
  description: 'Опис',
  price: 1000,
  category: ProductCategory.electronics,
);

Widget wrap(Widget child) => MaterialApp(
      home: Scaffold(
        body: Center(child: SizedBox(width: 360, height: 320, child: child)),
      ),
    );

void main() {
  group('ProductCard Tests', () {
    testWidgets('renders name and price', (tester) async {
      await tester.pumpWidget(wrap(ProductCard(
        product: product,
        onFavoriteToggle: () {},
        onAddToCart: () {},
      )));
      expect(find.text('Навушники'), findsOneWidget);
      expect(find.text('1000 ₴'), findsOneWidget);
    });

    testWidgets('favorite and cart buttons call callbacks', (tester) async {
      var favs = 0, carts = 0;
      await tester.pumpWidget(wrap(ProductCard(
        product: product,
        onFavoriteToggle: () => favs++,
        onAddToCart: () => carts++,
      )));
      await tester.tap(find.byKey(const Key('favorite_button')));
      await tester.tap(find.byKey(const Key('add_to_cart_p1')));
      expect([favs, carts], [1, 1]);
    });

    testWidgets('swipe right toggles favorite', (tester) async {
      var favs = 0;
      await tester.pumpWidget(wrap(ProductCard(
        product: product,
        onFavoriteToggle: () => favs++,
        onAddToCart: () {},
      )));
      await tester.fling(find.byType(ProductCard), const Offset(300, 0), 1000);
      await tester.pumpAndSettle();
      expect(favs, 1);
      // Картка не зникає після свайпу.
      expect(find.text('Навушники'), findsOneWidget);
    });

    testWidgets('shows filled heart when favorite', (tester) async {
      await tester.pumpWidget(wrap(ProductCard(
        product: product,
        isFavorite: true,
        onFavoriteToggle: () {},
        onAddToCart: () {},
      )));
      expect(find.byIcon(Icons.favorite), findsOneWidget);
    });

    testWidgets('loading state shows skeleton instead of content',
        (tester) async {
      await tester.pumpWidget(wrap(ProductCard(
        product: product,
        isLoading: true,
        onFavoriteToggle: () {},
        onAddToCart: () {},
      )));
      expect(find.text('Навушники'), findsNothing);
    });
  });
}
