import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// Primary call-to-action button used across the app.
///
/// Adds a gentle press-down scale animation (a small but proven touch that
/// makes buttons feel physically responsive) and an optional gradient fill
/// for the most important actions, while keeping the original constructor
/// signature so every existing call site keeps working unchanged.
class PrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool outlined;
  final IconData? icon;
  final bool gradient;
  final Color? color;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.outlined = false,
    this.icon,
    this.gradient = false,
    this.color,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 120),
    lowerBound: 0,
    upperBound: 0.045,
  );

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(_) {
    if (_enabled) _controller.forward();
  }

  void _onTapEnd(_) {
    if (_enabled) _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? AppColors.primary;

    final content = widget.isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: widget.outlined ? color : Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, size: 19),
                const SizedBox(width: 8),
              ],
              Text(widget.label),
            ],
          );

    Widget button;
    if (widget.outlined) {
      button = OutlinedButton(
        onPressed: widget.isLoading ? null : widget.onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color.withOpacity(.5), width: 1.4),
        ),
        child: content,
      );
    } else if (widget.gradient) {
      button = Opacity(
        opacity: _enabled ? 1 : .5,
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, Color.lerp(color, Colors.black, .28)!],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: _enabled
                ? [
                    BoxShadow(
                      color: color.withOpacity(.35),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: widget.isLoading ? null : widget.onPressed,
              child: Center(
                child: DefaultTextStyle(
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  child: IconTheme(
                    data: const IconThemeData(color: Colors.white),
                    child: content,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      button = ElevatedButton(
        onPressed: widget.isLoading ? null : widget.onPressed,
        style: ElevatedButton.styleFrom(backgroundColor: color),
        child: content,
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => Transform.scale(
        scale: 1 - _controller.value,
        child: child,
      ),
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapEnd,
        onTapCancel: () => _onTapEnd(null),
        behavior: HitTestBehavior.opaque,
        child: button,
      ),
    );
  }
}
