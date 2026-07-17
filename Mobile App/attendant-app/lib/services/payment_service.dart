import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../models/payment_model.dart';
import 'api_client.dart';

class PaymentService {
  final ApiClient _apiClient;

  PaymentService(this._apiClient);

  Future<List<PaymentModel>> fetchPaidPayments() async {
    try {
      final response = await _apiClient.dio.get(ApiConstants.paidPayments);
      final data = response.data as List<dynamic>;
      return data
          .map((e) => PaymentModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(_resolveErrorMessage(e));
    }
  }

  Future<void> confirmExit(String paymentId) async {
    try {
      await _apiClient.dio.post(ApiConstants.confirmExit(paymentId));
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