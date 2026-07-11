enum ParkingSessionStatus { pending, approved, active, completed, cancelled, unknown }

extension ParkingSessionStatusX on ParkingSessionStatus {
  String get label {
    switch (this) {
      case ParkingSessionStatus.pending:
        return 'Pending';
      case ParkingSessionStatus.approved:
        return 'Approved';
      case ParkingSessionStatus.active:
        return 'Active';
      case ParkingSessionStatus.completed:
        return 'Completed';
      case ParkingSessionStatus.cancelled:
        return 'Cancelled';
      case ParkingSessionStatus.unknown:
        return 'Unknown';
    }
  }

  static ParkingSessionStatus fromString(String? value) {
    switch (value?.toUpperCase()) {
      case 'PENDING':
        return ParkingSessionStatus.pending;
      case 'APPROVED':
        return ParkingSessionStatus.approved;
      case 'ACTIVE':
        return ParkingSessionStatus.active;
      case 'COMPLETED':
        return ParkingSessionStatus.completed;
      case 'CANCELLED':
        return ParkingSessionStatus.cancelled;
      default:
        return ParkingSessionStatus.unknown;
    }
  }
}

class ParkingSession {
  final String id;
  final String parkingLotName;
  final String plateNumber;
  final ParkingSessionStatus status;
  final DateTime? entryTime;
  final double hourlyRate;

  const ParkingSession({
    required this.id,
    required this.parkingLotName,
    required this.plateNumber,
    required this.status,
    required this.entryTime,
    required this.hourlyRate,
  });

  factory ParkingSession.fromJson(Map<String, dynamic> json) {
    return ParkingSession(
      id: json['id'] as String,
      parkingLotName: (json['parkingLotName'] ?? '') as String,
      plateNumber: (json['plateNumber'] ?? '') as String,
      status: ParkingSessionStatusX.fromString(json['status'] as String?),
      entryTime: json['entryTime'] != null ? DateTime.tryParse(json['entryTime'] as String) : null,
      hourlyRate: (json['hourlyRate'] as num?)?.toDouble() ?? 0,
    );
  }
}
