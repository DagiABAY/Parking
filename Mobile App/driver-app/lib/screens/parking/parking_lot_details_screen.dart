import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../models/parking_lot_model.dart';
import '../../widgets/primary_button.dart';

class ParkingLotDetailsScreen extends StatelessWidget {
  final ParkingLot lot;

  const ParkingLotDetailsScreen({super.key, required this.lot});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Parking Lot Details')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeroCard(lot: lot),
              const SizedBox(height: 24),
              Text('Location', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              _MapPlaceholder(lot: lot),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Start Parking',
                onPressed: () => _handleStartParking(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleStartParking(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Parking sessions are coming in the next phase.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final ParkingLot lot;

  const _HeroCard({required this.lot});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  lot.name,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  lot.code,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 16, color: Colors.white.withValues(alpha: 0.85)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  lot.location,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _HeroStat(
                  label: 'Hourly rate',
                  value: '${lot.hourlyRate.toStringAsFixed(0)} ETB',
                ),
              ),
              Expanded(
                child: _HeroStat(
                  label: 'Available',
                  value: '${lot.availableSpaces}',
                ),
              ),
              Expanded(
                child: _HeroStat(
                  label: 'Total',
                  value: '${lot.totalSpaces}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (lot.occupancyPercent / 100).clamp(0, 1),
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${lot.occupancyPercent.toStringAsFixed(0)}% occupied',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String label;
  final String value;

  const _HeroStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: Colors.white.withValues(alpha: 0.8)),
        ),
      ],
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  final ParkingLot lot;

  const _MapPlaceholder({required this.lot});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.map_outlined, size: 32, color: AppColors.primary),
          const SizedBox(height: 8),
          Text(
            'Map view coming soon',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: 2),
          Text(
            '${lot.latitude.toStringAsFixed(4)}, ${lot.longitude.toStringAsFixed(4)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
