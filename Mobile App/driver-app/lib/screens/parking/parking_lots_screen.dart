import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/parking_provider.dart';
import '../../routes/app_router.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/error_state_widget.dart';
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
      appBar: AppBar(title: const Text('Parking Lots')),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 8),
              TextField(
                controller: _searchController,
                onChanged: (value) => provider.search(value),
                decoration: const InputDecoration(
                  hintText: 'Search by name, location, or code',
                  prefixIcon: Icon(Icons.search_rounded, color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: RefreshIndicator(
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
              title: provider.searchQuery.isEmpty ? 'No parking lots yet' : 'No matches found',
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
        return ParkingLotCard(
          lot: lot,
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.parkingLotDetails,
            arguments: lot,
          ),
        );
      },
    );
  }
}
