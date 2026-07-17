import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/attendant_session_model.dart';
import '../../providers/pending_requests_provider.dart';
import '../../widgets/approve_request_bottom_sheet.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_view.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/pending_request_card.dart';
import '../../widgets/reject_request_bottom_sheet.dart';
import '../../widgets/skeleton_box.dart';
import 'session_detail_screen.dart';

/// Standalone entry point (e.g. pushed from a Home quick action).
/// Wraps [PendingRequestsView] with its own AppBar.
class PendingRequestsScreen extends StatelessWidget {
  const PendingRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Pending Requests'),
            Text(
              'Review requests before allowing vehicles to enter',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        toolbarHeight: 72,
      ),
      body: const PendingRequestsView(),
    );
  }
}

/// The body-only content for the pending requests feature: search bar +
/// list of pending request cards. Reused both by [PendingRequestsScreen]
/// (standalone push) and embedded as a tab inside [SessionsScreen].
class PendingRequestsView extends StatefulWidget {
  const PendingRequestsView({super.key});

  @override
  State<PendingRequestsView> createState() => _PendingRequestsViewState();
}

class _PendingRequestsViewState extends State<PendingRequestsView>
    with AutomaticKeepAliveClientMixin {
  final _searchController = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PendingRequestsProvider>().loadPendingRequests();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleApprove(
    BuildContext context,
    AttendantSessionModel request,
  ) async {
    final provider = context.read<PendingRequestsProvider>();
    final confirmed = await showApproveRequestBottomSheet(context, request);
    if (confirmed != true) return;
    if (!context.mounted) return;

    try {
      await provider.approveRequest(request.id);
      if (!context.mounted) return;
      _showSnackBar(
        context,
        'Parking request approved successfully.',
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

  Future<void> _handleReject(
    BuildContext context,
    AttendantSessionModel request,
  ) async {
    final provider = context.read<PendingRequestsProvider>();
    final confirmed = await showRejectRequestBottomSheet(context, request);
    if (confirmed != true) return;
    if (!context.mounted) return;

    try {
      await provider.rejectRequest(request.id);
      if (!context.mounted) return;
      _showSnackBar(
        context,
        'Parking request rejected.',
        icon: Icons.cancel_rounded,
        color: AppColors.error,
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
    final provider = context.watch<PendingRequestsProvider>();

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

  Widget _buildBody(PendingRequestsProvider provider) {
    final isInitialLoad = provider.state == PendingRequestsState.loading;
    final isInitialError = provider.state == PendingRequestsState.error;

    if (isInitialLoad) {
      return _buildSkeleton();
    }

    if (isInitialError) {
      return ErrorView(
        message: provider.errorMessage ?? 'Could not load pending requests.',
        onRetry: () => provider.loadPendingRequests(),
      );
    }

    final requests = provider.requests;

    if (requests.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => provider.refresh(),
        color: AppColors.primary,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * .55,
              child: const EmptyStateWidget(
                icon: Icons.pending_actions_outlined,
                title: 'All Caught Up',
                description:
                    'There are currently no parking requests waiting for approval.',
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
        itemCount: requests.length,
        separatorBuilder: (_, __) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final request = requests[index];
          return FadeSlideIn(
            index: index,
            baseDelay: const Duration(milliseconds: 30),
            child: PendingRequestCard(
              key: ValueKey(request.id),
              request: request,
              isProcessing: provider.isProcessing(request.id),
              onApprove: () => _handleApprove(context, request),
              onReject: () => _handleReject(context, request),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SessionDetailScreen(session: request),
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
