import 'package:flutter/material.dart';

/// Wraps [child] so it shrinks slightly while pressed and springs back on
/// release, giving cards and buttons a tactile, physical feel.
///
/// Uses [Listener] rather than a tap gesture recognizer so it can sit
/// around a child that already handles its own tap (e.g. an [InkWell])
/// without the two competing for the same gesture.
class PressableScale extends StatefulWidget {
  final Widget child;
  final double scaleWhenPressed;

  const PressableScale({
    super.key,
    required this.child,
    this.scaleWhenPressed = 0.97,
  });

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.scaleWhenPressed : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
