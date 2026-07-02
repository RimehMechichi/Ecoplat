import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../core/constants/app_constants.dart';

class PaymentException implements Exception {
  final String message;
  const PaymentException(this.message);

  @override
  String toString() => message;
}

class PaymentSession {
  final String paymentRef;
  final Uri payUrl;

  const PaymentSession({required this.paymentRef, required this.payUrl});

  factory PaymentSession.fromJson(Map<String, dynamic> json) {
    final payload = _payload(json);
    final paymentRef =
        _firstText(payload, const [
          'payment_ref',
          'paymentRef',
          'payment_id',
          'paymentId',
          'payment_reference',
          'paymentReference',
          'ref',
        ]) ??
        '';
    final payUrlValue =
        _firstText(payload, const [
          'pay_url',
          'payUrl',
          'payment_url',
          'paymentUrl',
          'payment_link',
          'paymentLink',
          'checkout_url',
          'checkoutUrl',
          'redirect_url',
          'redirectUrl',
          'url',
          'link',
        ]) ??
        '';
    final payUrl = Uri.tryParse(payUrlValue);

    if (payUrl == null || !payUrl.hasScheme) {
      throw const PaymentException(
        'Reponse paiement invalide: lien Konnect introuvable.',
      );
    }

    return PaymentSession(paymentRef: paymentRef, payUrl: payUrl);
  }

  static Map<String, dynamic> _payload(Map<String, dynamic> json) {
    for (final key in const ['data', 'payment', 'result', 'response']) {
      final value = json[key];
      if (value is Map<String, dynamic>) return value;
      if (value is Map) return Map<String, dynamic>.from(value);
    }
    return json;
  }

  static String? _firstText(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key]?.toString().trim();
      if (value != null && value.isNotEmpty) return value;
    }
    return null;
  }
}

class PaymentStatus {
  final String status;
  final String message;
  final bool isPaid;

  const PaymentStatus({
    required this.status,
    required this.message,
    required this.isPaid,
  });

  factory PaymentStatus.fromJson(Map<String, dynamic> json) {
    final status = (json['status'] ?? '').toString();
    final paymentStatus = (json['payment_status'] ?? status).toString();
    final normalized = paymentStatus.toLowerCase();
    final isPaid =
        json['paid'] == true ||
        normalized == 'paid' ||
        normalized == 'completed' ||
        normalized == 'success' ||
        normalized == 'done';

    return PaymentStatus(
      status: paymentStatus,
      message: (json['message'] ?? (isPaid ? 'Paiement confirme.' : status))
          .toString(),
      isPaid: isPaid,
    );
  }
}

class PaymentService {
  static String get _wordPressSiteBaseUrl {
    final configured = dotenv.env['API_URL_WP']?.trim();
    var baseUrl = configured != null && configured.isNotEmpty
        ? configured
        : AppConstants.baseUrl.replaceAll('/wp-json', '');

    while (baseUrl.endsWith('/')) {
      baseUrl = baseUrl.substring(0, baseUrl.length - 1);
    }

    final wpJsonIndex = baseUrl.indexOf('/wp-json');
    if (wpJsonIndex != -1) {
      baseUrl = baseUrl.substring(0, wpJsonIndex);
    }

    return baseUrl;
  }

  static Uri _restUri(String path) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$_wordPressSiteBaseUrl/wp-json$normalizedPath');
  }

  Future<PaymentSession> createKonnectPayment({
    required String token,
    required int orderId,
  }) async {
    final response = await http
        .post(
          _restUri('/wc-konnect/v1/init-payment-direct'),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({'order_id': orderId}),
        )
        .timeout(const Duration(seconds: 20));

    final decoded = _decode(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw PaymentException(
        _messageFrom(decoded, statusCode: response.statusCode) ??
            'Impossible de creer la session de paiement (${response.statusCode}).',
      );
    }

    return PaymentSession.fromJson(decoded);
  }

  Future<PaymentStatus> getKonnectPaymentStatus({
    required String token,
    required String paymentRef,
  }) async {
    final response = await http
        .get(
          _restUri('/ecoplat/v1/payments/konnect/status/$paymentRef'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        )
        .timeout(const Duration(seconds: 20));

    final decoded = _decode(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw PaymentException(
        _messageFrom(decoded, statusCode: response.statusCode) ??
            'Impossible de verifier le paiement (${response.statusCode}).',
      );
    }

    return PaymentStatus.fromJson(decoded);
  }

  Map<String, dynamic> _decode(String body) {
    if (body.trim().isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {
      return <String, dynamic>{};
    }
    return <String, dynamic>{};
  }

  String? _messageFrom(Map<String, dynamic> data, {int? statusCode}) {
    if (_isMissingPaymentRoute(data, statusCode: statusCode)) {
      return "Le paiement en ligne n'est pas configure sur le serveur. Verifiez que la route WordPress wc-konnect/v1/init-payment-direct est active ou choisissez le paiement a la livraison.";
    }

    final message = data['message'] ?? data['error'] ?? data['code'];
    final text = _cleanServerMessage(message?.toString());
    if (_isCriticalWordPressError(text)) {
      return "Le module de paiement WordPress a rencontre une erreur critique. Verifiez les logs WordPress/Konnect pour la route wc-konnect/v1/init-payment-direct.";
    }
    return text == null || text.isEmpty ? null : text;
  }

  String? _cleanServerMessage(String? message) {
    final text = message?.trim();
    if (text == null || text.isEmpty) return null;

    return text
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  bool _isCriticalWordPressError(String? message) {
    final text = message?.toLowerCase() ?? '';
    return text.contains('erreur critique') ||
        text.contains('critical error') ||
        text.contains('debugging in wordpress');
  }

  bool _isMissingPaymentRoute(
    Map<String, dynamic> data, {
    required int? statusCode,
  }) {
    final code = data['code']?.toString().toLowerCase() ?? '';
    final message = data['message']?.toString().toLowerCase() ?? '';
    return statusCode == 404 &&
        (code == 'rest_no_route' || message.contains('aucune route'));
  }
}