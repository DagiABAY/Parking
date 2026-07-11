class PaymentPreview {
  final String parkingLotName;
  final String plateNumber;
  final double amount;
  final double hourlyRate;
  final int durationMinutes;

  const PaymentPreview({
    required this.parkingLotName,
    required this.plateNumber,
    required this.amount,
    required this.hourlyRate,
    required this.durationMinutes,
  });

  String get formattedDuration {
    final hours = durationMinutes ~/ 60;
    final minutes = durationMinutes % 60;
    if (hours == 0) return '$minutes min';
    if (minutes == 0) return '$hours hr';
    return '$hours hr $minutes min';
  }

  factory PaymentPreview.fromJson(Map<String, dynamic> json) {
    return PaymentPreview(
      parkingLotName: (json['parkingLotName'] ?? '') as String,
      plateNumber: (json['plateNumber'] ?? '') as String,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      hourlyRate: (json['hourlyRate'] as num?)?.toDouble() ?? 0,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ?? 0,
    );
  }
}
