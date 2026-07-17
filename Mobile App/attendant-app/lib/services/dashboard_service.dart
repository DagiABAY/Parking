import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../models/dashboard_model.dart';
import 'api_client.dart';

class DashboardService {
  final ApiClient _apiClient;

  DashboardService(this._apiClient);

  Future<DashboardModel> fetchDashboard() async {
    try {
      final response = await _apiClient.dio.get(ApiConstants.dashboard);
      return DashboardModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw Exception(_resolveErrorMessage(e));
    }
  }

  String _resolveErrorMessage(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return 'Unable to connect. Please check your internet connection.';
    }

    final data = e.response?.data;
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }

    return 'Could not load your dashboard. Please try again.';
  }
}
