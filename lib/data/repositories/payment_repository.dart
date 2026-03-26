import '../datasources/services/payment_service.dart';

abstract class PaymentRepository {
  Future<PaymentLinkResponse> createPaymentLink({
    required double amount,
    required String description,
    String? returnUrl,
  });

  Future<PaymentLinkResponse> getPaymentLink(String linkId);
}

class PaymentRepositoryImpl implements PaymentRepository {
  final PayMongoService _paymentService;

  PaymentRepositoryImpl(this._paymentService);

  @override
  Future<PaymentLinkResponse> createPaymentLink({
    required double amount,
    required String description,
    String? returnUrl,
  }) async {
    return await _paymentService.createPaymentLink(
      amount: amount,
      description: description,
      returnUrl: returnUrl,
    );
  }

  @override
  Future<PaymentLinkResponse> getPaymentLink(String linkId) async {
    return await _paymentService.getPaymentLink(linkId);
  }
}
