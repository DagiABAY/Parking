import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../models/attendant_session_model.dart';
import 'primary_button.dart';

/// Shows the reject confirmation bottom sheet.
/// Returns `true` if the attendant confirmed the rejection, otherwise `null`/`false`.
Future<bool?> showRejectRequestBottomSheet(
  BuildContext context,
  AttendantSessionModel request,
) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => RejectRequestBottomSheet(request: request),
  );
}

class RejectRequestBottomSheet extends StatelessWidget {
  final AttendantSessionModel request;

  const RejectRequestBottomSheet({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        24,
        12,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              height: 4,
              width: 44,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.cancel_outlined,
              color: AppColors.error,
              size: 30,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Reject Parking Request?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.directions_car_filled_rounded,
                    size: 18, color: AppColors.textSecondary),
                const SizedBox(width: 10),
                Text('Vehicle', style: Theme.of(context).textTheme.bodySmall),
                const Spacer(),
                Text(
                  request.plateNumber,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'This parking request will be rejected and the vehicle will not be allowed to enter.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Cancel',
                  outlined: true,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  label: 'Reject',
                  icon: Icons.close_rounded,
                  color: AppColors.error,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
