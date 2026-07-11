import '../core/api/api_client.dart';
import '../core/api/api_exceptions.dart';
import '../core/constants/app_constants.dart';
import '../models/parking_session_model.dart';

class SessionService {
  final ApiClient _apiClient = ApiClient.instance;

  Future<ParkingSession> createSession({
    required String parkingLotId,
    required String plateNumber,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.sessions,
      data: {
        'parkingLotId': parkingLotId,
        'plateNumber': plateNumber,
      },
    );

    return ParkingSession.fromJson(response.data as Map<String, dynamic>);
  }

  /// Returns null when the driver has no active session (404).
  Future<ParkingSession?> getCurrentSession() async {
    try {
      final response = await _apiClient.get(ApiConstants.currentSession);
      return ParkingSession.fromJson(response.data as Map<String, dynamic>);
    } on ApiException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }
}
