import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'utils/app_state.dart';
import 'utils/constants.dart';
import 'utils/themes.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  /// Для тестів можна підставити свій стан і вимкнути затримку завантаження.
  final AppState? appState;
  final Duration productsLoadDelay;

  const MyApp({
    super.key,
    this.appState,
    this.productsLoadDelay = const Duration(milliseconds: 1200),
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    _state = widget.appState ?? (AppState()..currentUser = mockUser);
  }

  @override
  void dispose() {
    // Якщо стан створили не ми (його передали ззовні) — не наше діло його знищувати.
    if (widget.appState == null) _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'Mobile Widgets',
        debugShowCheckedModeBanner: false,
        theme: AppThemes.light,
        darkTheme: AppThemes.dark,
        home: HomeScreen(productsLoadDelay: widget.productsLoadDelay),
      ),
    );
  }
}
