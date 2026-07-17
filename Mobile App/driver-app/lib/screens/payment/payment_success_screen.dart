import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/payment_model.dart';
import '../../providers/payment_provider.dart';
import '../../routes/app_router.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/primary_button.dart';

class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key});

  String _formatPaidAt(DateTime? time) {
    if (time == null) return '—';
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '${time.day}/${time.month}/${time.year} · $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final payment = context.watch<PaymentProvider>().latestPayment;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            children: [
              const Spacer(),
              const _SuccessBadge(),
              const SizedBox(height: 28),
              FadeSlideIn(
                delay: const Duration(milliseconds: 350),
                child: Text(
                  'Payment Successful',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: 8),
              FadeSlideIn(
                delay: const Duration(milliseconds: 400),
                child: Text(
                  'Your parking payment has been completed.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 32),
              if (payment != null)
                FadeSlideIn(
                  delay: const Duration(milliseconds: 460),
                  child: _buildDetailsCard(context, payment),
                ),
              const Spacer(),
              PrimaryButton(
                label: 'Back to Home',
                onPressed: () {
                  context.read<PaymentProvider>().reset();
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailsCard(BuildContext context, Payment payment) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Amount paid',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 6),
          Text(
            '${payment.amount.toStringAsFixed(2)} ETB',
            style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  color: AppColors.success,
                  fontSize: 34,
                ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          _DetailRow(label: 'Payment method', value: payment.methodLabel),
          const SizedBox(height: 12),
          _DetailRow(label: 'Paid at', value: _formatPaidAt(payment.paidAt)),
          const SizedBox(height: 12),
          _DetailRow(
            label: 'Reference number',
            value: payment.id.length > 8 ? payment.id.substring(0, 8).toUpperCase() : payment.id,
          ),
        ],
      ),
    );
  }
}

class _SuccessBadge extends StatefulWidget {
  const _SuccessBadge();

  @override
  State<_SuccessBadge> createState() => _SuccessBadgeState();
}

class _SuccessBadgeState extends State<_SuccessBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..forward();

  late final Animation<double> _scale = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.65, curve: Curves.elasticOut),
  );

  late final Animation<double> _ringFade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.15, 1.0, curve: Curves.easeOut),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 120,
      width: 120,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              // One-shot ripple ring expanding outward as the badge lands.
              Opacity(
                opacity: (1 - _ringFade.value).clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: 0.8 + _ringFade.value * 0.6,
                  child: Container(
                    height: 96,
                    width: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.success.withOpacity(.4),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
              Transform.scale(
                scale: _scale.value,
                child: child,
              ),
            ],
          );
        },
        child: Container(
          height: 96,
          width: 96,
          decoration: BoxDecoration(
            color: AppColors.success.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              height: 68,
              width: 68,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded,
                  color: Colors.white, size: 36),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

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
