import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../models/parking_lot_model.dart';
import '../providers/parking_provider.dart';
import 'skeleton_loader.dart';

/// A swipeable image carousel for a parking lot, shown on the lot details
/// screen. Images come from [ParkingLot.imageUrls] if the backend embeds
/// them on the lot payload, otherwise this widget fetches them from the
/// dedicated images endpoint via [ParkingProvider.fetchImagesForLot].
///
/// Handles three states gracefully: a shimmering skeleton while loading,
/// a friendly placeholder if the lot has no photos, and a per-image
/// fallback icon if a single URL fails to load (so one bad image doesn't
/// break the whole gallery). Tapping an image opens a full-screen,
/// pinch-to-zoom viewer.
class ParkingLotImageGallery extends StatefulWidget {
  final ParkingLot lot;

  const ParkingLotImageGallery({super.key, required this.lot});

  @override
  State<ParkingLotImageGallery> createState() => _ParkingLotImageGalleryState();
}

class _ParkingLotImageGalleryState extends State<ParkingLotImageGallery> {
  late Future<List<String>> _future;
  final _pageController = PageController();
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _future = context.read<ParkingProvider>().fetchImagesForLot(widget.lot);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openFullscreen(List<String> images, int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _FullscreenGallery(
          lotId: widget.lot.id,
          images: images,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<String>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SkeletonBox(
            height: 220,
            borderRadius: BorderRadius.all(Radius.circular(24)),
          );
        }

        final images = snapshot.data ?? const [];
        if (images.isEmpty) {
          return _EmptyGallery(icon: Icons.directions_car_rounded);
        }

        return Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: SizedBox(
                height: 220,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: images.length,
                  onPageChanged: (index) => setState(() => _page = index),
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () => _openFullscreen(images, index),
                      child: Hero(
                        tag: 'lot-image-${widget.lot.id}-$index',
                        child: _GalleryImage(url: images[index]),
                      ),
                    );
                  },
                ),
              ),
            ),
            if (images.length > 1) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(images.length, (index) {
                  final active = index == _page;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: 6,
                    width: active ? 20 : 6,
                    decoration: BoxDecoration(
                      color: active
                          ? AppColors.primary
                          : AppColors.primary.withOpacity(.25),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _GalleryImage extends StatelessWidget {
  final String url;

  const _GalleryImage({required this.url});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return const Center(child: CircularProgressIndicator());
      },
      errorBuilder: (_, error, stackTrace) {
        debugPrint(error.toString());
        return Container(
          color: AppColors.primaryLight,
          child: const Center(
            child: Icon(Icons.broken_image),
          ),
        );
      },
    );
  }
}

class _EmptyGallery extends StatelessWidget {
  final IconData icon;

  const _EmptyGallery({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.primary, size: 36),
          const SizedBox(height: 10),
          Text(
            'No photos yet for this lot',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.primary,
                ),
          ),
        ],
      ),
    );
  }
}

/// Full-screen, swipeable, pinch-to-zoom viewer opened when a gallery
/// image is tapped.
class _FullscreenGallery extends StatefulWidget {
  final String lotId;
  final List<String> images;
  final int initialIndex;

  const _FullscreenGallery({
    required this.lotId,
    required this.images,
    required this.initialIndex,
  });

  @override
  State<_FullscreenGallery> createState() => _FullscreenGalleryState();
}

class _FullscreenGalleryState extends State<_FullscreenGallery> {
  late final _pageController = PageController(initialPage: widget.initialIndex);
  late int _page = widget.initialIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: widget.images.length,
              onPageChanged: (index) => setState(() => _page = index),
              itemBuilder: (context, index) {
                return Hero(
                  tag: 'lot-image-${widget.lotId}-$index',
                  child: InteractiveViewer(
                    minScale: 1,
                    maxScale: 4,
                    child: Center(
                      child: CachedNetworkImage(
                        imageUrl: widget.images[index],
                        fit: BoxFit.contain,
                        errorWidget: (context, _, __) => const Icon(
                          Icons.image_not_supported_outlined,
                          color: Colors.white54,
                          size: 48,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.close_rounded, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            if (widget.images.length > 1)
              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Text(
                  '${_page + 1} / ${widget.images.length}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
