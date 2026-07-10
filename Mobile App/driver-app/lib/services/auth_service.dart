import '../core/api/api_client.dart';
import '../core/constants/app_constants.dart';
import '../models/auth_response_model.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient.instance;

  Future<AuthResponseModel> login({
    required String phoneNumber,
    required String password,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.login,
      data: {
        'phoneNumber': phoneNumber,
        'password': password,
      },
    );

    return AuthResponseModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AuthResponseModel> register({
    required String fullName,
    required String phoneNumber,
    required String password,
  }) async {
    final response = await _apiClient.post(
      ApiConstants.register,
      data: {
        'fullName': fullName,
        'phoneNumber': phoneNumber,
        'password': password,
      },
    );

    return AuthResponseModel.fromJson(response.data as Map<String, dynamic>);
  }
}
