import 'package:flutter/material.dart';

import '../models/product.dart';
import '../utils/constants.dart';

/// Картка товару з жестами й анімаціями:
///  * свайп вправо -> додати/прибрати з обраного;
///  * картка трохи стискається під пальцем (tap animation);
///  * тап по зображенню -> плавне збільшення (zoom);
///  * при [isLoading] показується shimmer-заглушка.
///
/// Висоти не фіксує: у списку/сітці задавайте їй ~[AppSizes.cardHeight].
class ProductCard extends StatefulWidget {
  final Product product;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onAddToCart;
  final bool isFavorite;
  final bool isLoading;

  const ProductCard({
    super.key,
    required this.product,
    required this.onFavoriteToggle,
    required this.onAddToCart,
    this.isFavorite = false,
    this.isLoading = false,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _pressed = false;
  bool _zoomed = false;

  IconData get _categoryIcon {
    switch (widget.product.category) {
      case ProductCategory.electronics:
        return Icons.headphones;
      case ProductCategory.books:
        return Icons.menu_book;
      case ProductCategory.clothes:
        return Icons.checkroom;
      case ProductCategory.food:
        return Icons.local_cafe;
    }
  }

  Widget _buildImage(ColorScheme scheme) {
    final url = widget.product.imageUrl;
    final placeholder = Container(
      color: scheme.primaryContainer,
      alignment: Alignment.center,
      child: Icon(_categoryIcon, size: 56, color: scheme.onPrimaryContainer),
    );
    if (url == null) return placeholder;
    return Image.network(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : const _Shimmer(child: _Block()),
      errorBuilder: (context, error, stack) => placeholder,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) return const _ProductCardSkeleton();

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final product = widget.product;

    final card = Listener(
      onPointerDown: (_) => setState(() => _pressed = true),
      onPointerUp: (_) => setState(() => _pressed = false),
      onPointerCancel: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Card(
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radius)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: AppSizes.cardImageHeight,
                width: double.infinity,
                child: ClipRect(
                  child: GestureDetector(
                    key: const Key('image_zoom'),
                    onTap: () => setState(() => _zoomed = !_zoomed),
                    child: AnimatedScale(
                      scale: _zoomed ? 1.3 : 1.0,
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      child: _buildImage(scheme),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name,
                        style: theme.textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(product.description,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text('${product.price.toStringAsFixed(0)} ₴',
                              style: theme.textTheme.titleMedium?.copyWith(
                                  color: scheme.primary,
                                  fontWeight: FontWeight.bold)),
                        ),
                        IconButton(
                          key: const Key('favorite_button'),
                          tooltip: 'В обране',
                          onPressed: widget.onFavoriteToggle,
                          icon: Icon(
                            widget.isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: widget.isFavorite ? Colors.red : null,
                          ),
                        ),
                        IconButton.filled(
                          key: Key('add_to_cart_${product.id}'),
                          tooltip: 'Додати в кошик',
                          onPressed: widget.onAddToCart,
                          icon: const Icon(Icons.add_shopping_cart),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return Dismissible(
      key: ValueKey('dismiss_${product.id}'),
      direction: DismissDirection.startToEnd,
      // Повертаємо false: картка не зникає, ми лише перемикаємо "обране".
      confirmDismiss: (_) async {
        widget.onFavoriteToggle();
        return false;
      },
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 24),
        decoration: BoxDecoration(
          color: Colors.red.shade100,
          borderRadius: BorderRadius.circular(AppSizes.radius),
        ),
        child: const Icon(Icons.favorite, color: Colors.red, size: 32),
      ),
      child: card,
    );
  }
}

/// Сірий прямокутник — "скелет" майбутнього контенту.
class _Block extends StatelessWidget {
  final double? height;
  final double? width;
  const _Block({this.height, this.width});

  @override
  Widget build(BuildContext context) => Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
        ),
      );
}

class _ProductCardSkeleton extends StatelessWidget {
  const _ProductCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radius)),
      child: const _Shimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Block(height: AppSizes.cardImageHeight, width: double.infinity),
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Block(height: 18, width: 160),
                  SizedBox(height: 8),
                  _Block(height: 12, width: double.infinity),
                  SizedBox(height: 6),
                  _Block(height: 12, width: 200),
                  SizedBox(height: 16),
                  _Block(height: 24, width: 90),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shimmer: світла смуга, що біжить по сірих блоках.
/// Градієнт зсувається за допомогою AnimationController, який повторюється.
class _Shimmer extends StatefulWidget {
  final Widget child;
  const _Shimmer({required this.child});

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = dark ? Colors.grey.shade800 : Colors.grey.shade300;
    final highlight = dark ? Colors.grey.shade600 : Colors.grey.shade100;

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => ShaderMask(
        blendMode: BlendMode.srcATop,
        shaderCallback: (bounds) => LinearGradient(
          colors: [base, highlight, base],
          stops: const [0.1, 0.3, 0.4],
          begin: const Alignment(-1, -0.3),
          end: const Alignment(1, 0.3),
          transform: _SlidingGradient(_controller.value * 2 - 1),
        ).createShader(bounds),
        child: child,
      ),
    );
  }
}

class _SlidingGradient extends GradientTransform {
  final double slide;
  const _SlidingGradient(this.slide);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * slide, 0, 0);
}
