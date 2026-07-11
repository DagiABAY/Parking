import 'package:flutter/foundation.dart';
import '../core/api/api_exceptions.dart';
import '../models/payment_model.dart';
import '../models/payment_preview_model.dart';
import '../services/payment_service.dart';

enum PaymentPreviewState { idle, loading, loaded, error }

class PaymentProvider extends ChangeNotifier {
  PaymentProvider({PaymentService? paymentService})
      : _paymentService = paymentService ?? PaymentService();

  final PaymentService _paymentService;

  PaymentPreview? _preview;
  Payment? _latestPayment;
  PaymentPreviewState _previewState = PaymentPreviewState.idle;
  bool _isPaying = false;
  String? _errorMessage;

  PaymentPreview? get preview => _preview;
  Payment? get latestPayment => _latestPayment;
  PaymentPreviewState get previewState => _previewState;
  bool get isLoadingPreview => _previewState == PaymentPreviewState.loading;
  bool get isPaying => _isPaying;
  String? get errorMessage => _errorMessage;

  Future<void> loadPreview() async {
    _previewState = PaymentPreviewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _preview = await _paymentService.previewPayment();
      _previewState = PaymentPreviewState.loaded;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _previewState = PaymentPreviewState.error;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      _previewState = PaymentPreviewState.error;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> confirmPayment() async {
    _isPaying = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _latestPayment = await _paymentService.pay();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Something went wrong. Please try again.';
      return false;
    } finally {
      _isPaying = false;
      notifyListeners();
    }
  }

  void reset() {
    _preview = null;
    _latestPayment = null;
    _previewState = PaymentPreviewState.idle;
    _errorMessage = null;
    notifyListeners();
  }
}
