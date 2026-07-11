import 'package:flutter/foundation.dart';
import '../core/api/api_exceptions.dart';
import '../models/parking_history_model.dart';
import '../services/history_service.dart';

enum HistoryLoadState { idle, loading, loaded, error }

class HistoryProvider extends ChangeNotifier {
  HistoryProvider({HistoryService? historyService})
      : _historyService = historyService ?? HistoryService();

  final HistoryService _historyService;

  List<ParkingHistory> _history = [];
  HistoryLoadState _state = HistoryLoadState.idle;
  String? _errorMessage;

  HistoryLoadState get state => _state;
  bool get isLoading => _state == HistoryLoadState.loading;
  bool get hasError => _state == HistoryLoadState.error;
  String? get errorMessage => _errorMessage;

  List<ParkingHistory> get history {
    final sorted = [..._history];
    sorted.sort((a, b) {
      final aTime = a.exitTime ?? a.entryTime ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bTime = b.exitTime ?? b.entryTime ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bTime.compareTo(aTime);
    });
    return sorted;
  }

  Future<void> loadHistory() async {
    _state = HistoryLoadState.loading;
    _errorMessage = null;
    notifyListeners();
    await _fetchHistory();
  }

  Future<void> refresh() async {
    await _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    try {
      _history = await _historyService.getParkingHistory();
      _state = HistoryLoadState.loaded;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _state = HistoryLoadState.error;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      _state = HistoryLoadState.error;
    } finally {
      notifyListeners();
    }
  }
}
