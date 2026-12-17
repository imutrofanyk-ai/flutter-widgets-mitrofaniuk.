import 'package:flutter/material.dart';

import '../utils/constants.dart';
import '../widgets/animated_counter.dart';
import '../widgets/custom_button.dart';
import '../widgets/profile_widget.dart';

/// Вітрина всіх віджетів (аналог Storybook) з інтерактивними контролами.
///
/// Приклади коду (дублюють коментарі в самих віджетах):
///
/// CustomButton(text: 'Зберегти', style: CustomButtonStyle.primary, onPressed: () {})
/// CustomButton(text: 'Видалити', style: CustomButtonStyle.danger, isLoading: true)
/// ProfileWidget(user: mockUser, isCompact: true, onEditPressed: () {})
/// AnimatedCounter(maxValue: 10, primaryColor: Colors.indigo)
class ShowcaseScreen extends StatefulWidget {
  const ShowcaseScreen({super.key});

  @override
  State<ShowcaseScreen> createState() => _ShowcaseScreenState();
}

class _ShowcaseScreenState extends State<ShowcaseScreen> {
  // Стан інтерактивних контролів.
  CustomButtonStyle _style = CustomButtonStyle.primary;
  bool _loading = false;
  bool _enabled = true;
  bool _compact = false;
  bool _withIcon = true;
  String _text = 'Натисни мене';
  int _taps = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget section(String title, List<Widget> children) => Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        );

    return ListView(
      padding: const EdgeInsets.all(AppSizes.padding),
      children: [
        section('CustomButton — усі варіанти', [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final s in CustomButtonStyle.values)
                CustomButton(text: s.name, style: s, onPressed: () {}),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: const [
              CustomButton(text: 'Завантаження', isLoading: true),
              CustomButton(text: 'Вимкнена'),
              CustomButton(
                text: 'З іконкою',
                icon: Icon(Icons.send, size: 18),
                style: CustomButtonStyle.secondary,
                onPressed: null,
              ),
            ],
          ),
        ]),
        section('CustomButton — інтерактивно', [
          TextFormField(
            initialValue: _text,
            decoration: const InputDecoration(labelText: 'Текст кнопки'),
            onChanged: (v) => setState(() => _text = v),
          ),
          const SizedBox(height: 8),
          DropdownButton<CustomButtonStyle>(
            value: _style,
            isExpanded: true,
            items: [
              for (final s in CustomButtonStyle.values)
                DropdownMenuItem(value: s, child: Text('Стиль: ${s.name}')),
            ],
            onChanged: (v) => setState(() => _style = v ?? _style),
          ),
          SwitchListTile(
            title: const Text('isLoading'),
            value: _loading,
            onChanged: (v) => setState(() => _loading = v),
          ),
          SwitchListTile(
            title: const Text('Увімкнена (onPressed != null)'),
            value: _enabled,
            onChanged: (v) => setState(() => _enabled = v),
          ),
          SwitchListTile(
            title: const Text('З іконкою'),
            value: _withIcon,
            onChanged: (v) => setState(() => _withIcon = v),
          ),
          const SizedBox(height: 8),
          Center(
            child: CustomButton(
              text: _text.isEmpty ? '—' : _text,
              style: _style,
              isLoading: _loading,
              icon: _withIcon ? const Icon(Icons.touch_app, size: 18) : null,
              onPressed: _enabled ? () => setState(() => _taps++) : null,
            ),
          ),
          const SizedBox(height: 8),
          Center(child: Text('Натискань: $_taps')),
        ]),
        section('ProfileWidget', [
          SwitchListTile(
            title: const Text('isCompact'),
            value: _compact,
            onChanged: (v) => setState(() => _compact = v),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.padding),
              child: ProfileWidget(
                user: mockUser,
                isCompact: _compact,
                onEditPressed: () => ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Edit tap'))),
              ),
            ),
          ),
        ]),
        section('AnimatedCounter', [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(AppSizes.padding),
              child: AnimatedCounter(maxValue: 10),
            ),
          ),
        ]),
      ],
    );
  }
}
