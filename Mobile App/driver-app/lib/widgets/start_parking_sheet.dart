import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/validators.dart';
import '../models/parking_lot_model.dart';
import '../providers/session_provider.dart';
import '../routes/app_router.dart';
import 'inline_error_banner.dart';
import 'primary_button.dart';

Future<void> showStartParkingSheet(BuildContext context, ParkingLot lot) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => StartParkingSheet(lot: lot),
  );
}

class StartParkingSheet extends StatefulWidget {
  final ParkingLot lot;

  const StartParkingSheet({super.key, required this.lot});

  @override
  State<StartParkingSheet> createState() => _StartParkingSheetState();
}

class _StartParkingSheetState extends State<StartParkingSheet> {
  final _formKey = GlobalKey<FormState>();
  final _plateController = TextEditingController();

  @override
  void dispose() {
    _plateController.dispose();
    super.dispose();
  }

  Future<void> _handleConfirm() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final sessionProvider = context.read<SessionProvider>();
    final success = await sessionProvider.createSession(
      parkingLotId: widget.lot.id,
      plateNumber: _plateController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      Navigator.of(context).pushNamed(AppRoutes.activeSession);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessionProvider = context.watch<SessionProvider>();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 4,
                  width: 40,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text('Confirm parking request', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(
                'You are about to request a parking session.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 20),
              _buildSummaryCard(context),
              const SizedBox(height: 20),
              Text(
                'Vehicle plate number',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _plateController,
                textCapitalization: TextCapitalization.characters,
                validator: Validators.required,
                decoration: const InputDecoration(
                  hintText: 'AAB-123243',
                  prefixIcon: Icon(Icons.directions_car_outlined, color: AppColors.textSecondary),
                ),
              ),
              if (sessionProvider.errorMessage != null) ...[
                const SizedBox(height: 16),
                InlineErrorBanner(message: sessionProvider.errorMessage!),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'Cancel',
                      outlined: true,
                      isLoading: false,
                      onPressed: sessionProvider.isCreating
                          ? null
                          : () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Start Parking',
                      isLoading: sessionProvider.isCreating,
                      onPressed: _handleConfirm,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _SummaryRow(label: 'Parking lot', value: widget.lot.name),
          const SizedBox(height: 10),
          _SummaryRow(
            label: 'Hourly rate',
            value: '${widget.lot.hourlyRate.toStringAsFixed(0)} ETB/hr',
          ),
          const SizedBox(height: 10),
          _SummaryRow(
            label: 'Available spaces',
            value: '${widget.lot.availableSpaces}',
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
      ],
    );
  }
}
