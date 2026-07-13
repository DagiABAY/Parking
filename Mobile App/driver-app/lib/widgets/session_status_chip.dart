import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../models/parking_session_model.dart';

class SessionStatusChip extends StatelessWidget {
  final ParkingSessionStatus status;
  final Color? backgroundColor;
  final Color? textColor;

  const SessionStatusChip({
    super.key,
    required this.status,
    this.backgroundColor,
    this.textColor,
  });

  Color get _color {
    switch (status) {
      case ParkingSessionStatus.pending:
        return AppColors.warning;
      case ParkingSessionStatus.approved:
        return AppColors.primary;
      case ParkingSessionStatus.active:
        return AppColors.success;
      case ParkingSessionStatus.completed:
        return AppColors.textSecondary;
      case ParkingSessionStatus.cancelled:
        return AppColors.error;
      case ParkingSessionStatus.unknown:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? _color.withValues(alpha: 0.12);
    final txtColor = textColor ?? _color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: txtColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: txtColor, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
