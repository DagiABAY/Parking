import 'package:flutter/foundation.dart';
import '../core/api/api_exceptions.dart';
import '../models/parking_session_model.dart';
import '../services/session_service.dart';

enum SessionLoadState { idle, loading, loaded, empty, error }

class SessionProvider extends ChangeNotifier {
  SessionProvider({SessionService? sessionService})
      : _sessionService = sessionService ?? SessionService();

  final SessionService _sessionService;

  ParkingSession? _currentSession;
  SessionLoadState _state = SessionLoadState.idle;
  bool _isCreating = false;
  String? _errorMessage;

  ParkingSession? get currentSession => _currentSession;
  SessionLoadState get state => _state;
  bool get isCreating => _isCreating;
  bool get isLoading => _state == SessionLoadState.loading;
  bool get hasError => _state == SessionLoadState.error;
  bool get hasActiveSession => _currentSession != null;
  String? get errorMessage => _errorMessage;

  Future<bool> createSession({
    required String parkingLotId,
    required String plateNumber,
  }) async {
    _isCreating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _currentSession = await _sessionService.createSession(
        parkingLotId: parkingLotId,
        plateNumber: plateNumber,
      );
      _state = SessionLoadState.loaded;
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  Future<void> loadCurrentSession() async {
    _state = SessionLoadState.loading;
    _errorMessage = null;
    notifyListeners();
    await _fetchCurrentSession();
  }

  Future<void> refresh() async {
    await _fetchCurrentSession();
  }

  Future<void> _fetchCurrentSession() async {
    try {
      final session = await _sessionService.getCurrentSession();
      _currentSession = session;
      _state = session == null ? SessionLoadState.empty : SessionLoadState.loaded;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _state = SessionLoadState.error;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      _state = SessionLoadState.error;
    } finally {
      notifyListeners();
    }
  }

  void clearSession() {
    _currentSession = null;
    _state = SessionLoadState.idle;
    notifyListeners();
  }
}
