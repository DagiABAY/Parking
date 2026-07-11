import '../core/api/api_client.dart';
import '../core/constants/app_constants.dart';
import '../models/parking_history_model.dart';

class HistoryService {
  final ApiClient _apiClient = ApiClient.instance;

  Future<List<ParkingHistory>> getParkingHistory() async {
    final response = await _apiClient.get(ApiConstants.sessionHistory);
    final data = response.data as List<dynamic>;
    return data
        .map((json) => ParkingHistory.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
