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

    IconData _getIcon() {
      switch (status) {
        case ParkingSessionStatus.active:
          return Icons.bolt_rounded;
        case ParkingSessionStatus.completed:
          return Icons.check_circle_rounded;
        case ParkingSessionStatus.cancelled:
          return Icons.cancel_rounded;
        case ParkingSessionStatus.pending:
        case ParkingSessionStatus.approved:
        case ParkingSessionStatus.unknown:
        default:
          return Icons.schedule_rounded;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getIcon(), color: Colors.white, ),
          // const SizedBox(width: 6),
          Text(
            status.label,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
