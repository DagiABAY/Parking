import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import '../utils/token_storage.dart';
import 'api_exceptions.dart';

class ApiClient {
  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        contentType: 'application/json',
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (!_isAuthEndpoint(options.path)) {
            final token = await TokenStorage.instance.getAccessToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (DioException error, handler) {
          handler.next(error);
        },
      ),
    );
  }

  static final ApiClient instance = ApiClient._internal();

  late final Dio _dio;

  bool _isAuthEndpoint(String path) {
    return path.contains(ApiConstants.login) || path.contains(ApiConstants.register);
  }

  Future<Response<dynamic>> post(String path, {Map<String, dynamic>? data}) async {
    try {
      return await _dio.post(path, data: data);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  Future<Response<dynamic>> get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      return await _dio.get(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _mapError(e);
    }
  }

  ApiException _mapError(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return const ApiException('Connection timed out. Please try again.');
    }

    if (error.type == DioExceptionType.connectionError) {
      return const ApiException('Unable to reach the server. Check your connection.');
    }

    final statusCode = error.response?.statusCode;
    final data = error.response?.data;

    String message = 'Something went wrong. Please try again.';
    if (data is Map<String, dynamic>) {
      message = (data['message'] ?? data['error'] ?? message).toString();
    }

    if (statusCode == 401) {
      message = 'Invalid phone number or password.';
    } else if (statusCode == 409) {
      message = (data['message'] ?? data['error'] ?? message).toString();
    }

    return ApiException(message, statusCode: statusCode);
  }
}