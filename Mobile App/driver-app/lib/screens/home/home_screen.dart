import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/parking_lot_model.dart';
import '../../models/parking_session_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/parking_provider.dart';
import '../../providers/session_provider.dart';
import '../../routes/app_router.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/parking_lot_card.dart';
import '../../widgets/session_status_chip.dart';
import '../../widgets/skeleton_loader.dart';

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
      context.read<ParkingProvider>().loadParkingLots();
      context.read<SessionProvider>().loadCurrentSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final parkingProvider = context.watch<ParkingProvider>();
    final sessionProvider = context.watch<SessionProvider>();
    final driverName = authProvider.currentUser?.fullName;
    final greetingName = (driverName == null || driverName.isEmpty) ? 'Driver' : driverName;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => Future.wait([
            context.read<ParkingProvider>().refresh(),
            context.read<SessionProvider>().refresh(),
          ]),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, $greetingName',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Where are you parking today?',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.parkingHistory),
                    child: Container(
                      height: 46,
                      width: 46,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(
                        Icons.receipt_long_outlined,
                        color: AppColors.textPrimary,
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () async {
                      await context.read<AuthProvider>().logout();
                      if (context.mounted) {
                        Navigator.of(context)
                            .pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
                      }
                    },
                    child: Container(
                      height: 46,
                      width: 46,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(
                        Icons.logout_rounded,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _ActiveSessionCard(
                isLoading: sessionProvider.isLoading,
                session: sessionProvider.currentSession,
                onBrowse: () => Navigator.of(context).pushNamed(AppRoutes.parkingLots),
                onViewSession: () => Navigator.of(context).pushNamed(AppRoutes.activeSession),
              ),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Nearby Parking Lots', style: Theme.of(context).textTheme.titleMedium),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pushNamed(AppRoutes.parkingLots),
                    child: Text(
                      'View all',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _buildNearbySection(parkingProvider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNearbySection(ParkingProvider provider) {
    if (provider.isLoading) {
      return const Column(
        children: [
          ParkingLotCardSkeleton(),
          SizedBox(height: 12),
          ParkingLotCardSkeleton(),
        ],
      );
    }

    if (provider.hasError) {
      return ErrorStateWidget(
        message: provider.errorMessage ?? 'Could not load parking lots.',
        onRetry: () => provider.loadParkingLots(),
      );
    }

    final lots = provider.nearbyPreview;
    if (lots.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(
          'No parking lots available right now.',
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      );
    }

    return Column(
      children: [
        for (final lot in lots) ...[
          ParkingLotCard(
            lot: lot,
            onTap: () => Navigator.of(context).pushNamed(
              AppRoutes.parkingLotDetails,
              arguments: lot,
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _ActiveSessionCard extends StatelessWidget {
  final bool isLoading;
  final ParkingSession? session;
  final VoidCallback onBrowse;
  final VoidCallback onViewSession;

  const _ActiveSessionCard({
    required this.isLoading,
    required this.session,
    required this.onBrowse,
    required this.onViewSession,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && session == null) {
      return const SkeletonBox(
        height: 220,
        borderRadius: BorderRadius.all(Radius.circular(22)),
      );
    }

    if (session != null) {
      return _buildActiveCard(context, session!);
    }

    return _buildEmptyCard(context);
  }

  Widget _buildActiveCard(BuildContext context, ParkingSession session) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onViewSession,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.border),
            boxShadow: const [
              BoxShadow(color: AppColors.shadow, blurRadius: 16, offset: Offset(0, 6)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Current Session', style: Theme.of(context).textTheme.titleMedium),
                  SessionStatusChip(status: session.status),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    height: 44,
                    width: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.local_parking_rounded, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.parkingLotName,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          session.plateNumber,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppColors.textSecondary),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onViewSession,
                  child: const Text('View Session'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.local_parking_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No Active Parking Session',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Start a session once you park to track your time and cost.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onBrowse,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
              ),
              child: const Text('Browse Parking Lots'),
            ),
          ),
        ],
      ),
    );
  }
}
