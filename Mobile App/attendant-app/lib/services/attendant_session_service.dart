import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../models/attendant_session_model.dart';
import 'api_client.dart';

class AttendantSessionService {
  final ApiClient _apiClient;

  AttendantSessionService(this._apiClient);

  Future<List<AttendantSessionModel>> fetchPendingRequests() async {
    return _fetchSessions(ApiConstants.pendingSessions);
  }

  Future<List<AttendantSessionModel>> fetchAllSessions() async {
    return _fetchSessions(ApiConstants.allSessions);
  }

  Future<List<AttendantSessionModel>> _fetchSessions(String endpoint) async {
    try {
      final response = await _apiClient.dio.get(endpoint);
      final data = response.data as List<dynamic>;
      return data
          .map((e) => AttendantSessionModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(_resolveErrorMessage(e));
    }
  }

  Future<AttendantSessionModel> approveRequest(String sessionId) async {
    try {
      final response = await _apiClient.dio
          .post(ApiConstants.approveSession(sessionId));
      return AttendantSessionModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw Exception(_resolveErrorMessage(e));
    }
  }

  Future<void> rejectRequest(String sessionId) async {
    try {
      await _apiClient.dio.post(ApiConstants.rejectSession(sessionId));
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

    return 'Something went wrong. Please try again.';
  }
}
