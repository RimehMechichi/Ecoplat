import 'dart:convert';
import 'package:dio/dio.dart';
import '../core/core.dart';
import '../features/auth/models/auth_response.dart';
import '../features/auth/models/signup_form_vendor.dart';
import '../features/customer_features/stores/models/store.dart';
import 'base_service.dart';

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

  final String googleUrl = "https://ecoplat.tn/wp-json/v1/google-login";
  final String appleUrl = "https://ecoplat.tn/wp-json/v1/apple-login";

  // Helper method to decode JWT payload
  Map<String, dynamic>? _decodeJwtPayload(String payload) {
    try {
      String normalized = payload.replaceAll('-', '+').replaceAll('_', '/');
      while (normalized.length % 4 != 0) {
        normalized += '=';
      }
      final String decoded = utf8.decode(base64.decode(normalized));
      final parsed = json.decode(decoded);
      if (parsed is Map<String, dynamic>) return parsed;
      return null;
    } catch (e) {
      logger.e("Error decoding JWT: $e");
      return null;
    }
  }

  Future<Store> getStoreById(int storeId) async {
    try {
      final response = await get(
        'https://ecoplat.tn/wp-json/dokan/v1/stores/$storeId',
      );

      logger.d("load Store response by id:: ${response.data}");
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = response.data;
        return Store.fromJson(data);
      } else {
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
      }
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorLoadingStore,
        statusCode: 500,
      );
    }
  }

  // ✅ LOGIN METHOD
  Future<AuthResponse> login(String email, String password) async {
    try {
      final response = await post(
        '/jwt-auth/v1/token',
        data: {"username": email, "password": password},
      );

      logger.d("Response login: ${response.data}");
      final authResponse = AuthResponse.fromJson(response.data);

      if (authResponse.token.isNotEmpty) {
        try {
          final userInfoResponse = await get(
            '/wp/v2/users/me',
            token: authResponse.token,
          );

          logger.d("User info response status: ${userInfoResponse.statusCode}");
          logger.d("User info response data: ${userInfoResponse.data}");

          if (userInfoResponse.statusCode == 200) {
            final userData = userInfoResponse.data as Map<String, dynamic>;
            
            int? userId;
            final userIdValue = userData['id'] ?? userData['user_id'] ?? userData['sub'];
            if (userIdValue is int) {
              userId = userIdValue;
            } else if (userIdValue is String) {
              userId = int.tryParse(userIdValue);
            } else if (userIdValue is num) {
              userId = userIdValue.toInt();
            }
            userId ??= 0;
            final userEmail = userData['email'] as String? ?? authResponse.userEmail;
            final userNicename = userData['slug'] as String? ?? userData['nicename'] as String? ?? authResponse.userNicename;
            final userDisplayName = userData['name'] as String? ?? userData['display_name'] as String? ?? authResponse.userDisplayName;
            
            logger.d("📊 USER DATA - id: $userId, email: $userEmail");

            bool hasStore = false;
            if (userId > 0) {
              try {
                final store = await getStoreById(userId);
                logger.d("✅ STORE FOUND - Store ID: ${store.id}, Name: ${store.storeName}");
                hasStore = true;
              } catch (e) {
                logger.d("❌ NO STORE - Regular client user: $e");
                hasStore = false;
              }
            }

            final finalResponse = AuthResponse(
              token: authResponse.token,
              userEmail: userEmail.isNotEmpty ? userEmail : authResponse.userEmail,
              userNicename: userNicename.isNotEmpty ? userNicename : authResponse.userNicename,
              userDisplayName: userDisplayName.isNotEmpty ? userDisplayName : authResponse.userDisplayName,
              userId: userId,
              hasStore: hasStore,
            );

            logger.d("✅ FINAL AUTH - userId=${finalResponse.userId}, hasStore=${finalResponse.hasStore}");
            return finalResponse;
          } else {
            logger.w("❌ Failed to fetch user info - status: ${userInfoResponse.statusCode}");
            
            try {
              final tokenParts = authResponse.token.split('.');
              if (tokenParts.length == 3) {
                final payload = _decodeJwtPayload(tokenParts[1]);
                if (payload != null) {
                  logger.d("🔐 Decoded JWT payload: $payload");
                  int? userIdFromToken;
                  dynamic userIdValue = payload['user_id'] ?? payload['id'] ?? payload['sub'];
                  if (userIdValue == null) {
                    if (payload['data'] is Map<String, dynamic>) {
                      final data = payload['data'] as Map<String, dynamic>;
                      userIdValue = data['user_id'] ?? data['id'] ?? data['sub'];
                    }
                  }
                  if (userIdValue != null) {
                    if (userIdValue is int) {
                      userIdFromToken = userIdValue;
                    } else if (userIdValue is String) {
                      userIdFromToken = int.tryParse(userIdValue);
                    } else if (userIdValue is num) {
                      userIdFromToken = userIdValue.toInt();
                    }
                  }
                  
                  if (userIdFromToken != null && userIdFromToken > 0) {
                    logger.d("📊 Extracted userId from token: $userIdFromToken");
                    
                    bool hasStoreFromToken = false;
                    try {
                      final store = await getStoreById(userIdFromToken!);
                      logger.d("✅ STORE FOUND FROM TOKEN - Store ID: ${store.id}, Name: ${store.storeName}");
                      hasStoreFromToken = true;
                    } catch (_) {}
                    
                    return AuthResponse(
                      token: authResponse.token,
                      userEmail: authResponse.userEmail,
                      userNicename: authResponse.userNicename,
                      userDisplayName: authResponse.userDisplayName,
                      userId: userIdFromToken,
                      hasStore: hasStoreFromToken,
                    );
                  }
                }
              }
            } catch (e) {
              logger.e("❌ Failed to decode JWT: $e");
            }
            
            logger.w("⚠️ Returning auth with userId=0 but valid token");
            return authResponse.copyWith(userId: 0, hasStore: false);
          }
        } catch (e) {
          logger.e("❌ Error enriching auth: $e");
          if (authResponse.userId > 0) {
            return authResponse;
          }
          return authResponse.copyWith(userId: 0, hasStore: false);
        }
      }
      
      return authResponse;
    } on DioException catch (e) {
      logger.e("❌ Dio error: ${e.message}");
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      logger.e("❌ Unexpected error: $e");
      throw ServerException(
        message: AppStrings.errorSignInFailed,
        statusCode: 500,
      );
    }
  }

  // ✅ REFRESH AUTH FROM TOKEN METHOD
  Future<AuthResponse> refreshAuthFromToken(String token, {bool currentHasStore = false}) async {
    try {
      final userInfoResponse = await get(
        '/wp/v2/users/me',
        token: token,
      );

      if (userInfoResponse.statusCode == 200) {
        final userData = userInfoResponse.data as Map<String, dynamic>;
        int userId = 0;
        final userIdValue = userData['id'] ?? userData['user_id'] ?? userData['sub'];
        if (userIdValue is int) {
          userId = userIdValue;
        } else if (userIdValue is String) {
          userId = int.tryParse(userIdValue) ?? 0;
        } else if (userIdValue is num) {
          userId = userIdValue.toInt();
        }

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
      logger.e('❌ Error refreshing auth from token: $e');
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

  // ✅ SOCIAL LOGIN METHOD (used by both Google and Apple)
  Future<AuthResponse> loginWithSocial(String provider, String token) async {
    try {
      final dio = Dio();
      final response = await dio.post(
        provider == "google" ? googleUrl : appleUrl,
        data: {"provider": provider, "token": token},
      );

      logger.d("Response api $provider: ${response.data}");
      
      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJsonGoogle(response.data);
        logger.d("Social auth - userId: ${authResponse.userId}, hasStore: ${authResponse.hasStore}");
        
        if (authResponse.userId == 0 && authResponse.token.isNotEmpty) {
          logger.d("User ID is 0, fetching user info from /wp/v2/users/me");
          try {
            final userInfoResponse = await get(
              '/wp/v2/users/me',
              token: authResponse.token,
            );
            
            if (userInfoResponse.statusCode == 200) {
              final userData = userInfoResponse.data;
              logger.d("User info response: $userData");
              
              return AuthResponse.fromUserInfo(
                userData, 
                authResponse.token, 
                authResponse.hasStore
              );
            }
          } catch (e) {
            logger.e("Error fetching user info: $e");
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
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorSignInFailed,
        statusCode: 500,
      );
    }
  }

  // ✅ APPLE LOGIN METHOD
  Future<AuthResponse> loginWithApple(
    String idToken,
    String? email,
    String? firstName,
    String? lastName,
  ) async {
    return loginWithSocial("apple", idToken);
  }

  // ✅ REGISTER METHOD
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
          "email": email,
          "first_name": firstName,
          "last_name": lastName,
          "username": userName,
          "password": password,
        },
      );

      return RegisterResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorSignUpFailed,
        statusCode: 500,
      );
    }
  }

  // ✅ REGISTER VENDOR METHOD
  Future<RegisterResponse> registerVendor(SignupVendorForm vendorForm) async {
    try {
      logger.e("TO SEND :: ${vendorForm.toJson()}");
      
      final response = await post(
        '/mobile/v1/vendor/register',
        data: vendorForm.toJson(),
      );

      return RegisterResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorSignUpFailed,
        statusCode: 500,
      );
    }
  }

  // ✅ DELETE ACCOUNT METHOD
  Future<bool> deleteAccount({
    required int userId,
    required String token,
  }) async {
    try {
      await post(
        '/custom/v1/delete-account',
        token: token,
      );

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