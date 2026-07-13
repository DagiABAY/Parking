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
    );
  }
}
