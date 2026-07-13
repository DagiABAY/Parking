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
    final greetingName =
        (driverName == null || driverName.isEmpty) ? 'Driver' : driverName;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () => Future.wait([
            context.read<ParkingProvider>().refresh(),
            context.read<SessionProvider>().refresh(),
          ]),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.primary.withOpacity(.82),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                greeting(),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: Colors.white70),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                greetingName,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Find a nearby parking lot and start your journey.",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          height: 52,
                          width: 52,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.15),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.notifications_none_rounded,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // InkWell(
                        //   borderRadius: BorderRadius.circular(16),
                        //   onTap: () => Navigator.pushNamed(
                        //     context,
                        //     AppRoutes.parkingHistory,
                        //   ),
                        //   child: Container(
                        //     height: 52,
                        //     width: 52,
                        //     decoration: BoxDecoration(
                        //       color: Colors.white.withOpacity(.15),
                        //       borderRadius: BorderRadius.circular(16),
                        //     ),
                        //     child: const Icon(
                        //       Icons.receipt_long_outlined,
                        //       color: Colors.white,
                        //     ),
                        //   ),
                        // ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _ActiveSessionCard(
                isLoading: sessionProvider.isLoading,
                session: sessionProvider.currentSession,
                onBrowse: () =>
                    Navigator.of(context).pushNamed(AppRoutes.parkingLots),
                onViewSession: () =>
                    Navigator.of(context).pushNamed(AppRoutes.activeSession),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: AppColors.primary,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Nearby Parking Lots ",
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, AppRoutes.parkingLots),
                    child: const Text("View All"),
                  )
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
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.05),
                blurRadius: 24,
                spreadRadius: -4,
                offset: const Offset(0, 10),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      "ACTIVE SESSION",
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        letterSpacing: .5,
                      ),
                    ),
                  ),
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
                    child: const Icon(Icons.local_parking_rounded,
                        color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.parkingLotName,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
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
                        if (session.entryTime != null) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time_rounded,
                                size: 14,
                                color: AppColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "Started ${_formatTime(session.entryTime!)}",
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      size: 14, color: AppColors.textSecondary),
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
            'Ready to Park?',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Browse nearby parking lots and start your next parking session in seconds.',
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
              child: const Text('Find Parking →'),
            ),
          ),
        ],
      ),
    );
  }
}

String greeting() {
  final hour = DateTime.now().hour;

  if (hour < 12) return "Good Morning";
  if (hour < 17) return "Good Afternoon";
  return "Good Evening";
}

String _formatTime(DateTime time) {
  final hour = time.hour > 12 ? time.hour - 12 : time.hour;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.hour >= 12 ? "PM" : "AM";
  return "$hour:$minute $period";
}
