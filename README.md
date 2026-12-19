# mobile_widgets_app

Практична робота 5 «Розробка віджетів у Flutter» (Програмування для мобільних платформ).
Демонстраційний застосунок із власними віджетами, анімаціями та керуванням станом через `ChangeNotifier`.

## Запуск

```bash
flutter pub get
flutter run            # на пристрої/емуляторі
flutter run -d chrome  # у браузері
flutter test           # тести
flutter analyze
```

Потрібно: Flutter 3.16+, Dart 3.0+.

## Реалізовані віджети

| Віджет | Тип | Опис |
|---|---|---|
| `CustomButton` | Stateless | 4 стилі (primary, secondary, danger, outline), іконка, стан завантаження |
| `ProfileWidget` | Stateless | аватар з ініціалами, ім'я, email; компактний і розгорнутий режими, адаптація до ширини |
| `AnimatedCounter` | Stateful | пульс числа, перехід кольору на максимумі, «пружинні» кнопки, плавний прогрес-бар |
| `ProductCard` | Stateful | свайп вправо = обране, анімація натискання, zoom зображення, shimmer під час завантаження |

## Структура

```
lib/
  main.dart
  models/   user.dart, product.dart
  utils/    app_state.dart, constants.dart, themes.dart
  widgets/  custom_button.dart, profile_widget.dart, animated_counter.dart, product_card.dart
  screens/  home_screen.dart, products_screen.dart, profile_screen.dart, showcase_screen.dart
test/       unit-, widget- та інтеграційні тести
```

## Керування станом

`AppState extends ChangeNotifier` — єдине джерело правди (обране, кошик, поточний користувач).
`AppScope` (`InheritedNotifier`) передає його по дереву; віджети, що викликали `AppScope.of(context)`, перебудовуються автоматично.

## Скріншоти

| Головна | Товари |
|---|---|
| ![Головна](docs/screenshots/home.png) | ![Товари](docs/screenshots/products.png) |

| Профіль | Віджети |
|---|---|
| ![Профіль](docs/screenshots/profile.png) | ![Віджети](docs/screenshots/showcase.png) |

Лічильник (AnimatedCounter) на максимумі:

![Лічильник](docs/screenshots/counter.png)

## Посилання
- Live demo: https://imutrofanyk-ai.github.io/flutter-widgets-web/

- Дизайн-система (Figma): _додати_
- Відео-демо: _додати_
- Архітектура (діаграми): [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)

## Покриття тестами

Команда: `flutter test --coverage`

- Тестів: 27 (unit, widget та інтеграційні сценарії), усі проходять
- Покриття рядків: **81,5 %** (409 з 502)
- Сирий звіт генерується у `coverage/lcov.info`
