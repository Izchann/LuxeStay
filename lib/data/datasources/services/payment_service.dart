import 'package:http/http.dart' as http;
import 'dart:convert' show jsonDecode, jsonEncode, utf8;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:hotel_reservation_app/core/constants/app_config.dart';
import 'package:hotel_reservation_app/core/utils/exceptions.dart';

class PayMongoService {
  final String _apiUrl = AppConfig.payMongoApiUrl;
  final String _apiKey = AppConfig.payMongoSecretKey;

  /// Create payment link for GCash
  /// Returns a [PaymentLinkResponse] with checkout URL
  Future<PaymentLinkResponse> createPaymentLink({
    required double amount,
    required String description,
    String? returnUrl,
  }) async {
    try {
      // Convert amount to centavos (smallest unit - multiply by 100)
      final amountInCentavos = (amount * 100).toInt();

      if (amountInCentavos < AppConfig.minPaymentAmount ||
          amountInCentavos > AppConfig.maxPaymentAmount) {
        throw PaymentException(
          message: 'Amount is outside allowed range',
        );
      }

      final attributes = {
        'amount': amountInCentavos,
        'description': description,
        'currency': 'PHP',
      };

      // Add return URL if provided
      if (returnUrl != null) {
        attributes['redirect'] = {
          'success': returnUrl,
          'failed': returnUrl,
        };
      }

      final body = {
        'data': {
          'attributes': attributes,
        }
      };

      final response = await http
          .post(
            Uri.parse('$_apiUrl/links'),
            headers: _getHeaders(),
            body: jsonEncode(body),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw TimeoutException(message: 'Payment link creation timeout');
            },
          );

      debugPrint('PayMongo Response Status: ${response.statusCode}');
      debugPrint('PayMongo Response Body: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return PaymentLinkResponse.fromJson(jsonResponse);
      } else {
        // Try to parse error details from response
        String errorMessage = 'Failed to create payment link';
        try {
          final jsonResponse = jsonDecode(response.body);
          errorMessage = jsonResponse['errors']?[0]?['detail'] ??
              jsonResponse['message'] ??
              'Error ${response.statusCode}';
        } catch (_) {
          errorMessage = 'Error ${response.statusCode}: ${response.body}';
        }
        throw PaymentException(message: errorMessage);
      }
    } on PaymentException {
      rethrow;
    } on TimeoutException {
      rethrow;
    } catch (e) {
      throw PaymentException(
        message: 'Error creating payment link: ${e.toString()}',
      );
    }
  }

  /// Retrieve payment link details
  Future<PaymentLinkResponse> getPaymentLink(String linkId) async {
    try {
      final response = await http
          .get(
            Uri.parse('$_apiUrl/links/$linkId'),
            headers: _getHeaders(),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw TimeoutException(message: 'Fetch payment link timeout');
            },
          );

      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        return PaymentLinkResponse.fromJson(jsonResponse);
      } else {
        throw PaymentException(
          message: 'Failed to fetch payment link: ${response.statusCode}',
        );
      }
    } on PaymentException {
      rethrow;
    } catch (e) {
      throw PaymentException(
        message: 'Error fetching payment link: ${e.toString()}',
      );
    }
  }

  /// Get authorization headers with Basic Auth
  Map<String, String> _getHeaders() {
    // For production, use API key
    // The secret key MUST be stored securely on backend and never exposed
    // Frontend should use a public key or backend endpoint
    final credentials = '$_apiKey:';
    final bytes = utf8.encode(credentials);
    final base64String = base64Encode(bytes);

    return {
      'Authorization': 'Basic $base64String',
      'Content-Type': 'application/json',
    };
  }
}

String base64Encode(List<int> bytes) {
  const chars =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
  final result = StringBuffer();

  for (var i = 0; i < bytes.length; i += 3) {
    final b1 = bytes[i];
    final b2 = i + 1 < bytes.length ? bytes[i + 1] : 0;
    final b3 = i + 2 < bytes.length ? bytes[i + 2] : 0;

    final num = (b1 << 16) | (b2 << 8) | b3;

    result.write(chars[(num >> 18) & 0x3f]);
    result.write(chars[(num >> 12) & 0x3f]);
    if (i + 1 < bytes.length) result.write(chars[(num >> 6) & 0x3f]);
    if (i + 2 < bytes.length) result.write(chars[num & 0x3f]);
  }

  final padding = 4 - (result.length % 4);
  if (padding < 4) {
    for (var i = 0; i < padding; i++) {
      result.write('=');
    }
  }

  return result.toString();
}

class PaymentLinkResponse {
  final String id;
  final String state; // 'active' or 'inactive'
  final int amount;
  final String currency;
  final String description;
  final String checkoutUrl;
  final String? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  PaymentLinkResponse({
    required this.id,
    required this.state,
    required this.amount,
    required this.currency,
    required this.description,
    required this.checkoutUrl,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory PaymentLinkResponse.fromJson(Map<String, dynamic> json) {
    try {
      final data = json['data'];
      if (data == null) throw Exception('Missing data field in response');
      
      final attributes = data['attributes'];
      if (attributes == null) throw Exception('Missing attributes field in response');

      final String id = (data['id'] ?? '').toString();
      final String state = (attributes['state'] ?? 'active').toString();
      final int amount = _toInt(attributes['amount'] ?? 0);
      final String currency = (attributes['currency'] ?? 'PHP').toString();
      final String description = (attributes['description'] ?? '').toString();
      final String checkoutUrl = (attributes['checkout_url'] ?? '').toString();
      final String? status = attributes['status']?.toString();

      DateTime? createdAt;
      if (attributes['created_at'] != null) {
        try {
          createdAt = DateTime.parse(attributes['created_at'].toString());
        } catch (_) {}
      }

      DateTime? updatedAt;
      if (attributes['updated_at'] != null) {
        try {
          updatedAt = DateTime.parse(attributes['updated_at'].toString());
        } catch (_) {}
      }

      return PaymentLinkResponse(
        id: id,
        state: state,
        amount: amount,
        currency: currency,
        description: description,
        checkoutUrl: checkoutUrl,
        status: status,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );
    } catch (e) {
      debugPrint('Error parsing PaymentLinkResponse: $e');
      debugPrint('Raw JSON: $json');
      rethrow;
    }
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  double get amountInPHP => amount / 100.0;

  bool get isPaid => status == 'paid';
  bool get isActive => state == 'active';
}
