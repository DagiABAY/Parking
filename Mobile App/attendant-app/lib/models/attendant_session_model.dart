class AttendantSessionModel {
  final String id;
  final String plateNumber;
  final String parkingLotId;
  final DateTime? entryTime;
  final DateTime? exitTime;
  final double? calculatedFee;
  final String status;
  final String parkingLotName;
  final String parkingLotLocation;
  final double hourlyRate;

  const AttendantSessionModel({
    required this.id,
    required this.plateNumber,
    required this.parkingLotId,
    required this.entryTime,
    required this.exitTime,
    required this.calculatedFee,
    required this.status,
    required this.parkingLotName,
    required this.parkingLotLocation,
    required this.hourlyRate,
  });

  factory AttendantSessionModel.fromJson(Map<String, dynamic> json) {
    return AttendantSessionModel(
      id: json['id'] as String? ?? '',
      plateNumber: json['plateNumber'] as String? ?? '-',
      parkingLotId: json['parkingLotId'] as String? ?? '',
      entryTime: json['entryTime'] != null
          ? DateTime.tryParse(json['entryTime'] as String)
          : null,
      exitTime: json['exitTime'] != null
          ? DateTime.tryParse(json['exitTime'] as String)
          : null,
      calculatedFee: (json['calculatedFee'] as num?)?.toDouble(),
      status: json['status'] as String? ?? 'PENDING',
      parkingLotName: json['parkingLotName'] as String? ?? '-',
      parkingLotLocation: json['parkingLotLocation'] as String? ?? '-',
      hourlyRate: (json['hourlyRate'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
