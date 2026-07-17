import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/payment_model.dart';
import '../../providers/confirm_exit_provider.dart';
import '../../widgets/confirm_exit_bottom_sheet.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_view.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/payment_card.dart';
import '../../widgets/skeleton_box.dart';
import 'payment_detail_screen.dart';

/// Standalone entry point (e.g. pushed from a Home quick action).
/// Wraps [PaidSessionsView] with its own AppBar.
class PaidSessionsScreen extends StatelessWidget {
  const PaidSessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Paid Sessions'),
            Text(
              'Confirm vehicle exit once it leaves the lot',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        toolbarHeight: 72,
      ),
      body: const PaidSessionsView(),
    );
  }
}

/// The body-only content for the confirm-exit feature: search bar + list
/// of paid session cards. Reused both by [PaidSessionsScreen] (standalone
/// push) and embedded as a tab elsewhere if needed.
class PaidSessionsView extends StatefulWidget {
  const PaidSessionsView({super.key});

  @override
  State<PaidSessionsView> createState() => _PaidSessionsView();
}

class _PaidSessionsView extends State<PaidSessionsView>
    with AutomaticKeepAliveClientMixin {
  final _searchController = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ConfirmExitProvider>().loadPayments();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleConfirmExit(PaymentModel payment) async {
    final provider = context.read<ConfirmExitProvider>();
    final confirmed = await showConfirmExitBottomSheet(context, payment);
    if (confirmed != true) return;
    if (!context.mounted) return;

    try {
      await provider.confirmExit(payment.paymentId);
      if (!context.mounted) return;
      _showSnackBar(
        context,
        'Vehicle exit confirmed successfully.',
        icon: Icons.check_circle_rounded,
        color: AppColors.success,
      );
    } catch (e) {
      if (!context.mounted) return;
      _showSnackBar(
        context,
        e.toString().replaceFirst('Exception: ', ''),
        icon: Icons.error_outline_rounded,
        color: AppColors.error,
      );
    }
  }

  void _showSnackBar(
    BuildContext context,
    String message, {
    required IconData icon,
    required Color color,
  }) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final provider = context.watch<ConfirmExitProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: TextField(
            controller: _searchController,
            onChanged: (value) => provider.search(value),
            decoration: InputDecoration(
              hintText: 'Search by plate number or lot name',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _searchController.clear();
                        provider.search('');
                      },
                    )
                  : null,
            ),
          ),
        ),
        Expanded(child: _buildBody(provider)),
      ],
    );
  }

  Widget _buildBody(ConfirmExitProvider provider) {
    final isInitialLoad = provider.state == ConfirmExitState.loading;
    final isInitialError = provider.state == ConfirmExitState.error;

    if (isInitialLoad) {
      return _buildSkeleton();
    }

    if (isInitialError) {
      return ErrorView(
        message: provider.errorMessage ?? 'Could not load paid sessions.',
        onRetry: () => provider.loadPayments(),
      );
    }

    final payments = provider.payments;

    if (payments.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => provider.refresh(),
        color: AppColors.primary,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * .55,
              child: const EmptyStateWidget(
                icon: Icons.exit_to_app_outlined,
                title: 'No Paid Sessions',
                description:
                    'There are currently no vehicles waiting to exit.',
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.refresh(),
      color: AppColors.primary,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: payments.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final payment = payments[index];
          return FadeSlideIn(
            index: index,
            baseDelay: const Duration(milliseconds: 30),
            child: PaymentCard(
              key: ValueKey(payment.paymentId),
              payment: payment,
              isProcessing: provider.isProcessing(payment.paymentId),
              onConfirmExit: () => _handleConfirmExit(payment),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PaymentDetailScreen(payment: payment),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 5,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, __) => SkeletonBox(
        height: 168,
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}
