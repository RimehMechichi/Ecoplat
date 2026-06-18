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

  Future<AuthResponse> login(String email, String password) async {
    try {
      final response = await post(
        '/jwt-auth/v1/token',
        data: {"username": email, "password": password},
      );

      logger.d("Response login ${response.data}");
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorSignInFailed,
        statusCode: 500,
      );
    }
  }

  Future<AuthResponse> loginWithSocial(String provider, String token) async {
    try {
      final dio = Dio();
      final response = await dio.post(
        googleUrl,
        data: {"provider": provider, "token": token},
      );

      logger.d("Response api google ${response.data}");
      
      if (response.statusCode == 200) {
        return AuthResponse.fromJsonGoogle(response.data);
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

  Future<AuthResponse> loginWithApple(
    String idToken,
    String? email,
    String? firstName,
    String? lastName,
  ) async {
    try {
      final dio = Dio();
      final response = await dio.post(
        appleUrl,
        data: {
          "token": idToken,
          "email": email,
          "first_name": firstName,
          "last_name": lastName,
        },
      );

      logger.d("Response api apple ${response.data}");
      
      if (response.statusCode == 200) {
        return AuthResponse.fromJsonGoogle(response.data);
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

  Future<bool> deleteAccount({
    required int userId,
    required String token,
  }) async {
    try {
      final response = await post(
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