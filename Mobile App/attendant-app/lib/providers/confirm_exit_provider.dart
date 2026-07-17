import 'package:flutter/foundation.dart';
import '../models/payment_model.dart';
import '../services/payment_service.dart';

enum ConfirmExitState { initial, loading, loaded, error }

class ConfirmExitProvider extends ChangeNotifier {
  final PaymentService _paymentService;

  ConfirmExitProvider(this._paymentService);

  ConfirmExitState _state = ConfirmExitState.initial;
  List<PaymentModel> _payments = [];
  String? _errorMessage;
  bool _isRefreshing = false;
  String _searchQuery = '';
  final Set<String> _processingIds = {};

  ConfirmExitState get state => _state;
  String? get errorMessage => _errorMessage;
  bool get isRefreshing => _isRefreshing;
  String get searchQuery => _searchQuery;

  bool isProcessing(String paymentId) => _processingIds.contains(paymentId);

  List<PaymentModel> get payments {
    if (_searchQuery.trim().isEmpty) return _payments;

    final query = _searchQuery.trim().toLowerCase();
    return _payments.where((p) {
      return p.plateNumber.toLowerCase().contains(query) ||
          p.parkingLotName.toLowerCase().contains(query);
    }).toList();
  }

  /// Initial load - shows full skeleton state.
  Future<void> loadPayments() async {
    _state = ConfirmExitState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _payments = await _paymentService.fetchPaidPayments();
      _state = ConfirmExitState.loaded;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _state = ConfirmExitState.error;
    }

    notifyListeners();
  }

  /// Pull-to-refresh - keeps existing data on screen while fetching, and
  /// only surfaces an error if there is no cached data to fall back on.
  Future<void> refresh() async {
    _isRefreshing = true;
    notifyListeners();

    try {
      _payments = await _paymentService.fetchPaidPayments();
      _state = ConfirmExitState.loaded;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      if (_payments.isEmpty) {
        _state = ConfirmExitState.error;
      }
    }

    _isRefreshing = false;
    notifyListeners();
  }

  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /// Confirms the vehicle exit and removes it from the local list on
  /// success. Throws an Exception (with a user-friendly message) on
  /// failure so the UI can surface it.
  Future<void> confirmExit(String paymentId) async {
    _processingIds.add(paymentId);
    notifyListeners();

    try {
      await _paymentService.confirmExit(paymentId);
      _payments.removeWhere((p) => p.paymentId == paymentId);
    } finally {
      _processingIds.remove(paymentId);
      notifyListeners();
    }
  }
}