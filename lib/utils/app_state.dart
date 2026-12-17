import 'package:flutter/material.dart';

import '../models/product.dart';
import '../models/user.dart';

/// Єдине джерело правди (single source of truth) для всього застосунку.
///
/// Принципи:
///  * стан приватний, назовні — лише геттери (інкапсуляція);
///  * списки не віддаємо напряму, а як незмінну копію (immutable updates);
///  * кожна зміна завершується [notifyListeners], тож UI перемальовується сам;
///  * вхідні дані перевіряємо (validation), щоб не зіпсувати стан.
class AppState extends ChangeNotifier {
  final List<Product> _favoriteProducts = [];
  User? _currentUser;
  int _cartItemsCount = 0;

  List<Product> get favoriteProducts => List.unmodifiable(_favoriteProducts);
  User? get currentUser => _currentUser;
  int get cartItemsCount => _cartItemsCount;

  set currentUser(User? user) {
    if (_currentUser == user) return; // нічого не змінилось — не будимо UI
    _currentUser = user;
    notifyListeners();
  }

  bool isFavorite(Product product) =>
      _favoriteProducts.any((p) => p.id == product.id);

  /// Додає товар в обране, а якщо він уже там — прибирає.
  void toggleFavorite(Product product) {
    _validate(product);
    if (isFavorite(product)) {
      _favoriteProducts.removeWhere((p) => p.id == product.id);
    } else {
      _favoriteProducts.add(product);
    }
    notifyListeners();
  }

  void addToCart(Product product) {
    _validate(product);
    _cartItemsCount++;
    notifyListeners();
  }

  void removeFromCart() {
    if (_cartItemsCount == 0) return; // лічильник не може піти в мінус
    _cartItemsCount--;
    notifyListeners();
  }

  void clearCart() {
    if (_cartItemsCount == 0) return;
    _cartItemsCount = 0;
    notifyListeners();
  }

  void _validate(Product product) {
    if (product.id.isEmpty) {
      throw ArgumentError.value(product.id, 'product.id', 'не може бути порожнім');
    }
  }
}

/// Передає [AppState] вниз по дереву віджетів без сторонніх пакетів.
/// Будь-який віджет, що викликав [AppScope.of], автоматично перебудовується,
/// коли стан змінюється (InheritedNotifier стежить за ChangeNotifier).
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope не знайдено вище по дереву віджетів');
    return scope!.notifier!;
  }
}
