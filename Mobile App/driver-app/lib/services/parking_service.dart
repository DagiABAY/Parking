import '../core/api/api_client.dart';
import '../core/constants/app_constants.dart';
import '../models/parking_lot_model.dart';

class ParkingService {
  final ApiClient _apiClient = ApiClient.instance;

  Future<List<ParkingLot>> getParkingLots() async {
    final response = await _apiClient.get(ApiConstants.parkingLots);
    final data = response.data as List<dynamic>;
    return data
        .map((json) => ParkingLot.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
