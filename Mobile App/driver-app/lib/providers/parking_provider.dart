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

  /// Resolves a parking lot by id, as scanned from a QR code.
  ///
  /// Returns the lot from the already-loaded list if present, otherwise
  /// fetches it directly from the API. Returns null if the lot doesn't
  /// exist (404). Any other failure is rethrown as an [ApiException] so
  /// the caller can surface a message.
  Future<ParkingLot?> fetchParkingLotById(String id) async {
    final cached = findById(id);
    if (cached != null) return cached;

    try {
      return await _parkingService.parkingLotById(id);
    } on ApiException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    } catch (_) {
      throw const ApiException('Something went wrong. Please try again.');
    }
  }

  final Map<String, List<String>> _imageCache = {};


  Future<List<String>> fetchImagesForLot(ParkingLot lot) async {
    if (lot.imageUrls.isNotEmpty) return lot.imageUrls;

    final cached = _imageCache[lot.id];
    if (cached != null) return cached;

    try {
      final images = await _parkingService.getParkingLotImages(lot.id);
      _imageCache[lot.id] = images;
      return images;
    } catch (_) {
      return const [];
    }
  }
}
