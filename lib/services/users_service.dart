import 'package:dio/dio.dart';
import '../core/core.dart';
import '../core/constants/app_constants.dart';
import '../features/auth/models/user.dart';
import 'base_service.dart';

class UserService extends BaseService {
  UserService({required super.apiUrl});

  // ── Get user (WP REST API) ────────────────────────────────────────────────
  Future<User> getUser(int id, String token) async {
    try {
      final response = await get(
        '${AppConstants.baseUrl}${AppConstants.userProfile}?context=edit',
        token: token,
      );
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final phone = await _getBillingPhone(id, token);
        return User.fromJson({...data, 'phone': phone});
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
        message: AppStrings.errorLoadingUser,
        statusCode: 500,
      );
    }
  }

  // ── Fetch billing phone from WooCommerce ──────────────────────────────────
  Future<String> _getBillingPhone(int userId, String token) async {
    try {
      final response = await get(
        '${AppConstants.baseUrl}/wc/v3/customers/$userId',
        token: token,
      );
      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        return data['billing']?['phone'] ?? '';
      }
    } catch (e) {
      logger.w('Could not fetch billing phone: $e');
    }
    return '';
  }

  // ── Update user name/meta (WP REST API) ───────────────────────────────────
  Future<User> updateUser(
    int id,
    Map<String, dynamic> data,
    String token,
  ) async {
    try {
      final response = await post(
        '${AppConstants.baseUrl}${AppConstants.userUpdate}',
        data: data,
        token: token,
      );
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
        message: AppStrings.errorUpdatingUser,
        statusCode: 500,
      );
    }
  }

  // ── Update phone via WooCommerce billing ──────────────────────────────────
  Future<User> updatePhone(int id, String phone, String token) async {
    try {
      final response = await put(
        '/wc/v3/customers/$id',
        data: {
          'billing': {'phone': phone},
        },
        token: token,
      );

      if (response.statusCode == 200) {
        final wpResponse = await get(
          '${AppConstants.baseUrl}${AppConstants.userProfile}?context=edit',
          token: token,
        );
        if (wpResponse.statusCode == 200) {
          final data = wpResponse.data as Map<String, dynamic>;
          return User.fromJson({...data, 'phone': phone});
        }
      }

      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
      );
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: AppStrings.errorUpdatingPhone,
        statusCode: 500,
      );
    }
  }

  Future<void> changePassword(
    int id,
    String currentPassword,
    String newPassword,
    String token,
  ) async {
    try {
      final response = await post(
        '${AppConstants.baseUrl}${AppConstants.userUpdate}',
        data: {'password': newPassword},
        token: token,
      );
      if (response.statusCode != 200) {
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
        message: AppStrings.errorChangingPassword,
        statusCode: 500,
      );
    }
  }
}