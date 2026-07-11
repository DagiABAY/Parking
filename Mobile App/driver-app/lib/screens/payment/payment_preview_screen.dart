import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/payment_provider.dart';
import '../../routes/app_router.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/inline_error_banner.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/skeleton_loader.dart';

class PaymentPreviewScreen extends StatefulWidget {
  const PaymentPreviewScreen({super.key});

  @override
  State<PaymentPreviewScreen> createState() => _PaymentPreviewScreenState();
}

class _PaymentPreviewScreenState extends State<PaymentPreviewScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PaymentProvider>().loadPreview();
    });
  }

  Future<void> _handleConfirm() async {
    final paymentProvider = context.read<PaymentProvider>();
    final success = await paymentProvider.confirmPayment();
    if (!mounted || !success) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.paymentSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = context.watch<PaymentProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Payment Summary')),
      body: SafeArea(
        top: false,
        child: _buildBody(paymentProvider),
      ),
    );
  }

  Widget _buildBody(PaymentProvider provider) {
    if (provider.isLoadingPreview) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: SkeletonBox(height: 320, borderRadius: BorderRadius.all(Radius.circular(24))),
      );
    }

    if (provider.previewState == PaymentPreviewState.error) {
      return ErrorStateWidget(
        message: provider.errorMessage ?? 'Could not load your payment summary.',
        onRetry: () => provider.loadPreview(),
      );
    }

    final preview = provider.preview;
    if (preview == null) {
      return const Center(child: Text('No payment information available.'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Text(
                  'Total amount',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${preview.amount.toStringAsFixed(2)} ETB',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        color: Colors.white,
                        fontSize: 40,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              children: [
                _SummaryRow(label: 'Parking lot', value: preview.parkingLotName),
                const SizedBox(height: 14),
                _SummaryRow(label: 'Vehicle', value: preview.plateNumber),
                const SizedBox(height: 14),
                _SummaryRow(label: 'Parking duration', value: preview.formattedDuration),
                const SizedBox(height: 14),
                _SummaryRow(
                  label: 'Hourly rate',
                  value: '${preview.hourlyRate.toStringAsFixed(0)} ETB/hr',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'You are about to complete your parking payment.',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          if (provider.errorMessage != null && provider.previewState != PaymentPreviewState.error) ...[
            const SizedBox(height: 16),
            InlineErrorBanner(message: provider.errorMessage!),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'Cancel',
                  outlined: true,
                  onPressed: provider.isPaying ? null : () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  label: 'Confirm Payment',
                  isLoading: provider.isPaying,
                  onPressed: _handleConfirm,
                ),
              ),
            ],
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
              .bodyMedium
              ?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
      ],
    );
  }
}
