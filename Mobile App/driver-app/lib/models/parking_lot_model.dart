class ParkingLot {
  final String id;
  final String name;
  final String code;
  final String location;
  final double latitude;
  final double longitude;
  final int totalSpaces;
  final int availableSpaces;
  final double hourlyRate;

  /// Image URLs for this lot, if the backend already includes them on the
  /// lot payload. Empty if the backend serves images from a separate
  /// endpoint instead — see [ParkingService.getParkingLotImages].
  final List<String> imageUrls;

  const ParkingLot({
    required this.id,
    required this.name,
    required this.code,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.totalSpaces,
    required this.availableSpaces,
    required this.hourlyRate,
    this.imageUrls = const [],
  });

  double get occupancyPercent {
    if (totalSpaces == 0) return 0;
    final occupied = totalSpaces - availableSpaces;
    return (occupied / totalSpaces) * 100;
  }

  double get occupancy {
    return (totalSpaces - availableSpaces) / totalSpaces;
  }

  bool get isFull => availableSpaces <= 0;

  static List<String> _parseImageUrls(Map<String, dynamic> json) {
    // Try the shapes different backends commonly use for embedded images.
    final raw = json['images'] ?? json['imageUrls'] ?? json['photos'];
    if (raw is! List) return const [];

    return raw
        .map((entry) {
          if (entry is String) return entry;
          if (entry is Map) {
            final map = entry;
            return (map['url'] ?? map['imageUrl'] ?? map['path'])
                ?.toString();
          }
          return null;
        })
        .whereType<String>()
        .where((url) => url.isNotEmpty)
        .toList();
  }

  factory ParkingLot.fromJson(Map<String, dynamic> json) {
    return ParkingLot(
      id: json['id'] as String,
      name: (json['name'] ?? '') as String,
      code: (json['code'] ?? '') as String,
      location: (json['location'] ?? '') as String,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      totalSpaces: (json['totalSpaces'] as num?)?.toInt() ?? 0,
      availableSpaces: (json['availableSpaces'] as num?)?.toInt() ?? 0,
      hourlyRate: (json['hourlyRate'] as num?)?.toDouble() ?? 0,
      imageUrls: _parseImageUrls(json),
    );
  }

  ParkingLot copyWith({List<String>? imageUrls}) {
    return ParkingLot(
      id: id,
      name: name,
      code: code,
      location: location,
      latitude: latitude,
      longitude: longitude,
      totalSpaces: totalSpaces,
      availableSpaces: availableSpaces,
      hourlyRate: hourlyRate,
      imageUrls: imageUrls ?? this.imageUrls,
    );
  }
}
