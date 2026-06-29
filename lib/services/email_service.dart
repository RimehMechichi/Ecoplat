import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class EmailConfigurationException implements Exception {
  final String message;
  const EmailConfigurationException(this.message);
  @override
  String toString() => message;
}

class EmailRouteMissingException implements Exception {
  final String message;
  const EmailRouteMissingException(this.message);
  @override
  String toString() => message;
}

class PasswordResetEmailResult {
  final bool sent;
  final String message;
  const PasswordResetEmailResult({required this.sent, required this.message});
}

class EmailService {
  static String get _wordPressSiteBaseUrl {
    final configured = dotenv.env['API_URL_WP']?.trim();
    var baseUrl = configured != null && configured.isNotEmpty
        ? configured
        : 'https://ecoplat.tn';

    while (baseUrl.endsWith('/')) {
      baseUrl = baseUrl.substring(0, baseUrl.length - 1);
    }

    final wpJsonIndex = baseUrl.indexOf('/wp-json');
    if (wpJsonIndex != -1) {
      baseUrl = baseUrl.substring(0, wpJsonIndex);
    }

    return baseUrl;
  }

  static Uri _wordPressRestUri(String path) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$_wordPressSiteBaseUrl/wp-json$normalizedPath');
  }

  // ──────────────────────────────────────────────────────────────────────────
  // SEND WELCOME EMAIL (WordPress only)
  // ──────────────────────────────────────────────────────────────────────────

  static Future<void> sendWelcomeEmail({
    required String toEmail,
    required String userName,
    String? token,
  }) async {
    _log('👋 Sending welcome email to: $toEmail');

    if (token == null || token.isEmpty) {
      _log('⚠️ No token provided, skipping welcome email');
      return;
    }

    try {
      await _sendWordPressWelcomeEmail(token: token, userName: userName);
      _log('✅ Welcome email sent via WordPress');
    } catch (e) {
      _logError('Welcome email failed', e);
      rethrow;
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // SEND FORGOT PASSWORD EMAIL (WordPress only)
  // ──────────────────────────────────────────────────────────────────────────

  static Future<PasswordResetEmailResult> sendForgotPasswordEmail({
    required String toEmail,
    String? userName,
  }) async {
    _log('🔐 Sending password reset email to: $toEmail');
    _log('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      // Try WordPress REST API
      _log('📡 Attempting WordPress REST API...');
      final result = await _sendMobilePasswordResetEmail(toEmail: toEmail);
      _log('✅ Password reset email sent via WordPress');
      return result;
    } catch (e) {
      _logError('WordPress password reset failed', e);
      return const PasswordResetEmailResult(
        sent: false,
        message:
            'Impossible d\'envoyer l\'email de réinitialisation. Veuillez vérifier votre adresse email.',
      );
    }
  }

  // ──────────────────────────────────────────────────────────────────────────
  // WORDPRESS REST API METHODS
  // ──────────────────────────────────────────────────────────────────────────

  static Future<void> _sendWordPressWelcomeEmail({
    required String token,
    required String userName,
  }) async {
    final url = _wordPressRestUri('/ecoplat/v1/mail/welcome');
    _log('📡 POST to: $url');

    final response = await http
        .post(
          url,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({'user_name': userName}),
        )
        .timeout(const Duration(seconds: 15));

    _log('📥 Status: ${response.statusCode}');
    _log('📥 Body: ${response.body}');

    if (response.statusCode == 404 && response.body.contains('rest_no_route')) {
      throw const EmailRouteMissingException(
        'Welcome email route is not installed.',
      );
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Welcome email failed: ${response.statusCode} - ${response.body}',
      );
    }
  }

  static Future<PasswordResetEmailResult> _sendMobilePasswordResetEmail({
    required String toEmail,
  }) async {
    final url = _wordPressRestUri('/mobile/v1/lost-password');
    _log('📡 POST to: $url');

    final response = await http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'user_login': toEmail}),
        )
        .timeout(const Duration(seconds: 15));

    _log('📥 Status: ${response.statusCode}');
    _log('📥 Body: ${response.body}');

    if (response.statusCode == 404 && response.body.contains('rest_no_route')) {
      throw const EmailRouteMissingException(
        'Password reset route is not installed. Please install the Ecoplat Mail API plugin.',
      );
    }

    if (response.statusCode == 200) {
      final decoded = _decodeResponseBody(response.body);
      final message =
          _messageValue(decoded) ??
          'Si ce compte existe, un email de réinitialisation a été envoyé.';
      return PasswordResetEmailResult(sent: true, message: message);
    }

    // Try to parse error message from response
    String errorMessage = 'Status ${response.statusCode}';
    try {
      final data = jsonDecode(response.body);
      if (data is Map) {
        errorMessage =
            data['message'] ?? data['error'] ?? data['code'] ?? errorMessage;
      }
    } catch (_) {}

    throw Exception('Password reset failed: $errorMessage');
  }

  // ──────────────────────────────────────────────────────────────────────────
  // HELPER METHODS
  // ──────────────────────────────────────────────────────────────────────────

  static void _log(String message) {
    if (kDebugMode) {
      debugPrint('📧 [EmailService] $message');
    }
  }

  static void _logError(String message, [dynamic error]) {
    if (kDebugMode) {
      debugPrint('❌ [EmailService ERROR] $message');
      if (error != null) {
        debugPrint('   Details: $error');
      }
    }
  }

  static Map<String, dynamic>? _decodeResponseBody(String body) {
    if (body.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  static String? _messageValue(Map<String, dynamic>? data) {
    if (data == null) return null;

    for (final key in ['message', 'msg', 'success', 'status', 'description']) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }

    return null;
  }
}
