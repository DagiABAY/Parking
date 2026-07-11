class ParkingHistory {
  final String id;
  final String plateNumber;
  final String parkingLotId;
  final String parkingLotName;
  final String parkingLotLocation;
  final DateTime? entryTime;
  final DateTime? exitTime;
  final double calculatedFee;
  final double hourlyRate;
  final String status;

  const ParkingHistory({
    required this.id,
    required this.plateNumber,
    required this.parkingLotId,
    required this.parkingLotName,
    required this.parkingLotLocation,
    required this.entryTime,
    required this.exitTime,
    required this.calculatedFee,
    required this.hourlyRate,
    required this.status,
  });

  Duration? get duration {
    if (entryTime == null || exitTime == null) return null;
    return exitTime!.difference(entryTime!);
  }

  String get formattedDuration {
    final d = duration;
    if (d == null) return '—';

    final days = d.inDays;
    final hours = d.inHours % 24;
    final minutes = d.inMinutes % 60;

    if (days > 0) {
      return hours > 0 ? '$days day${days > 1 ? 's' : ''} $hours hr' : '$days day${days > 1 ? 's' : ''}';
    }
    if (d.inHours > 0) {
      return minutes > 0 ? '${d.inHours} hr $minutes min' : '${d.inHours} hr';
    }
    return '$minutes min';
  }

  factory ParkingHistory.fromJson(Map<String, dynamic> json) {
    return ParkingHistory(
      id: json['id'] as String,
      plateNumber: (json['plateNumber'] ?? '') as String,
      parkingLotId: (json['parkingLotId'] ?? '') as String,
      parkingLotName: (json['parkingLotName'] ?? '') as String,
      parkingLotLocation: (json['parkingLotLocation'] ?? '') as String,
      entryTime: json['entryTime'] != null ? DateTime.tryParse(json['entryTime'] as String) : null,
      exitTime: json['exitTime'] != null ? DateTime.tryParse(json['exitTime'] as String) : null,
      calculatedFee: (json['calculatedFee'] as num?)?.toDouble() ?? 0,
      hourlyRate: (json['hourlyRate'] as num?)?.toDouble() ?? 0,
      status: (json['status'] ?? '') as String,
    );
  }
}
