import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../models/parking_session_model.dart';

class SessionStatusChip extends StatelessWidget {
  final ParkingSessionStatus status;

  const SessionStatusChip({super.key, required this.status});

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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: _color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: _color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
