import '../core/api/api_client.dart';
import '../core/constants/app_constants.dart';
import '../models/payment_model.dart';
import '../models/payment_preview_model.dart';

class PaymentService {
  final ApiClient _apiClient = ApiClient.instance;

  Future<PaymentPreview> previewPayment() async {
    final response = await _apiClient.post(ApiConstants.paymentPreview);
    return PaymentPreview.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Payment> pay() async {
    final response = await _apiClient.post(ApiConstants.pay);
    return Payment.fromJson(response.data as Map<String, dynamic>);
  }
}
