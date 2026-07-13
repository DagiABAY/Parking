import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/parking_history_model.dart';

class ParkingHistoryDetailsScreen extends StatelessWidget {
  final ParkingHistory entry;

  const ParkingHistoryDetailsScreen({super.key, required this.entry});

  String _formatDateTime(DateTime? time) {
    if (time == null) return '—';

    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final hour =
        time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);

    final minute = time.minute.toString().padLeft(2, '0');

    final period = time.hour >= 12 ? 'PM' : 'AM';

    return '${time.day} ${months[time.month]} ${time.year}\n$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Receipt')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildReceiptCard(context),
              const SizedBox(height: 20),
              _buildSessionIdCard(context),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  "Thank you for using our parking service.",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReceiptCard(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 24,
            spreadRadius: -4,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            child: Column(
              children: [
                Container(
                  height: 70,
                  width: 70,
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: Colors.green.shade700,
                    size: 38,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Payment Successful',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                const SizedBox(height: 16),
                Text(
                  entry.parkingLotName,
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  entry.parkingLotLocation,
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                // const SizedBox(height: 16),
                // SessionStatusChip(
                //     status: ParkingSessionStatusX.fromString(entry.status)),
                const SizedBox(height: 20),
                Text(
                  'Total paid',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  '${entry.calculatedFee.toStringAsFixed(2)} ETB',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: AppColors.primary,
                        fontSize: 42,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -.5,
                      ),
                ),
              ],
            ),
          ),
          const _DashedDivider(),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _ReceiptRow(label: 'Vehicle plate', value: entry.plateNumber),
                const SizedBox(height: 14),
                _ReceiptRow(
                    label: 'Entry time',
                    value: _formatDateTime(entry.entryTime)),
                const SizedBox(height: 14),
                _ReceiptRow(
                    label: 'Exit time', value: _formatDateTime(entry.exitTime)),
                const SizedBox(height: 14),
                _ReceiptRow(
                    label: 'Parking duration', value: entry.formattedDuration),
                const SizedBox(height: 14),
                _ReceiptRow(
                  label: 'Hourly rate',
                  value: '${entry.hourlyRate.toStringAsFixed(0)} ETB/hr',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionIdCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.confirmation_number_outlined,
              size: 18, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text('Session ID',
                style: Theme.of(context).textTheme.bodySmall),
          ),
          Text(
            entry.id,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;

  const _ReceiptRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
      ],
    );
  }
}

class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final dashCount = (constraints.maxWidth / 10).floor();
          return Row(
            children: List.generate(dashCount, (index) {
              return Expanded(
                child: Container(
                  color: index.isEven ? AppColors.border : Colors.transparent,
                  height: 1,
                ),
              );
            }),
          );
        },
      ),
    );
  }
}
