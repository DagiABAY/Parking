import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../models/payment_model.dart';
import 'primary_button.dart';

/// Shows the confirm-exit confirmation bottom sheet.
/// Returns `true` if the attendant confirmed the exit, otherwise `null`/`false`.
Future<bool?> showConfirmExitBottomSheet(
  BuildContext context,
  PaymentModel payment,
) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => ConfirmExitBottomSheet(payment: payment),
  );
}

class ConfirmExitBottomSheet extends StatelessWidget {
  final PaymentModel payment;

  const ConfirmExitBottomSheet({super.key, required this.payment});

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
              color: AppColors.info.withOpacity(.12),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.exit_to_app_rounded,
              color: AppColors.info,
              size: 30,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Confirm Vehicle Exit?',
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailRow(
                  icon: Icons.directions_car_filled_rounded,
                  label: 'Vehicle',
                  value: payment.plateNumber,
                ),
                const SizedBox(height: 12),
                _DetailRow(
                  icon: Icons.local_parking_rounded,
                  label: 'Parking Lot',
                  value: payment.parkingLotName,
                ),
                const SizedBox(height: 12),
                _DetailRow(
                  icon: Icons.payments_outlined,
                  label: 'Amount Paid',
                  value: '${payment.amount.toStringAsFixed(2)} ETB',
                  valueColor: AppColors.success,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'This vehicle will be marked as exited from the parking lot.',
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
                  label: 'Confirm Exit',
                  icon: Icons.exit_to_app_rounded,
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

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const Spacer(),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
        ),
      ],
    );
  }
}
