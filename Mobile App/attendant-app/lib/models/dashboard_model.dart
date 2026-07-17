class DashboardModel {
  final String attendantName;
  final String parkingLotName;
  final String parkingLotLocation;
  final int activeSessions;
  final int pendingApprovals;
  final int pendingExitConfirmations;
  final int todayApproved;
  final int todayCompleted;

  const DashboardModel({
    required this.attendantName,
    required this.parkingLotName,
    required this.parkingLotLocation,
    required this.activeSessions,
    required this.pendingApprovals,
    required this.pendingExitConfirmations,
    required this.todayApproved,
    required this.todayCompleted,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      attendantName: json['attendantName'] as String? ?? 'Attendant',
      parkingLotName: json['parkingLotName'] as String? ?? '-',
      parkingLotLocation: json['parkingLotLocation'] as String? ?? '-',
      activeSessions: json['activeSessions'] as int? ?? 0,
      pendingApprovals: json['pendingApprovals'] as int? ?? 0,
      pendingExitConfirmations: json['pendingExitConfirmations'] as int? ?? 0,
      todayApproved: json['todayApproved'] as int? ?? 0,
      todayCompleted: json['todayCompleted'] as int? ?? 0,
    );
  }
}
