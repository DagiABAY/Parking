class Payment {
  final String id;
  final double amount;
  final String status;
  final String method;
  final DateTime? paidAt;

  const Payment({
    required this.id,
    required this.amount,
    required this.status,
    required this.method,
    required this.paidAt,
  });

  String get methodLabel {
    switch (method.toUpperCase()) {
      case 'MOBILE_APP':
        return 'Mobile App';
      case 'CARD':
        return 'Card';
      case 'CASH':
        return 'Cash';
      default:
        return method;
    }
  }

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] as String,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      status: (json['status'] ?? '') as String,
      method: (json['method'] ?? '') as String,
      paidAt: json['paidAt'] != null ? DateTime.tryParse(json['paidAt'] as String) : null,
    );
  }
}
