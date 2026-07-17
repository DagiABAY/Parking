import 'package:flutter/foundation.dart';
import '../models/attendant_session_model.dart';
import '../services/attendant_session_service.dart';

enum SessionsState { initial, loading, loaded, error }

/// Status filter options for the "All Sessions" view.
/// [SessionStatusFilter.all] means no filtering by status.
enum SessionStatusFilter { all, pending, active, completed, rejected }

extension SessionStatusFilterX on SessionStatusFilter {
  String get label {
    switch (this) {
      case SessionStatusFilter.all:
        return 'All';
      case SessionStatusFilter.pending:
        return 'Pending';
      case SessionStatusFilter.active:
        return 'Active';
      case SessionStatusFilter.completed:
        return 'Completed';
      case SessionStatusFilter.rejected:
        return 'Rejected';
    }
  }

  String? get apiStatus {
    switch (this) {
      case SessionStatusFilter.all:
        return null;
      case SessionStatusFilter.pending:
        return 'PENDING';
      case SessionStatusFilter.active:
        return 'ACTIVE';
      case SessionStatusFilter.completed:
        return 'COMPLETED';
      case SessionStatusFilter.rejected:
        return 'REJECTED';
    }
  }
}

class SessionsProvider extends ChangeNotifier {
  final AttendantSessionService _sessionService;

  SessionsProvider(this._sessionService);

  SessionsState _state = SessionsState.initial;
  List<AttendantSessionModel> _sessions = [];
  String? _errorMessage;
  bool _isRefreshing = false;
  String _searchQuery = '';
  SessionStatusFilter _statusFilter = SessionStatusFilter.all;

  SessionsState get state => _state;
  String? get errorMessage => _errorMessage;
  bool get isRefreshing => _isRefreshing;
  String get searchQuery => _searchQuery;
  SessionStatusFilter get statusFilter => _statusFilter;

  List<AttendantSessionModel> get sessions {
    Iterable<AttendantSessionModel> result = _sessions;

    final apiStatus = _statusFilter.apiStatus;
    if (apiStatus != null) {
      result = result.where((s) => s.status.toUpperCase() == apiStatus);
    }

    final query = _searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result.where((s) =>
          s.plateNumber.toLowerCase().contains(query) ||
          s.parkingLotName.toLowerCase().contains(query));
    }

    return result.toList();
  }

  /// Quick counts per status, computed from the currently loaded (unfiltered
  /// by status) list, useful for badges on the filter chips.
  int countFor(SessionStatusFilter filter) {
    final apiStatus = filter.apiStatus;
    if (apiStatus == null) return _sessions.length;
    return _sessions.where((s) => s.status.toUpperCase() == apiStatus).length;
  }

  Future<void> loadSessions() async {
    _state = SessionsState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _sessions = await _sessionService.fetchAllSessions();
      _state = SessionsState.loaded;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _state = SessionsState.error;
    }

    notifyListeners();
  }

  Future<void> refresh() async {
    _isRefreshing = true;
    notifyListeners();

    try {
      _sessions = await _sessionService.fetchAllSessions();
      _state = SessionsState.loaded;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      if (_sessions.isEmpty) {
        _state = SessionsState.error;
      }
    }

    _isRefreshing = false;
    notifyListeners();
  }

  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(SessionStatusFilter filter) {
    _statusFilter = filter;
    notifyListeners();
  }
}
