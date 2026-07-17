import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// A shimmering placeholder box used while content loads.
///
/// Implemented as a moving gradient sweep (rather than a plain opacity
/// pulse) to read as a "premium" loading state similar to what apps like
/// LinkedIn, Stripe Dashboard, or Uber use — without pulling in an external
/// shimmer package.
class SkeletonBox extends StatefulWidget {
  final double height;
  final double? width;
  final BorderRadius borderRadius;

  const SkeletonBox({
    super.key,
    required this.height,
    this.width,
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
  });

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = AppColors.border.withOpacity(.7);
    final highlightColor = AppColors.border.withOpacity(.25);

    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) {
              final dx = _controller.value * 2 - 1;
              return LinearGradient(
                begin: Alignment(-1 + dx * 2, 0),
                end: Alignment(1 + dx * 2, 0),
                colors: [baseColor, highlightColor, baseColor],
                stops: const [0.35, 0.5, 0.65],
              ).createShader(bounds);
            },
            child: Container(
              height: widget.height,
              width: widget.width,
              color: baseColor,
            ),
          );
        },
      ),
    );
  }
}
