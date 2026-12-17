import 'package:flutter/material.dart';

enum CustomButtonStyle { primary, secondary, danger, outline }

/// Кнопка з чотирма стилями та станом завантаження.
///
/// Приклад використання:
/// ```dart
/// CustomButton(
///   text: 'Зберегти',
///   icon: Icon(Icons.save),
///   style: CustomButtonStyle.primary,
///   isLoading: false,
///   onPressed: () => debugPrint('tap'),
/// )
/// ```
/// Якщо [onPressed] == null — кнопка вимкнена.
/// Якщо [isLoading] == true — замість тексту крутиться індикатор,
/// а натискання ігноруються.
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final CustomButtonStyle style;
  final Widget? icon;
  final bool isLoading;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.style = CustomButtonStyle.primary,
    this.icon,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    late final Color background;
    late final Color foreground;
    switch (style) {
      case CustomButtonStyle.primary:
        background = scheme.primary;
        foreground = scheme.onPrimary;
        break;
      case CustomButtonStyle.secondary:
        background = scheme.secondaryContainer;
        foreground = scheme.onSecondaryContainer;
        break;
      case CustomButtonStyle.danger:
        background = scheme.error;
        foreground = scheme.onError;
        break;
      case CustomButtonStyle.outline:
        background = Colors.transparent;
        foreground = scheme.primary;
        break;
    }

    final Widget content = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[icon!, const SizedBox(width: 8)],
              Flexible(child: Text(text, overflow: TextOverflow.ellipsis)),
            ],
          );

    // Під час завантаження підставляємо "порожній" обробник, щоб кнопка
    // зберегла свої кольори (а не стала сірою), але нічого не викликала.
    final VoidCallback? handler = isLoading ? () {} : onPressed;
    const minSize = Size(120, 44);

    if (style == CustomButtonStyle.outline) {
      return OutlinedButton(
        onPressed: handler,
        style: OutlinedButton.styleFrom(
          foregroundColor: foreground,
          minimumSize: minSize,
        ),
        child: content,
      );
    }

    return FilledButton(
      onPressed: handler,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        minimumSize: minSize,
      ),
      child: content,
    );
  }
}
