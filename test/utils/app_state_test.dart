import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_widgets_app/models/product.dart';
import 'package:mobile_widgets_app/models/user.dart';
import 'package:mobile_widgets_app/utils/app_state.dart';

const p1 = Product(
    id: 'p1',
    name: 'A',
    description: '',
    price: 1,
    category: ProductCategory.books);

void main() {
  group('AppState', () {
    late AppState state;
    late int notifications;

    setUp(() {
      state = AppState();
      notifications = 0;
      state.addListener(() => notifications++);
    });

    test('toggleFavorite adds then removes and notifies', () {
      state.toggleFavorite(p1);
      expect(state.isFavorite(p1), isTrue);
      expect(state.favoriteProducts.length, 1);

      state.toggleFavorite(p1);
      expect(state.isFavorite(p1), isFalse);
      expect(notifications, 2);
    });

    test('addToCart increments counter', () {
      state.addToCart(p1);
      state.addToCart(p1);
      expect(state.cartItemsCount, 2);
      expect(notifications, 2);
    });

    test('removeFromCart never goes below zero', () {
      state.removeFromCart();
      expect(state.cartItemsCount, 0);
      expect(notifications, 0);
      state.addToCart(p1);
      state.removeFromCart();
      expect(state.cartItemsCount, 0);
    });

    test('clearCart resets counter', () {
      state.addToCart(p1);
      state.clearCart();
      expect(state.cartItemsCount, 0);
    });

    test('setting same user does not notify', () {
      const u = User(id: '1', name: 'Іван', email: 'a@b.c');
      state.currentUser = u;
      state.currentUser = u;
      expect(notifications, 1);
      expect(state.currentUser, u);
    });

    test('invalid product throws ArgumentError', () {
      const bad = Product(
          id: '',
          name: 'x',
          description: '',
          price: 0,
          category: ProductCategory.food);
      expect(() => state.addToCart(bad), throwsArgumentError);
      expect(() => state.toggleFavorite(bad), throwsArgumentError);
    });

    test('favoriteProducts is unmodifiable', () {
      expect(() => state.favoriteProducts.add(p1), throwsUnsupportedError);
    });
  });
}
