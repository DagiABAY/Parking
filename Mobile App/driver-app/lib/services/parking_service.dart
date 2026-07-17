import 'package:dio/dio.dart';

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

  Future<ParkingLot> parkingLotById(String id) async {
    try {
      final response = await _apiClient.get(ApiConstants.parkingLotById(id));
      return ParkingLot.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw Exception(e);
    }
  }

  /// Fetches image URLs for a lot from a dedicated endpoint, for backends
  /// that don't embed images directly on the parking lot payload.
  ///
  /// Tolerant of a few common response shapes:
  /// - `["url1", "url2", "url3"]`
  /// - `{"images": ["url1", "url2", "url3"]}`
  /// - `[{"url": "..."}, {"url": "..."}]`
  Future<List<String>> getParkingLotImages(String id) async {
    final response = await _apiClient.get(ApiConstants.parkingLotImages(id));
    final data = response.data;

    final list = data is List
        ? data
        : data is Map<String, dynamic>
            ? (data['images'] ?? data['imageUrls'] ?? data['photos'])
            : null;

    if (list is! List) return const [];

    return list
        .map((entry) {
          if (entry is String) return entry;
          if (entry is Map) {
            return (entry['url'] ?? entry['imageUrl'] ?? entry['path'])
                ?.toString();
          }
          return null;
        })
        .whereType<String>()
        .where((url) => url.isNotEmpty)
        .toList();
  }
}
