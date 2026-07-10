class ApiConstants {
  ApiConstants._();

  // Update this to point at your Spring Boot backend.
  // Use 10.0.2.2 instead of localhost when testing on the Android emulator.
  static const String baseUrl = 'http://localhost:8080/api';

  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String parkingLots = '/driver/parking-lots';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
}

class StorageKeys {
  StorageKeys._();

  static const String accessToken = 'access_token';
  static const String refreshToken = 'refresh_token';
}

class AppStrings {
  AppStrings._();

  static const String appName = 'ParkEase Driver';
}
