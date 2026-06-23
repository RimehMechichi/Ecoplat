import 'package:dio/dio.dart';
import '../core/core.dart';
import '../features/auth/models/user.dart';
import 'base_service.dart';

class UserService extends BaseService {
  UserService({required super.apiUrl});

  Future<User> getUser(int id, String token) async {
    try {
      final response = await get(
        '/wp/v2/users/me',
        token: token,
      );
      logger.d("Get User Response: ${response.data}");
      if (response.statusCode == 200) {
        return User.fromJson(response.data);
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
        message: 'Erreur lors du chargement de l\'utilisateur',
        statusCode: 500,
      );
    }
  }

  Future<User> updateUser(
    int id,
    Map<String, dynamic> data,
    String token,
  ) async {
    try {
      final response = await post(
        '/wp/v2/users/me',
        data: data,
        token: token,
      );
      logger.d("Update User Response: ${response.data}");
      if (response.statusCode == 200) {
        return User.fromJson(response.data);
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
        message: 'Erreur lors de la mise à jour de l\'utilisateur',
        statusCode: 500,
      );
    }
  }

  Future<User> updatePhone(int id, String phone, String token) async {
    try {
      final response = await post(
        '/wp/v2/users/me',
        data: {'meta': {'phone': phone}},
        token: token,
      );
      if (response.statusCode == 200) return User.fromJson(response.data);
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
      );
    } on DioException catch (e) {
      throw ErrorHandler.handleDioError(e);
    } catch (e) {
      throw ServerException(
        message: 'Erreur lors de la mise à jour du téléphone',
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
        '/wp/v2/users/me',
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
        message: 'Erreur lors du changement de mot de passe',
        statusCode: 500,
      );
    }
  }
}