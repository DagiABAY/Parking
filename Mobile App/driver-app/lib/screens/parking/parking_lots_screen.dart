import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/parking_provider.dart';
import '../../routes/app_router.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/parking_lot_card.dart';
import '../../widgets/skeleton_loader.dart';

class ParkingLotsScreen extends StatefulWidget {
  const ParkingLotsScreen({super.key});

  @override
  State<ParkingLotsScreen> createState() => _ParkingLotsScreenState();
}

class _ParkingLotsScreenState extends State<ParkingLotsScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ParkingProvider>();
      if (provider.state == ParkingLoadState.idle) {
        provider.loadParkingLots();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ParkingProvider>();

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Find Parking',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            24,
            10,
            24,
            0,
          ),
          child: Column(
            children: [
              const SizedBox(height: 8),
              TextField(
                controller: _searchController,
                onChanged: provider.search,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: "Search parking lots...",
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: provider.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            provider.search('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                "${provider.parkingLots.length} Parking Lots Available",
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: RefreshIndicator.adaptive(
                  color: AppColors.primary,
                  onRefresh: () => provider.refresh(),
                  child: _buildBody(provider),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(ParkingProvider provider) {
    if (provider.isLoading) {
      return ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: 5,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) => const ParkingLotCardSkeleton(),
      );
    }

    if (provider.hasError) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: ErrorStateWidget(
              message: provider.errorMessage ?? 'Could not load parking lots.',
              onRetry: () => provider.loadParkingLots(),
            ),
          ),
        ],
      );
    }

    final lots = provider.parkingLots;

    if (lots.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.6,
            child: EmptyStateWidget(
              icon: Icons.local_parking_rounded,
              title: provider.searchQuery.isEmpty
                  ? 'No parking lots yet'
                  : 'Try another parking name or location.',
              message: provider.searchQuery.isEmpty
                  ? 'Check back soon — new parking lots will show up here.'
                  : 'Try a different name, location, or code.',
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: lots.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final lot = lots[index];
        return FadeSlideIn(
          delay: Duration(milliseconds: 40 * index.clamp(0, 8)),
          child: ParkingLotCard(
            lot: lot,
            onTap: () => Navigator.of(context).pushNamed(
              AppRoutes.parkingLotDetails,
              arguments: lot,
            ),
          ),
        );
      },
    );
  }
}
