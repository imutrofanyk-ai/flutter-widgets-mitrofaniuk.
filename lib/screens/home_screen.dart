import 'package:flutter/material.dart';

import '../utils/app_state.dart';
import '../utils/constants.dart';
import '../widgets/animated_counter.dart';
import '../widgets/custom_button.dart';
import '../widgets/profile_widget.dart';
import 'products_screen.dart';
import 'profile_screen.dart';
import 'showcase_screen.dart';

/// Каркас застосунку: AppBar з бейджем кошика + нижня навігація з 4 вкладок.
class HomeScreen extends StatefulWidget {
  final Duration productsLoadDelay;
  const HomeScreen({
    super.key,
    this.productsLoadDelay = const Duration(milliseconds: 1200),
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    final pages = <Widget>[
      const _DashboardTab(),
      ProductsScreen(loadDelay: widget.productsLoadDelay),
      const ProfileScreen(),
      const ShowcaseScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mobile Widgets'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Badge(
              label: Text('${state.cartItemsCount}',
                  key: const Key('cart_count')),
              isLabelVisible: state.cartItemsCount > 0,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
        ],
      ),
      body: SafeArea(child: pages[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Головна'),
          NavigationDestination(icon: Icon(Icons.storefront_outlined), label: 'Товари'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Профіль'),
          NavigationDestination(icon: Icon(Icons.widgets_outlined), label: 'Віджети'),
        ],
      ),
    );
  }
}

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(AppSizes.padding),
      children: [
        if (user != null) ProfileWidget(user: user, isCompact: true),
        const SizedBox(height: 24),
        Text('Лічильник', style: theme.textTheme.titleLarge),
        const SizedBox(height: 12),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(AppSizes.padding),
            child: AnimatedCounter(maxValue: 10),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.favorite,
                label: 'Обране',
                value: '${state.favoriteProducts.length}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                icon: Icons.shopping_cart,
                label: 'У кошику',
                value: '${state.cartItemsCount}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Center(
          child: CustomButton(
            text: 'Очистити кошик',
            style: CustomButtonStyle.danger,
            icon: const Icon(Icons.delete_outline, size: 18),
            onPressed: state.cartItemsCount == 0 ? null : state.clearCart,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _StatTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.padding),
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(height: 8),
            Text(value, style: theme.textTheme.headlineMedium),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
