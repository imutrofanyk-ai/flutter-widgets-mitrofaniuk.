import 'package:flutter/material.dart';

/// Лічильник з анімаціями:
///  1. число "пульсує" (scale 1 -> 1.3 -> 1) при кожній зміні;
///  2. при досягненні [maxValue] колір плавно змінюється на зелений;
///  3. кнопки "пружинять" при натисканні;
///  4. прогрес-бар плавно доїжджає до нового значення.
///
/// Приклад:
/// ```dart
/// AnimatedCounter(
///   initialValue: 0,
///   maxValue: 10,
///   animationDuration: Duration(milliseconds: 300),
///   primaryColor: Colors.indigo,
///   onChanged: (v) => debugPrint('$v'),
/// )
/// ```
class AnimatedCounter extends StatefulWidget {
  final int initialValue;
  final int maxValue;
  final Duration animationDuration;
  final Color? primaryColor;
  final ValueChanged<int>? onChanged;

  const AnimatedCounter({
    super.key,
    this.initialValue = 0,
    this.maxValue = 100,
    this.animationDuration = const Duration(milliseconds: 300),
    this.primaryColor,
    this.onChanged,
  })  : assert(maxValue > 0),
        assert(initialValue >= 0 && initialValue <= maxValue);

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

// TickerProviderStateMixin (а не Single...), бо контролерів два.
class _AnimatedCounterState extends State<AnimatedCounter>
    with TickerProviderStateMixin {
  late int _value;

  // Контролер і анімація "пульсу" числа.
  late final AnimationController _controller;
  late final Animation<double> _animation;

  // Контролер плавного руху прогрес-бару.
  late final AnimationController _progressController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;

    _controller =
        AnimationController(vsync: this, duration: widget.animationDuration);
    _animation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.3).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.3, end: 1.0).chain(CurveTween(curve: Curves.easeIn)),
        weight: 50,
      ),
    ]).animate(_controller);

    _progressController =
        AnimationController(vsync: this, duration: widget.animationDuration * 2);
    _progressAnimation = AlwaysStoppedAnimation<double>(_fraction(_value));
  }

  double _fraction(int v) => v / widget.maxValue;

  void _changeBy(int delta) {
    final next = (_value + delta).clamp(0, widget.maxValue).toInt();
    if (next == _value) return;

    setState(() {
      // Прогрес їде від поточного положення до нового.
      _progressAnimation = Tween<double>(
        begin: _progressAnimation.value,
        end: _fraction(next),
      ).animate(CurvedAnimation(
        parent: _progressController,
        curve: Curves.easeInOut,
      ));
      _value = next;
    });
    _controller.forward(from: 0);
    _progressController.forward(from: 0);
    widget.onChanged?.call(next);
  }

  @override
  void dispose() {
    // Контролери обов'язково звільняємо, інакше буде витік пам'яті.
    _controller.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final base = widget.primaryColor ?? theme.colorScheme.primary;
    final atMax = _value == widget.maxValue;
    final target = atMax ? Colors.green.shade600 : base;

    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: target),
      duration: widget.animationDuration,
      builder: (context, color, _) {
        final c = color ?? target;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: _animation,
              child: Text(
                '$_value',
                key: const Key('counter_value'),
                style: theme.textTheme.displayLarge
                    ?.copyWith(color: c, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            AnimatedBuilder(
              animation: _progressAnimation,
              builder: (context, _) => LinearProgressIndicator(
                value: _progressAnimation.value,
                minHeight: 10,
                color: c,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(height: 8),
            Text('$_value / ${widget.maxValue}',
                style: theme.textTheme.bodyMedium),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _BounceButton(
                  key: const Key('counter_decrement'),
                  icon: Icons.remove,
                  tooltip: 'Зменшити',
                  onPressed: _value > 0 ? () => _changeBy(-1) : null,
                ),
                const SizedBox(width: 24),
                _BounceButton(
                  key: const Key('counter_increment'),
                  icon: Icons.add,
                  tooltip: 'Збільшити',
                  onPressed: atMax ? null : () => _changeBy(1),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Кругла кнопка, яка "стискається" під пальцем і пружинить назад.
class _BounceButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const _BounceButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  State<_BounceButton> createState() => _BounceButtonState();
}

class _BounceButtonState extends State<_BounceButton> {
  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? 0.85 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutBack,
        child: IconButton.filled(
          onPressed: widget.onPressed,
          tooltip: widget.tooltip,
          icon: Icon(widget.icon),
        ),
      ),
    );
  }
}
