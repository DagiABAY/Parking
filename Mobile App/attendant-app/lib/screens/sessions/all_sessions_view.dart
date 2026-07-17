import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/sessions_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_view.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/session_history_card.dart';
import '../../widgets/skeleton_box.dart';
import 'session_detail_screen.dart';

/// Body-only content showing the attendant's full session history, with
/// local search and status filtering. Embedded as a tab inside
/// [SessionsScreen].
class AllSessionsView extends StatefulWidget {
  const AllSessionsView({super.key});

  @override
  State<AllSessionsView> createState() => _AllSessionsViewState();
}

class _AllSessionsViewState extends State<AllSessionsView>
    with AutomaticKeepAliveClientMixin {
  final _searchController = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SessionsProvider>().loadSessions();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final provider = context.watch<SessionsProvider>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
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
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: SessionStatusFilter.values.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final filter = SessionStatusFilter.values[index];
              final isSelected = provider.statusFilter == filter;
              final count = provider.countFor(filter);
              return ChoiceChip(
                label: Text(
                  count > 0 ? '${filter.label} ($count)' : filter.label,
                ),
                selected: isSelected,
                onSelected: (_) => provider.setStatusFilter(filter),
                selectedColor: AppColors.primaryLight,
                showCheckmark: false,
                labelStyle: TextStyle(
                  color: isSelected ? AppColors.primary : AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                ),
                backgroundColor: AppColors.surface,
                side: BorderSide(
                  color: isSelected ? AppColors.primary : AppColors.border,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(child: _buildBody(provider)),
      ],
    );
  }

  Widget _buildBody(SessionsProvider provider) {
    final isInitialLoad = provider.state == SessionsState.loading;
    final isInitialError = provider.state == SessionsState.error;

    if (isInitialLoad) {
      return _buildSkeleton();
    }

    if (isInitialError) {
      return ErrorView(
        message: provider.errorMessage ?? 'Could not load sessions.',
        onRetry: () => provider.loadSessions(),
      );
    }

    final sessions = provider.sessions;

    if (sessions.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => provider.refresh(),
        color: AppColors.primary,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height * .5,
              child: const EmptyStateWidget(
                icon: Icons.receipt_long_outlined,
                title: 'No Sessions Found',
                description:
                    'There are no parking sessions matching your search or filter.',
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
        itemCount: sessions.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) => FadeSlideIn(
          index: index,
          baseDelay: const Duration(milliseconds: 25),
          child: SessionHistoryCard(
            session: sessions[index],
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => SessionDetailScreen(session: sessions[index]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => SkeletonBox(
        height: 128,
        borderRadius: BorderRadius.circular(18),
      ),
    );
  }
}
