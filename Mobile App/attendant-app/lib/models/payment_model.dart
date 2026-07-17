class PaymentModel {
  final String paymentId;
  final String sessionId;
  final String plateNumber;
  final String parkingLotName;
  final double amount;
  final DateTime? paidAt;
  final DateTime? entryTime;

  const PaymentModel({
    required this.paymentId,
    required this.sessionId,
    required this.plateNumber,
    required this.parkingLotName,
    required this.amount,
    required this.paidAt,
    required this.entryTime,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      paymentId: json['paymentId'] as String? ?? '',
      sessionId: json['sessionId'] as String? ?? '',
      plateNumber: json['plateNumber'] as String? ?? '-',
      parkingLotName: json['parkingLotName'] as String? ?? '-',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paidAt: json['paidAt'] != null
          ? DateTime.tryParse(json['paidAt'] as String)
          : null,
      entryTime: json['entryTime'] != null
          ? DateTime.tryParse(json['entryTime'] as String)
          : null,
    );
  }
}