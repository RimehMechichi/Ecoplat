import 'dart:convert';
import 'package:dio/dio.dart';
import '../core/core.dart';
import '../features/auth/models/auth_response.dart';
import '../features/auth/models/signup_form_vendor.dart';
import '../features/customer_features/stores/models/store.dart';
import 'base_service.dart';
import '../features/auth/models/user.dart';

class RegisterResponse {
  final bool success;
  final String message;
  final int userId;
  final String? avatarUrl;

  RegisterResponse({
    required this.success,
    required this.message,
    required this.userId,
    this.avatarUrl,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      userId: json['user_id'] ?? 0,
      avatarUrl: json['avatar_url'],
    );
  }
}

class AuthService extends BaseService {
  AuthService({required super.apiUrl});

  final String googleUrl = 'https://ecoplat.tn/wp-json/v1/google-login';
  final String appleUrl = 'https://ecoplat.tn/wp-json/v1/apple-login';

  // ── JWT payload decoder ────────────────────────────────────────────────────
  Map<String, dynamic>? _decodeJwtPayload(String payload) {
    try {
      String normalized = payload.replaceAll('-', '+').replaceAll('_', '/');
      while (normalized.length % 4 != 0) normalized += '=';
      final decoded = utf8.decode(base64.decode(normalized));
      final parsed = json.decode(decoded);
      return parsed is Map<String, dynamic> ? parsed : null;
    } catch (e) {
      logger.e('Error decoding JWT: $e');
      return null;
    }
  }

  // ── ✅ NEW: Get user profile with force refresh support ──────────────────
  Future<User> getUserProfile(
    int userId,
    String token, {
    bool forceRefresh = false,
  }) async {
    try {
      // Add cache-busting parameter if forceRefresh is true
      final queryParams = forceRefresh
          ? {
              '_': DateTime.now().millisecondsSinceEpoch.toString(),
              'context': 'edit',
            }
          : {'context': 'edit'};

      final response = await get(
        '/wp/v2/users/me',
        token: token,
        queryParameters: queryParams,
      );

      logger.d('getUserProfile response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        return User.fromJson(response.data as Map<String, dynamic>);
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: 'Failed to load user profile',
        statusCode: 500,
      );
    }
  }

  // ── Store lookup ───────────────────────────────────────────────────────────
  Future<Store> getStoreById(int storeId) async {
    try {
      final response = await get(
        'https://ecoplat.tn/wp-json/dokan/v1/stores/$storeId',
      );
      if (response.statusCode == 200) {
        return Store.fromJson(response.data as Map<String, dynamic>);
      }
      throw ErrorHandler.handleDioError(
        DioException(
          requestOptions: RequestOptions(path: ''),
          response: Response(
            requestOptions: RequestOptions(path: ''),
            statusCode: response.statusCode,
            data: response.data,
          ),
          type: DioExceptionType.badResponse,
        ),
      );
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorLoadingStore,
        statusCode: 500,
      );
    }
  }

  // ── Email / password login ─────────────────────────────────────────────────
  Future<AuthResponse> login(String email, String password) async {
    try {
      final response = await post(
        '/jwt-auth/v1/token',
        data: {'username': email, 'password': password},
      );

      logger.d('JWT response status: ${response.statusCode}');
      logger.d('JWT response data:   ${response.data}');

      if (response.statusCode != 200) {
        final data = response.data;
        String message = 'Email ou mot de passe incorrect.';
        if (data is Map<String, dynamic>) {
          message = data['message'] ?? data['code'] ?? message;
        }
        throw ServerException(
          message: message,
          statusCode: response.statusCode,
        );
      }

      final authResponse = AuthResponse.fromJson(
        response.data as Map<String, dynamic>,
      );

      if (authResponse.token.isEmpty) {
        throw ServerException(
          message: 'Email ou mot de passe incorrect.',
          statusCode: 401,
        );
      }

      // ── Enrich with /users/me ────────────────────────────────────────────
      try {
        final meResponse = await get(
          '/wp/v2/users/me',
          token: authResponse.token,
        );
        logger.d('/users/me status: ${meResponse.statusCode}');

        if (meResponse.statusCode == 200) {
          final userData = meResponse.data as Map<String, dynamic>;

          int userId = 0;
          final rawId =
              userData['id'] ?? userData['user_id'] ?? userData['sub'];
          if (rawId is int)
            userId = rawId;
          else if (rawId is num)
            userId = rawId.toInt();
          else if (rawId is String)
            userId = int.tryParse(rawId) ?? 0;

          final userEmail =
              (userData['email'] as String?) ?? authResponse.userEmail;
          final userNicename =
              (userData['slug'] as String?) ??
              (userData['nicename'] as String?) ??
              authResponse.userNicename;
          final userDisplayName =
              (userData['name'] as String?) ??
              (userData['display_name'] as String?) ??
              authResponse.userDisplayName;

          logger.d('/users/me → userId=$userId, email=$userEmail');

          bool hasStore = false;
          if (userId > 0) {
            try {
              final store = await getStoreById(userId);
              logger.d('Store found: ${store.storeName}');
              hasStore = true;
            } catch (_) {
              logger.d('No store for userId=$userId');
            }
          }

          return AuthResponse(
            token: authResponse.token,
            userEmail: userEmail.isNotEmpty
                ? userEmail
                : authResponse.userEmail,
            userNicename: userNicename.isNotEmpty
                ? userNicename
                : authResponse.userNicename,
            userDisplayName: userDisplayName.isNotEmpty
                ? userDisplayName
                : authResponse.userDisplayName,
            userId: userId,
            hasStore: hasStore,
          );
        }

        logger.w(
          '/users/me returned ${meResponse.statusCode}, trying JWT payload',
        );
      } catch (e) {
        logger.e('Error calling /users/me: $e');
      }

      // ── JWT payload fallback ─────────────────────────────────────────────
      try {
        final parts = authResponse.token.split('.');
        if (parts.length == 3) {
          final payload = _decodeJwtPayload(parts[1]);
          if (payload != null) {
            dynamic rawId =
                payload['user_id'] ?? payload['id'] ?? payload['sub'];
            if (rawId == null && payload['data'] is Map) {
              final d = payload['data'] as Map<String, dynamic>;
              rawId = d['user_id'] ?? d['id'];
            }
            int? userIdFromToken;
            if (rawId is int)
              userIdFromToken = rawId;
            else if (rawId is num)
              userIdFromToken = rawId.toInt();
            else if (rawId is String)
              userIdFromToken = int.tryParse(rawId);

            if (userIdFromToken != null && userIdFromToken > 0) {
              bool hasStore = false;
              try {
                await getStoreById(userIdFromToken);
                hasStore = true;
              } catch (_) {}

              return authResponse.copyWith(
                userId: userIdFromToken,
                hasStore: hasStore,
              );
            }
          }
        }
      } catch (e) {
        logger.e('JWT payload fallback failed: $e');
      }

      logger.w('Could not enrich auth response — userId may be 0');
      return authResponse.copyWith(userId: 0, hasStore: false);
    } on DioException catch (e) {
      logger.e('Dio error during login: ${e.message}');
      throw ErrorHandler.handleDioError(e);
    } on ServerException {
      rethrow;
    } catch (e) {
      logger.e('Unexpected login error: $e');
      throw ServerException(
        message: AppStrings.errorSignInFailed,
        statusCode: 500,
      );
    }
  }

  // ── Refresh token silently ─────────────────────────────────────────────────
  Future<AuthResponse> refreshAuthFromToken(
    String token, {
    bool currentHasStore = false,
  }) async {
    try {
      final meResponse = await get('/wp/v2/users/me', token: token);
      if (meResponse.statusCode == 200) {
        final userData = meResponse.data as Map<String, dynamic>;
        int userId = 0;
        final rawId = userData['id'] ?? userData['user_id'] ?? userData['sub'];
        if (rawId is int)
          userId = rawId;
        else if (rawId is num)
          userId = rawId.toInt();
        else if (rawId is String)
          userId = int.tryParse(rawId) ?? 0;

        bool hasStore = currentHasStore;
        if (userId > 0) {
          try {
            await getStoreById(userId);
            hasStore = true;
          } catch (_) {
            hasStore = currentHasStore;
          }
        }

        return AuthResponse.fromUserInfo(userData, token, hasStore);
      }
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      logger.e('Error refreshing auth: $e');
    }

    return AuthResponse(
      token: token,
      userEmail: '',
      userNicename: '',
      userDisplayName: '',
      userId: 0,
      hasStore: currentHasStore,
    );
  }

  // ── Social login (Google / Apple) ─────────────────────────────────────────
  Future<AuthResponse> loginWithSocial(String provider, String token) async {
    try {
      final dio = Dio();
      final response = await dio.post(
        provider == 'google' ? googleUrl : appleUrl,
        data: {'provider': provider, 'token': token},
      );

      logger.d('Social ($provider) response: ${response.data}');

      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJsonGoogle(
          response.data as Map<String, dynamic>,
        );

        if (authResponse.token.isEmpty) {
          throw ServerException(
            message: 'Connexion $provider échouée.',
            statusCode: 401,
          );
        }

        if (authResponse.userId == 0) {
          try {
            final meResponse = await get(
              '/wp/v2/users/me',
              token: authResponse.token,
            );
            if (meResponse.statusCode == 200) {
              return AuthResponse.fromUserInfo(
                meResponse.data as Map<String, dynamic>,
                authResponse.token,
                authResponse.hasStore,
              );
            }
          } catch (e) {
            logger.e('Social /users/me enrichment failed: $e');
          }
        }

        return authResponse;
      } else {
        throw DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
        );
      }
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } on ServerException {
      rethrow;
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorSignInFailed,
        statusCode: 500,
      );
    }
  }

  Future<AuthResponse> loginWithApple(
    String idToken,
    String? email,
    String? firstName,
    String? lastName,
  ) => loginWithSocial('apple', idToken);

  // ── Register ───────────────────────────────────────────────────────────────
  Future<RegisterResponse> register(
    String email,
    String password,
    String firstName,
    String lastName,
    String userName,
  ) async {
    try {
      final response = await post(
        '/mobile/v1/register',
        data: {
          'email': email,
          'first_name': firstName,
          'last_name': lastName,
          'username': userName,
          'password': password,
        },
      );
      return RegisterResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorSignUpFailed,
        statusCode: 500,
      );
    }
  }

  Future<RegisterResponse> registerVendor(SignupVendorForm vendorForm) async {
    try {
      logger.d('registerVendor payload: ${vendorForm.toJson()}');
      final response = await post(
        '/mobile/v1/vendor/register',
        data: vendorForm.toJson(),
      );
      return RegisterResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorSignUpFailed,
        statusCode: 500,
      );
    }
  }

  // ── Delete account ─────────────────────────────────────────────────────────
  Future<bool> deleteAccount({
    required int userId,
    required String token,
  }) async {
    try {
      await post('/custom/v1/delete-account', token: token);
      return true;
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorDeletingAccount,
        statusCode: 500,
      );
    }
  }
}
