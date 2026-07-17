import 'package:flutter/material.dart';

/// Animates a number counting up from 0 (or its previous value) to
/// [value] whenever it changes, giving stat cards a "live dashboard" feel
/// instead of a static number appearing.
class AnimatedCounter extends StatelessWidget {
  final int value;
  final TextStyle? style;
  final Duration duration;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.style,
    this.duration = const Duration(milliseconds: 700),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, child) {
        return Text(animatedValue.round().toString(), style: style);
      },
    );
  }
}
