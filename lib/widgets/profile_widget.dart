import 'package:flutter/material.dart';

import '../models/user.dart';
import 'custom_button.dart';

/// Профіль користувача: аватар (ініціали), ім'я та email.
///
/// Два режими:
///  * [isCompact] = true  — один рядок (для списків і шапок);
///  * [isCompact] = false — велика картка по центру.
///
/// Приклад:
/// ```dart
/// ProfileWidget(user: mockUser, isCompact: true, onEditPressed: () {})
/// ```
/// Кольори та шрифти беруться з Theme, тому віджет підлаштовується
/// під світлу й темну теми. Розмір аватара залежить від доступної ширини.
class ProfileWidget extends StatelessWidget {
  final User user;
  final VoidCallback? onEditPressed;
  final bool isCompact;

  const ProfileWidget({
    super.key,
    required this.user,
    this.onEditPressed,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 360;
        final radius = isCompact ? 22.0 : (narrow ? 36.0 : 48.0);

        final avatar = CircleAvatar(
          radius: radius,
          backgroundColor: scheme.primaryContainer,
          child: Text(
            user.initials,
            style: (isCompact
                    ? theme.textTheme.titleMedium
                    : theme.textTheme.headlineMedium)
                ?.copyWith(color: scheme.onPrimaryContainer),
          ),
        );

        if (isCompact) {
          return Row(
            children: [
              avatar,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name,
                        style: theme.textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis),
                    Text(user.email,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                        overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              if (onEditPressed != null)
                IconButton(
                  tooltip: 'Редагувати',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: onEditPressed,
                ),
            ],
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            avatar,
            const SizedBox(height: 12),
            Text(user.name,
                style: theme.textTheme.headlineSmall,
                textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(user.email,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
                textAlign: TextAlign.center),
            if (onEditPressed != null) ...[
              const SizedBox(height: 16),
              CustomButton(
                text: 'Редагувати профіль',
                icon: const Icon(Icons.edit_outlined, size: 18),
                style: CustomButtonStyle.outline,
                onPressed: onEditPressed,
              ),
            ],
          ],
        );
      },
    );
  }
}
