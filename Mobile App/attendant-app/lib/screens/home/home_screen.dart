import 'package:flutter/material.dart';
import 'package:parking_attendant_app/screens/exit/paid_sessions.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/dashboard_model.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/error_view.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/quick_action_card.dart';
import '../../widgets/skeleton_box.dart';
import '../../widgets/stat_card.dart';
import '../profile/profile_screen.dart';
import '../sessions/pending_requests_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().loadDashboard();
    });
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _greeting(),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Text(
              provider.dashboard?.attendantName ?? 'Attendant',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            tooltip: 'Notifications',
            onPressed: null,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(DashboardProvider provider) {
    final isInitialLoad =
        provider.state == DashboardState.loading && provider.dashboard == null;
    final isInitialError =
        provider.state == DashboardState.error && provider.dashboard == null;

    if (isInitialLoad) {
      return _buildSkeleton();
    }

    if (isInitialError) {
      return ErrorView(
        message: provider.errorMessage ?? 'Could not load your dashboard.',
        onRetry: () => provider.loadDashboard(),
      );
    }

    final dashboard = provider.dashboard;
    if (dashboard == null) {
      return const Center(child: Text('No dashboard data available.'));
    }

    return RefreshIndicator(
      onRefresh: () => provider.refresh(),
      color: AppColors.primary,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          FadeSlideIn(index: 0, child: _buildGreetingCard(dashboard)),
          const SizedBox(height: 24),
          FadeSlideIn(
            index: 1,
            child:
                Text('Overview', style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(height: 12),
          FadeSlideIn(index: 1, child: _buildStatsGrid(dashboard)),
          const SizedBox(height: 28),
          FadeSlideIn(
            index: 2,
            child: Text('Quick Actions',
                style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(height: 12),
          _buildQuickActions(context, provider, dashboard),
        ],
      ),
    );
  }

  Widget _buildGreetingCard(DashboardModel dashboard) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: AppColors.brandGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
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
      child: Stack(
        children: [
          Positioned(
            right: -24,
            top: -30,
            child: Icon(
              Icons.local_parking_rounded,
              color: Colors.white.withOpacity(.08),
              size: 130,
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dashboard.attendantName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.local_parking_rounded,
                            color: Colors.white70, size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            dashboard.parkingLotName,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            color: Colors.white70, size: 16),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            dashboard.parkingLotLocation,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                height: 56,
                width: 56,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.local_parking_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(DashboardModel dashboard) {
    final stats = [
      _StatData(
        icon: Icons.directions_car_filled_rounded,
        value: dashboard.activeSessions.toString(),
        label: 'Active Sessions',
        color: AppColors.primary,
      ),
      _StatData(
        icon: Icons.pending_actions_rounded,
        value: dashboard.pendingApprovals.toString(),
        label: 'Pending Approvals',
        color: AppColors.warning,
      ),
      _StatData(
        icon: Icons.logout_rounded,
        value: dashboard.pendingExitConfirmations.toString(),
        label: 'Waiting Exits',
        color: AppColors.secondary,
      ),
      _StatData(
        icon: Icons.task_alt_rounded,
        value: dashboard.todayCompleted.toString(),
        label: 'Completed Today',
        color: AppColors.success,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: stats.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
        childAspectRatio: 1.35,
      ),
      itemBuilder: (context, index) {
        final s = stats[index];
        return StatCard(icon: s.icon, value: s.value, label: s.label, color: s.color);
      },
    );
  }

  Widget _buildQuickActions(
    BuildContext context,
    DashboardProvider provider,
    DashboardModel dashboard,
  ) {
    final actions = [
      QuickActionCard(
        icon: Icons.check_circle_outline_rounded,
        title: 'Approve Parking Sessions',
        description: 'Review and approve pending entries',
        color: AppColors.primary,
        badgeCount: dashboard.pendingApprovals,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PendingRequestsScreen()),
        ),
      ),
      QuickActionCard(
        icon: Icons.exit_to_app_rounded,
        title: 'Confirm Vehicle Exit',
        description: 'Confirm vehicles leaving the lot',
        color: AppColors.secondary,
        badgeCount: dashboard.pendingExitConfirmations,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const PaidSessionsScreen()),
        ),
      ),
      QuickActionCard(
        icon: Icons.refresh_rounded,
        title: 'Refresh Dashboard',
        description: 'Reload the latest statistics',
        color: AppColors.success,
        onTap: () => provider.refresh(),
      ),
      QuickActionCard(
        icon: Icons.person_outline_rounded,
        title: 'Profile',
        description: 'View your attendant profile',
        color: AppColors.warning,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ProfileScreen()),
        ),
      ),
    ];

    return Column(
      children: [
        for (var i = 0; i < actions.length; i++) ...[
          FadeSlideIn(index: i + 2, child: actions[i]),
          if (i != actions.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _buildSkeleton() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(height: 150, borderRadius: BorderRadius.circular(24)),
          const SizedBox(height: 24),
          SkeletonBox(height: 18, width: 120, borderRadius: BorderRadius.circular(6)),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 1.15,
            children: List.generate(
              4,
              (_) => SkeletonBox(
                height: 100,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          const SizedBox(height: 28),
          SkeletonBox(height: 18, width: 140, borderRadius: BorderRadius.circular(6)),
          const SizedBox(height: 12),
          ...List.generate(
            4,
            (_) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SkeletonBox(
                height: 78,
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatData {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatData({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });
}
