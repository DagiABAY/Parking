import 'package:flutter/foundation.dart';
import '../core/utils/jwt_utils.dart';
import '../models/auth_response_model.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final StorageService _storageService;

  AuthProvider({
    required AuthService authService,
    required StorageService storageService,
  })  : _authService = authService,
        _storageService = storageService;

  AuthStatus _status = AuthStatus.unknown;
  bool _isLoading = false;
  bool _isRestoring = false;
  String? _errorMessage;
  String _attendantName = 'Attendant';

  AuthStatus get status => _status;
  bool get isLoading => _isLoading;
  bool get isRestoring => _isRestoring;
  String? get errorMessage => _errorMessage;
  String get attendantName => _attendantName;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  /// Checks for a stored token on app startup and updates [status]
  /// accordingly. Called once from the splash screen.
  Future<void> restoreSession() async {
    _isRestoring = true;
    notifyListeners();

    final token = await _storageService.getAccessToken();
    if (token != null && token.isNotEmpty) {
      _attendantName = JwtUtils.extractName(token) ?? 'Attendant';
      _status = AuthStatus.authenticated;
    } else {
      _status = AuthStatus.unauthenticated;
    }

    _isRestoring = false;
    notifyListeners();
  }

  Future<bool> login({
    required String phoneNumber,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final AuthResponse response = await _authService.login(
        phoneNumber: phoneNumber,
        password: password,
      );

      await _storageService.saveTokens(
        accessToken: response.accessToken,
        refreshToken: response.refreshToken,
      );

      _attendantName =
          JwtUtils.extractName(response.accessToken) ?? 'Attendant';
      _status = AuthStatus.authenticated;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _status = AuthStatus.unauthenticated;
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _storageService.clearTokens();
    _status = AuthStatus.unauthenticated;
    _attendantName = 'Attendant';
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
