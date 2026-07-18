import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/parking_session_model.dart';
import '../../providers/session_provider.dart';
import '../../routes/app_router.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/session_status_chip.dart';
import '../../widgets/skeleton_loader.dart';

class ActiveSessionScreen extends StatefulWidget {
  const ActiveSessionScreen({super.key});

  @override
  State<ActiveSessionScreen> createState() => _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends State<ActiveSessionScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<SessionProvider>();
      if (provider.currentSession == null) {
        provider.loadCurrentSession();
      }
    });
  }

  Future<void> _handleRefresh() async {
    final provider = context.read<SessionProvider>();
    await provider.refresh();
    if (!mounted) return;
    if (provider.state == SessionLoadState.empty) {
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SessionProvider>();
    final session = provider.currentSession;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parking Session'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context)
              .pushNamedAndRemoveUntil(AppRoutes.home, (route) => false),
        ),
      ),
      body: SafeArea(
        top: false,
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _handleRefresh,
          child: _buildBody(provider),
        ),
      ),
      bottomNavigationBar: session!.status == ParkingSessionStatus.active
          ? SafeArea(
              minimum: const EdgeInsets.all(20),
              child: PrimaryButton(
                label: "Pay & Leave",
                onPressed: () {
                  Navigator.of(context).pushNamed(AppRoutes.paymentPreview);
                },
              ),
            )
          : null,
    );
  }

  Widget _buildBody(SessionProvider provider) {
    if (provider.isLoading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: const [
          SkeletonBox(
              height: 220, borderRadius: BorderRadius.all(Radius.circular(24))),
        ],
      );
    }

    if (provider.hasError) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.7,
            child: ErrorStateWidget(
              message: provider.errorMessage ?? 'Could not load your session.',
              onRetry: () => provider.loadCurrentSession(),
            ),
          ),
        ],
      );
    }

    final session = provider.currentSession;
    if (session == null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.7,
            child: const Center(child: Text('No active session found.')),
          ),
        ],
      );
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        _SessionCard(session: session),
        const SizedBox(height: 24),
        FadeSlideIn(
          delay: const Duration(milliseconds: 120),
          child: _BottomInfoCard(session: session),
        ),
      ],
    );
  }

  Widget _buildStatusMessage(ParkingSessionStatus status) {
    switch (status) {
      case ParkingSessionStatus.pending:
        return const _StatusInfoBanner(
          icon: Icons.hourglass_top_rounded,
          title: 'Waiting for approval',
          message: 'Waiting for parking attendant approval.',
          color: AppColors.warning,
        );
      case ParkingSessionStatus.approved:
        return const _StatusInfoBanner(
          icon: Icons.check_circle_outline_rounded,
          title: 'Approved',
          message:
              'Your session was approved. Head to the parking lot to check in.',
          color: AppColors.primary,
        );
      case ParkingSessionStatus.active:
        return const _StatusInfoBanner(
          icon: Icons.local_parking_rounded,
          title: 'Session active',
          message:
              'Your vehicle is currently parked. Pull to refresh for updates.',
          color: AppColors.success,
        );
      case ParkingSessionStatus.completed:
        return const _StatusInfoBanner(
          icon: Icons.task_alt_rounded,
          title: 'Completed',
          message: 'Parking completed successfully.',
          color: AppColors.textSecondary,
        );
      case ParkingSessionStatus.cancelled:
        return const _StatusInfoBanner(
          icon: Icons.cancel_outlined,
          title: 'Cancelled',
          message: 'This parking session was cancelled.',
          color: AppColors.error,
        );
      case ParkingSessionStatus.unknown:
        return const SizedBox.shrink();
    }
  }
}

class _SessionCard extends StatefulWidget {
  final ParkingSession session;

  const _SessionCard({
    required this.session,
  });

  @override
  State<_SessionCard> createState() => _SessionCardState();
}

class _SessionCardState extends State<_SessionCard>
    with SingleTickerProviderStateMixin {
  Timer? _ticker;
  late final AnimationController _pulseController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  ParkingSession get session => widget.session;

  @override
  void initState() {
    super.initState();
    if (session.status == ParkingSessionStatus.active) {
      // Refresh the on-screen duration every 30 seconds so "Parking
      // Duration" stays live instead of freezing at the load time.
      _ticker = Timer.periodic(const Duration(seconds: 30), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
  ];
  static String format(DateTime? dt) {
    if (dt == null) return '-';
    final month = _months[dt.month - 1];
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final period = dt.hour < 12 ? 'AM' : 'PM';
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$month ${dt.day}, $hour12:$minute $period';
  }

  String _formatDuration(DateTime? entryTime) {
    if (entryTime == null) return "--";

    final elapsed = DateTime.now().difference(entryTime);

    final hours = elapsed.inHours;
    final minutes = elapsed.inMinutes % 60;

    if (hours == 0) {
      return "${minutes}m";
    }

    return "${hours}h ${minutes}m";
  }

  static const List<Color> brandGradient = [
    Color(0xFF3454D1),
    Color(0xFF1D2E9C)
  ];
  static const List<Color> successGradient = [
    Color(0xFF22C55E),
    Color(0xFF0F7A38)
  ];
  static const List<Color> warningGradient = [
    Color(0xFFF59E0B),
    Color(0xFFB45309)
  ];
  static const List<Color> errorGradient = [
    Color(0xFFEF4444),
    Color(0xFF991B1B)
  ];
  static const List<Color> violetGradient = [
    Color(0xFF8B5CF6),
    Color(0xFF5B21B6)
  ];
  static const List<Color> skyGradient = [Color(0xFF0EA5E9), Color(0xFF0369A1)];
  static List<Color> statusGradient(String status) {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return brandGradient;
      case 'COMPLETED':
        return successGradient;
      case 'REJECTED':
        return errorGradient;
      case 'PENDING':
      default:
        return warningGradient;
    }
  }

  List<Color> get _gradient => statusGradient(session.status.name);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _gradient,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Top
          Row(
            children: [
              Hero(
                tag: session.id,
                child: Container(
                  height: 60,
                  width: 60,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(.15),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(
                    Icons.local_parking_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.parkingLotName,
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    // const SizedBox(height: 6),
                    SessionStatusChip(
                      status: session.status,
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          /// Plate
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.15),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.directions_car_outlined,
                  color: Colors.white,
                ),
                const SizedBox(width: 10),
                Text(
                  session.plateNumber,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          Center(
            child: Column(
              children: [
                Text(
                  "Parking Duration",
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  _formatDuration(session.entryTime),
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                if (session.status == ParkingSessionStatus.active)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedBuilder(
                          animation: _pulseController,
                          builder: (context, _) => Opacity(
                            opacity: 0.4 + (_pulseController.value * 0.6),
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          "LIVE",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          Row(
            children: [
              Expanded(
                child: _SessionStatCard(
                  icon: Icons.payments_outlined,
                  label: "Rate",
                  value: "${session.hourlyRate.toStringAsFixed(0)} ETB",
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SessionStatCard(
                  icon: Icons.login_rounded,
                  label: "Started",
                  value: format(session.entryTime),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SessionStatCard(
                  icon: Icons.confirmation_number_outlined,
                  label: "Session",
                  value: session.id.substring(0, 8).toUpperCase(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SessionStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SessionStatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.12),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 22,
          ),
          const SizedBox(height: 10),
          Text(
            value,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700, color: AppColors.textPrimary),
        ),
      ],
    );
  }
}

class _StatusInfoBanner extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Color color;

  const _StatusInfoBanner({
    required this.icon,
    required this.title,
    required this.message,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 14),
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: color)),
          const SizedBox(height: 6),
          Text(
            message,
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _BottomInfoCard extends StatelessWidget {
  final ParkingSession session;

  const _BottomInfoCard({
    required this.session,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color = Colors.grey;
    String title;
    String description;

    switch (session.status) {
      case ParkingSessionStatus.pending:
        icon = Icons.hourglass_top_rounded;
        color = Colors.orange;
        title = "Waiting for approval";
        description =
            "Your parking request has been submitted. Please wait while the parking attendant approves your session.";
        break;

      case ParkingSessionStatus.approved:
        icon = Icons.verified_rounded;
        color = Colors.blue;
        title = "Approved";
        description =
            "Your request has been approved. You may now enter the parking lot.";
        break;

      case ParkingSessionStatus.active:
        icon = Icons.bolt_rounded;
        color = const Color(0xFF3454D1);
        title = "Parking Active";
        description =
            "Your vehicle is currently parked. When you're ready to leave, tap 'Pay & Leave'.";
        break;

      case ParkingSessionStatus.completed:
        icon = Icons.task_alt_rounded;
        color = const Color(0xFF16A34A);
        title = "Completed";
        description = "Your parking session has been completed successfully.";
        break;

      case ParkingSessionStatus.cancelled:
        icon = Icons.cancel_rounded;
        color = Colors.red;
        title = "Cancelled";
        description = "This parking session has been cancelled.";
        break;
      case ParkingSessionStatus.unknown:
        icon = Icons.cancel_rounded;
        title = "Unkown";
        description =
            "This parking session status is not known please contact the attendant.";
        break;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: color.withOpacity(.12),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
