import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/payment_provider.dart';
import '../../routes/app_router.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/fade_slide_in.dart';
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
        child: SkeletonBox(
            height: 320, borderRadius: BorderRadius.all(Radius.circular(24))),
      );
    }

    if (provider.previewState == PaymentPreviewState.error) {
      return ErrorStateWidget(
        message:
            provider.errorMessage ?? 'Could not load your payment summary.',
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
          FadeSlideIn(child: _buildHeroCard(context, preview)),
          const SizedBox(height: 20),
          FadeSlideIn(
            delay: const Duration(milliseconds: 80),
            child: _buildSummaryCard(context, preview),
          ),
          const SizedBox(height: 20),
          Text(
            'You are about to complete your parking payment.',
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          if (provider.errorMessage != null &&
              provider.previewState != PaymentPreviewState.error) ...[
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
                  onPressed: provider.isPaying
                      ? null
                      : () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  label: 'Pay Now',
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

  Widget _buildHeroCard(BuildContext context, dynamic preview) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(28, 26, 28, 28),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(.28),
            blurRadius: 24,
            spreadRadius: -6,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'AMOUNT DUE',
            style: textTheme.labelSmall?.copyWith(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: preview.amount as double),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, value, _) => Text(
              '${value.toStringAsFixed(2)} ETB',
              style: textTheme.displayLarge?.copyWith(
                color: Colors.white,
                fontSize: 42,
                fontWeight: FontWeight.bold,
                letterSpacing: -.5,
              ),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.directions_car_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    preview.plateNumber,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  height: 16,
                  width: 1,
                  color: Colors.white24,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                ),
                const Icon(
                  Icons.local_parking_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    preview.parkingLotName,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, dynamic preview) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _SummaryRow(label: 'Parking lot', value: preview.parkingLotName),
          const SizedBox(height: 14),
          _SummaryRow(label: 'Vehicle', value: preview.plateNumber),
          const SizedBox(height: 14),
          _SummaryRow(
            label: 'Parking duration',
            value: preview.formattedDuration,
          ),
          const SizedBox(height: 14),
          _SummaryRow(
            label: 'Hourly rate',
            value: '${preview.hourlyRate.toStringAsFixed(0)} ETB/hr',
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
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700, color: AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}