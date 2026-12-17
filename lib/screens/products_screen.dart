import 'package:flutter/material.dart';

import '../utils/app_state.dart';
import '../utils/constants.dart';
import '../widgets/product_card.dart';

/// Каталог товарів. Спочатку імітує завантаження (shimmer), потім показує сітку.
class ProductsScreen extends StatefulWidget {
  final Duration loadDelay;
  const ProductsScreen({
    super.key,
    this.loadDelay = const Duration(milliseconds: 1200),
  });

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.loadDelay, () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    // MaxCrossAxisExtent: на телефоні — 1 колонка, на широкому екрані — кілька.
    return GridView.builder(
      padding: const EdgeInsets.all(AppSizes.padding),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 420,
        mainAxisExtent: AppSizes.cardHeight,
        crossAxisSpacing: AppSizes.padding,
        mainAxisSpacing: AppSizes.padding,
      ),
      itemCount: mockProducts.length,
      itemBuilder: (context, i) {
        final product = mockProducts[i];
        return ProductCard(
          product: product,
          isLoading: _loading,
          isFavorite: state.isFavorite(product),
          onFavoriteToggle: () => state.toggleFavorite(product),
          onAddToCart: () {
            state.addToCart(product);
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(
                content: Text('«${product.name}» додано в кошик'),
                duration: const Duration(seconds: 1),
              ));
          },
        );
      },
    );
  }
}
