import 'package:flutter/foundation.dart';
import '../models/dashboard_model.dart';
import '../services/dashboard_service.dart';

enum DashboardState { initial, loading, loaded, error }

class DashboardProvider extends ChangeNotifier {
  final DashboardService _dashboardService;

  DashboardProvider(this._dashboardService);

  DashboardState _state = DashboardState.initial;
  DashboardModel? _dashboard;
  String? _errorMessage;
  bool _isRefreshing = false;

  DashboardState get state => _state;
  DashboardModel? get dashboard => _dashboard;
  String? get errorMessage => _errorMessage;
  bool get isRefreshing => _isRefreshing;

  /// Initial load - shows full skeleton state.
  Future<void> loadDashboard() async {
    _state = DashboardState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _dashboard = await _dashboardService.fetchDashboard();
      _state = DashboardState.loaded;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _state = DashboardState.error;
    }

    notifyListeners();
  }

  /// Pull-to-refresh / manual refresh - keeps existing data on screen
  /// while fetching, and only surfaces an error if there is no cached
  /// data to fall back on.
  Future<void> refresh() async {
    _isRefreshing = true;
    notifyListeners();

    try {
      _dashboard = await _dashboardService.fetchDashboard();
      _state = DashboardState.loaded;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      if (_dashboard == null) {
        _state = DashboardState.error;
      }
    }

    _isRefreshing = false;
    notifyListeners();
  }
}
