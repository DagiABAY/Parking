import 'package:flutter/foundation.dart';
import '../core/api/api_exceptions.dart';
import '../models/parking_lot_model.dart';
import '../services/parking_service.dart';

enum ParkingLoadState { idle, loading, loaded, error }

class ParkingProvider extends ChangeNotifier {
  ParkingProvider({ParkingService? parkingService})
      : _parkingService = parkingService ?? ParkingService();

  final ParkingService _parkingService;

  List<ParkingLot> _allLots = [];
  ParkingLoadState _state = ParkingLoadState.idle;
  String? _errorMessage;
  String _searchQuery = '';

  ParkingLoadState get state => _state;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  List<ParkingLot> get parkingLots {
    if (_searchQuery.trim().isEmpty) return _allLots;
    final query = _searchQuery.trim().toLowerCase();
    return _allLots.where((lot) {
      return lot.name.toLowerCase().contains(query) ||
          lot.location.toLowerCase().contains(query) ||
          lot.code.toLowerCase().contains(query);
    }).toList();
  }

  List<ParkingLot> get nearbyPreview => _allLots.take(3).toList();

  bool get isLoading => _state == ParkingLoadState.loading;
  bool get hasError => _state == ParkingLoadState.error;

  Future<void> loadParkingLots() async {
    _state = ParkingLoadState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _allLots = await _parkingService.getParkingLots();
      _state = ParkingLoadState.loaded;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _state = ParkingLoadState.error;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      _state = ParkingLoadState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    try {
      _allLots = await _parkingService.getParkingLots();
      _state = ParkingLoadState.loaded;
      _errorMessage = null;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _state = ParkingLoadState.error;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      _state = ParkingLoadState.error;
    } finally {
      notifyListeners();
    }
  }

  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  ParkingLot? findById(String id) {
    try {
      return _allLots.firstWhere((lot) => lot.id == id);
    } catch (_) {
      return null;
    }
  }
}
