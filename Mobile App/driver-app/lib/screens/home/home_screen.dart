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
import '../../widgets/fade_slide_in.dart';
import '../../widgets/parking_lot_card.dart';
import '../../widgets/session_status_chip.dart';
import '../../widgets/skeleton_loader.dart';
import '../scan/qr_scan_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ParkingProvider>().loadParkingLots();
      context.read<SessionProvider>().loadCurrentSession();
    });
  }

  Future<void> _handleScanQr(BuildContext context) async {
    final scannedId = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const QrScanScreen()),
    );

    if (scannedId == null || !context.mounted) return;

    final parkingProvider = context.read<ParkingProvider>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final lot = await parkingProvider.fetchParkingLotById(scannedId);
      if (!context.mounted) return;
      Navigator.of(context).pop(); // close loading dialog

      if (lot == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Parking lot not found.')),
        );
        return;
      }

      Navigator.of(context)
          .pushNamed(AppRoutes.parkingLotDetails, arguments: lot);
    } catch (e) {
      if (!context.mounted) return;
      Navigator.of(context).pop(); // close loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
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
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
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
                                    ?.copyWith(color: AppColors.primary),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                greetingName,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      color: AppColors.primaryDark,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          height: 48,
                          width: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(.6),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            Icons.notifications_none_rounded,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                    const _FloatingCarIllustration(),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FadeSlideIn(
                delay: const Duration(milliseconds: 0),
                child: _ActiveSessionCard(
                  isLoading: sessionProvider.isLoading,
                  session: sessionProvider.currentSession,
                  onBrowse: () =>
                      Navigator.of(context).pushNamed(AppRoutes.parkingLots),
                  onViewSession: () =>
                      Navigator.of(context).pushNamed(AppRoutes.activeSession),
                  onScan: () => _handleScanQr(context),
                ),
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
        for (final entry in lots.asMap().entries) ...[
          FadeSlideIn(
            delay: Duration(milliseconds: 80 * entry.key),
            child: ParkingLotCard(
              lot: entry.value,
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.parkingLotDetails,
                arguments: entry.value,
              ),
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
  final VoidCallback onScan;

  const _ActiveSessionCard({
    required this.isLoading,
    required this.session,
    required this.onBrowse,
    required this.onViewSession,
    required this.onScan,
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
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "ACTIVE SESSION",
                      style: TextStyle(
                        color: Color(0xFF3454D1),
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        letterSpacing: .5,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3454D1).withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.bolt_rounded,
                          color: Colors.white,
                        ),
                        // const SizedBox(width: 6),
                        Text(
                          'Active',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  // SessionStatusChip(status: session.status),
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
          // _PulsingScanButton(onTap: onScan),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                    child: GestureDetector(
                      onTap: onScan,
                      child: Row(
                        children: [
                          _PulsingScanButton(onTap: onScan),
                          const Text(
                            "Scan QR",
                            style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 15,
                                fontWeight: FontWeight.bold),
                          )
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  width: 15,
                ),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onBrowse,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                    ),
                    child: const Text('Find →'),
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

/// A small bobbing car illustration used in the home hero card.
/// Drawn from simple shapes so no image assets are required.
class _FloatingCarIllustration extends StatefulWidget {
  const _FloatingCarIllustration();

  @override
  State<_FloatingCarIllustration> createState() =>
      _FloatingCarIllustrationState();
}

class _FloatingCarIllustrationState extends State<_FloatingCarIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);

  late final Animation<double> _bob = Tween<double>(begin: 0, end: -8)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: AnimatedBuilder(
        animation: _bob,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, _bob.value),
            child: child,
          );
        },
        child: Center(
          child: SizedBox(
            width: 150,
            height: 70,
            child: CustomPaint(painter: _CarPainter()),
          ),
        ),
      ),
    );
  }
}

class _CarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bodyPaint = Paint()..color = AppColors.primary;
    final windowPaint = Paint()..color = Colors.white;
    final wheelPaint = Paint()..color = AppColors.primaryDark;
    final hubPaint = Paint()..color = AppColors.primaryLight;

    // Shadow underneath the car.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height - 2),
        width: size.width * 0.8,
        height: 6,
      ),
      Paint()..color = AppColors.primary.withOpacity(.15),
    );

    // Lower body.
    final bodyPath = Path()
      ..moveTo(size.width * .12, size.height * .62)
      ..quadraticBezierTo(size.width * .16, size.height * .32, size.width * .32,
          size.height * .3)
      ..lineTo(size.width * .8, size.height * .3)
      ..quadraticBezierTo(size.width * .96, size.height * .32, size.width * .98,
          size.height * .62)
      ..lineTo(size.width * .98, size.height * .74)
      ..lineTo(size.width * .12, size.height * .74)
      ..close();
    canvas.drawPath(bodyPath, bodyPaint);

    // Cabin.
    final cabinRect = Rect.fromLTWH(
      size.width * .32,
      size.height * .08,
      size.width * .42,
      size.height * .3,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(cabinRect, const Radius.circular(8)),
      bodyPaint,
    );

    // Cabin windows.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * .35, size.height * .13, size.width * .16,
            size.height * .18),
        const Radius.circular(3),
      ),
      windowPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * .53, size.height * .13, size.width * .18,
            size.height * .18),
        const Radius.circular(3),
      ),
      windowPaint,
    );

    // Wheels.
    for (final dx in [size.width * .28, size.width * .78]) {
      canvas.drawCircle(
          Offset(dx, size.height * .74), size.height * .16, wheelPaint);
      canvas.drawCircle(
          Offset(dx, size.height * .74), size.height * .07, hubPaint);
    }

    // Headlight.
    canvas.drawCircle(
      Offset(size.width * .93, size.height * .48),
      3,
      Paint()..color = Colors.amber,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// The QR scan button on the home screen, with a soft pulsing ring to draw
/// the driver's attention to it.
class _PulsingScanButton extends StatefulWidget {
  final VoidCallback onTap;

  const _PulsingScanButton({required this.onTap});

  @override
  State<_PulsingScanButton> createState() => _PulsingScanButtonState();
}

class _PulsingScanButtonState extends State<_PulsingScanButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      width: 48,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final value = _controller.value;
              return Opacity(
                opacity: (1 - value).clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: 1 + value * 0.5,
                  child: Container(
                    height: 48,
                    width: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.35),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              );
            },
          ),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: widget.onTap,
              child: const SizedBox(
                height: 52,
                width: 52,
                child: Icon(
                  Icons.qr_code_scanner_rounded,
                  color: AppColors.primary,
                ),
              ),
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
