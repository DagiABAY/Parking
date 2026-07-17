import 'package:flutter/foundation.dart';
import '../models/attendant_session_model.dart';
import '../services/attendant_session_service.dart';

enum PendingRequestsState { initial, loading, loaded, error }

class PendingRequestsProvider extends ChangeNotifier {
  final AttendantSessionService _sessionService;

  PendingRequestsProvider(this._sessionService);

  PendingRequestsState _state = PendingRequestsState.initial;
  List<AttendantSessionModel> _requests = [];
  String? _errorMessage;
  bool _isRefreshing = false;
  String _searchQuery = '';
  final Set<String> _processingIds = {};

  PendingRequestsState get state => _state;
  String? get errorMessage => _errorMessage;
  bool get isRefreshing => _isRefreshing;
  String get searchQuery => _searchQuery;

  bool isProcessing(String sessionId) => _processingIds.contains(sessionId);

  List<AttendantSessionModel> get requests {
    if (_searchQuery.trim().isEmpty) return _requests;

    final query = _searchQuery.trim().toLowerCase();
    return _requests.where((request) {
      return request.plateNumber.toLowerCase().contains(query) ||
          request.parkingLotName.toLowerCase().contains(query);
    }).toList();
  }

  /// Initial load - shows full skeleton state.
  Future<void> loadPendingRequests() async {
    _state = PendingRequestsState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _requests = await _sessionService.fetchPendingRequests();
      _state = PendingRequestsState.loaded;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _state = PendingRequestsState.error;
    }

    notifyListeners();
  }

  /// Pull-to-refresh - keeps existing data on screen while fetching, and
  /// only surfaces an error if there is no cached data to fall back on.
  Future<void> refresh() async {
    _isRefreshing = true;
    notifyListeners();

    try {
      _requests = await _sessionService.fetchPendingRequests();
      _state = PendingRequestsState.loaded;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      if (_requests.isEmpty) {
        _state = PendingRequestsState.error;
      }
    }

    _isRefreshing = false;
    notifyListeners();
  }

  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Approves the request and removes it from the local list on success.
  /// Throws an Exception (with a user-friendly message) on failure so the
  /// UI can surface it in a snackbar.
  Future<void> approveRequest(String sessionId) async {
    _processingIds.add(sessionId);
    notifyListeners();

    try {
      await _sessionService.approveRequest(sessionId);
      _requests.removeWhere((r) => r.id == sessionId);
    } finally {
      _processingIds.remove(sessionId);
      notifyListeners();
    }
  }

  /// Rejects the request and removes it from the local list on success.
  /// Throws an Exception (with a user-friendly message) on failure so the
  /// UI can surface it in a snackbar.
  Future<void> rejectRequest(String sessionId) async {
    _processingIds.add(sessionId);
    notifyListeners();

    try {
      await _sessionService.rejectRequest(sessionId);
      _requests.removeWhere((r) => r.id == sessionId);
    } finally {
      _processingIds.remove(sessionId);
      notifyListeners();
    }
  }
}
