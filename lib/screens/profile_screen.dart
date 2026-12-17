import 'package:flutter/material.dart';

import '../models/user.dart';
import '../utils/app_state.dart';
import '../utils/constants.dart';
import '../widgets/profile_widget.dart';

/// Профіль користувача + список обраних товарів.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context, AppState state, User user) async {
    final controller = TextEditingController(text: user.name);
    final formKey = GlobalKey<FormState>();

    final newName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Редагувати ім\'я'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Ім\'я'),
            // Валідація: порожнє ім'я не приймаємо.
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Введіть ім\'я' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Скасувати'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, controller.text.trim());
              }
            },
            child: const Text('Зберегти'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (newName != null) state.currentUser = user.copyWith(name: newName);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;
    final favorites = state.favoriteProducts;
    final theme = Theme.of(context);

    if (user == null) {
      return const Center(child: Text('Користувач не авторизований'));
    }

    return ListView(
      padding: const EdgeInsets.all(AppSizes.padding),
      children: [
        ProfileWidget(
          user: user,
          onEditPressed: () => _editName(context, state, user),
        ),
        const SizedBox(height: 24),
        Text('Обрані товари (${favorites.length})',
            style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (favorites.isEmpty)
          const Text('Поки порожньо. Свайпніть картку вправо або натисніть ♥.')
        else
          for (final p in favorites)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.favorite, color: Colors.red),
              title: Text(p.name),
              subtitle: Text('${p.price.toStringAsFixed(0)} ₴'),
              trailing: IconButton(
                tooltip: 'Прибрати',
                icon: const Icon(Icons.close),
                onPressed: () => state.toggleFavorite(p),
              ),
            ),
      ],
    );
  }
}
