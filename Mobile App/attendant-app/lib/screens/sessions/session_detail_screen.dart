import 'dart:async';
import 'package:flutter/material.dart';
import 'package:parking_attendant_app/providers/pending_requests_provider.dart';
import 'package:parking_attendant_app/widgets/approve_request_bottom_sheet.dart';
import 'package:parking_attendant_app/widgets/reject_request_bottom_sheet.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/attendant_session_model.dart';
import '../../widgets/status_badge.dart';

/// Full detail view for a single parking session (pending, active,
/// completed, or rejected). Pushed on tap from a session card.
class SessionDetailScreen extends StatefulWidget {
  final AttendantSessionModel session;

  const SessionDetailScreen({super.key, required this.session});

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  Timer? _ticker;
  DateTime _now = DateTime.now();

  bool get _isActive => widget.session.status.toUpperCase() == 'ACTIVE';

  @override
  void initState() {
    super.initState();
    if (_isActive) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _now = DateTime.now());
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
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

  List<Color> get _gradient => AppColors.statusGradient(widget.session.status);

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    context.read<PendingRequestsProvider>();

    // bool isProcessing= provider.isProcessing(request.id);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Parking Session'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeroCard(context, session),
            const SizedBox(height: 20),
            _buildStatusMessageCard(context, session),
            const SizedBox(height: 24),
            if (session.status.toUpperCase() == 'PENDING') ...[
              ElevatedButton.icon(
                onPressed: () => _handleApprove(context, session),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  backgroundColor: AppColors.success,
                ),
                icon: const Icon(Icons.check_rounded, size: 18),
                label: const Text('Approve'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                    onPressed:()=> _handleReject(context,session),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46),
                      foregroundColor: AppColors.error,
                      side: BorderSide(
                          color: AppColors.error.withOpacity(.5)),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: const Text('Reject'),
                  ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard(BuildContext context, AttendantSessionModel session) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: _gradient.first.withOpacity(.32),
            blurRadius: 28,
            spreadRadius: -8,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.local_parking_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.parkingLotName,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(StatusBadge.iconFor(session.status),
                              color: Colors.white, size: 13),
                          const SizedBox(width: 6),
                          Text(
                            _statusLabel(session.status),
                            style:  const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.directions_car_filled_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Hero(
                  tag: 'plate-${session.id}',
                  child: Material(
                    color: Colors.transparent,
                    child: Text(
                      session.plateNumber,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: .5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _buildDurationSection(session),
          const SizedBox(height: 22),
          _buildStatsGrid(session),
        ],
      ),
    );
  }

  Widget _buildDurationSection(AttendantSessionModel session) {
    final status = session.status.toUpperCase();

    if (status == 'PENDING') {
      return Center(
        child: Text(
          'This vehicle has not entered the lot yet.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white.withOpacity(.85)),
        ),
      );
    }

    if (status == 'REJECTED') {
      return Center(
        child: Text(
          'This request was rejected before entry.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white.withOpacity(.85)),
        ),
      );
    }

    final durationText = _isActive
        ? DateFormatter.duration(session.entryTime, _now)
        : DateFormatter.duration(session.entryTime, session.exitTime);

    return Center(
      child: Column(
        children: [
          Text(
            'Parking Duration',
            style: TextStyle(color: Colors.white.withOpacity(.8), fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(
            durationText,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 40,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_isActive) ...[
                  AnimatedOpacity(
                    opacity: (_now.second % 2 == 0) ? 1.0 : 0.15,
                    duration: const Duration(milliseconds: 500),
                    child: Container(
                      height: 8,
                      width: 8,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.9),
                            blurRadius: 6,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  _isActive ? 'LIVE' : 'COMPLETED',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: .6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(AttendantSessionModel session) {
    final status = session.status.toUpperCase();
    final items = <_StatItem>[
      _StatItem(
        icon: Icons.payments_outlined,
        label: 'Rate',
        value: '${session.hourlyRate.toStringAsFixed(0)} ETB',
      ),
    ];

    if (status == 'PENDING' || status == 'REJECTED') {
      items.add(const _StatItem(
        icon: Icons.schedule_rounded,
        label: 'Entry',
        value: 'Not entered',
      ));
    } else {
      items.add(_StatItem(
        icon: Icons.login_rounded,
        label: 'Started',
        value: DateFormatter.format(session.entryTime),
      ));
    }

    if (status == 'COMPLETED') {
      items.add(_StatItem(
        icon: Icons.logout_rounded,
        label: 'Exited',
        value: DateFormatter.format(session.exitTime),
      ));
      items.add(_StatItem(
        icon: Icons.receipt_long_outlined,
        label: 'Fee',
        value: session.calculatedFee != null
            ? '${session.calculatedFee!.toStringAsFixed(2)} ETB'
            : '-',
      ));
    }

    items.add(_StatItem(
      icon: Icons.confirmation_number_outlined,
      label: 'Session',
      value: session.id.length >= 8
          ? session.id.substring(0, 8).toUpperCase()
          : session.id.toUpperCase(),
    ));

    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.05,
      children: items.map((item) => _buildStatTile(item)).toList(),
    );
  }

  Widget _buildStatTile(_StatItem item) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(item.icon, color: Colors.white, size: 18),
          const SizedBox(height: 8),
          Text(
            item.value,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            item.label,
            style: TextStyle(color: Colors.white.withOpacity(.8), fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusMessageCard(
    BuildContext context,
    AttendantSessionModel session,
  ) {
    final status = session.status.toUpperCase();
    late final IconData icon;
    late final String title;
    late final String description;
    final color = AppColors.statusColor(session.status);

    switch (status) {
      case 'ACTIVE':
        icon = Icons.bolt_rounded;
        title = 'Parking Active';
        description =
            'This vehicle is currently parked. Confirm the exit once the vehicle leaves the lot.';
        break;
      case 'COMPLETED':
        icon = Icons.task_alt_rounded;
        title = 'Session Completed';
        description =
            'This session has ended and the fee has been calculated based on the parking duration.';
        break;
      case 'REJECTED':
        icon = Icons.cancel_rounded;
        title = 'Request Rejected';
        description =
            'This parking request was rejected and the vehicle was not allowed to enter the lot.';
        break;
      case 'PENDING':
      default:
        icon = Icons.pending_actions_rounded;
        title = 'Awaiting Approval';
        description =
            'This request is waiting for review. Approve or reject it from the Pending tab.';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withOpacity(.6)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.04),
            blurRadius: 16,
            spreadRadius: -6,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _statusLabel(String status) {
    final upper = status.toUpperCase();
    return '${upper[0]}${upper.substring(1).toLowerCase()}';
  }
}

class _StatItem {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });
}
