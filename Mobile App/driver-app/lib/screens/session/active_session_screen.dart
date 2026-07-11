import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../models/parking_session_model.dart';
import '../../providers/session_provider.dart';
import '../../routes/app_router.dart';
import '../../widgets/error_state_widget.dart';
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
      Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SessionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parking Session'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () =>
              Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false),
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
    );
  }

  Widget _buildBody(SessionProvider provider) {
    if (provider.isLoading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: const [
          SkeletonBox(height: 220, borderRadius: BorderRadius.all(Radius.circular(24))),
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
        const SizedBox(height: 20),
        _buildStatusMessage(session.status),
        if (session.status == ParkingSessionStatus.active) ...[
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Pay & Leave',
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.paymentPreview),
          ),
        ],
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
          message: 'Your session was approved. Head to the parking lot to check in.',
          color: AppColors.primary,
        );
      case ParkingSessionStatus.active:
        return const _StatusInfoBanner(
          icon: Icons.local_parking_rounded,
          title: 'Session active',
          message: 'Your vehicle is currently parked. Pull to refresh for updates.',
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

class _SessionCard extends StatelessWidget {
  final ParkingSession session;

  const _SessionCard({required this.session});

  String _formatEntryTime(DateTime? time) {
    if (time == null) return '—';
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '${time.day}/${time.month}/${time.year} · $hour:$minute';
  }

  String? _formatDuration(DateTime? entryTime) {
    if (entryTime == null) return null;
    final elapsed = DateTime.now().difference(entryTime);
    final hours = elapsed.inHours;
    final minutes = elapsed.inMinutes % 60;
    if (hours <= 0) return '$minutes min';
    return '$hours hr $minutes min';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(color: AppColors.shadow, blurRadius: 20, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  session.parkingLotName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              SessionStatusChip(status: session.status),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 16),
          _DetailRow(
            icon: Icons.directions_car_outlined,
            label: 'Vehicle plate',
            value: session.plateNumber,
          ),
          const SizedBox(height: 14),
          _DetailRow(
            icon: Icons.login_rounded,
            label: 'Entry time',
            value: _formatEntryTime(session.entryTime),
          ),
          if (session.status == ParkingSessionStatus.active &&
              _formatDuration(session.entryTime) != null) ...[
            const SizedBox(height: 14),
            _DetailRow(
              icon: Icons.timer_outlined,
              label: 'Parking duration',
              value: _formatDuration(session.entryTime)!,
            ),
          ],
          const SizedBox(height: 14),
          _DetailRow(
            icon: Icons.payments_outlined,
            label: 'Hourly rate',
            value: '${session.hourlyRate.toStringAsFixed(0)} ETB/hr',
          ),
          const SizedBox(height: 14),
          _DetailRow(
            icon: Icons.confirmation_number_outlined,
            label: 'Session ID',
            value: session.id.length > 8 ? session.id.substring(0, 8).toUpperCase() : session.id,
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

  const _DetailRow({required this.icon, required this.label, required this.value});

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
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(fontWeight: FontWeight.w700, color: AppColors.textPrimary),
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
            decoration: BoxDecoration(color: color.withValues(alpha: 0.15), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 14),
          Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color)),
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
