import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class SkeletonBox extends StatefulWidget {
  final double height;
  final double? width;
  final BorderRadius? borderRadius;

  const SkeletonBox({
    super.key,
    required this.height,
    this.width,
    this.borderRadius,
  });

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          height: widget.height,
          width: widget.width,
          decoration: BoxDecoration(
            color: Color.lerp(
              AppColors.divider,
              AppColors.border,
              _controller.value,
            ),
            borderRadius: widget.borderRadius ?? BorderRadius.circular(10),
          ),
        );
      },
    );
  }
}

class ParkingLotCardSkeleton extends StatelessWidget {
  const ParkingLotCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(height: 16, width: 160),
          const SizedBox(height: 10),
          const SkeletonBox(height: 12, width: 120),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: SkeletonBox(height: 36, borderRadius: BorderRadius.circular(10))),
              const SizedBox(width: 10),
              Expanded(child: SkeletonBox(height: 36, borderRadius: BorderRadius.circular(10))),
            ],
          ),
        ],
      ),
    );
  }
}
