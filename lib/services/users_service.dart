// lib/services/users_service.dart
import 'package:dio/dio.dart';
import '../core/core.dart';
import '../features/auth/models/user.dart';
import 'base_service.dart';


class UserService extends BaseService {
  UserService({required super.apiUrl});

  Future<User> getUser(int id, String token) async {
    try {
      final response = await get(
        '/wp/v2/users/$id',
        token: token,
        queryParameters: {'context': 'edit'},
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
        '/wp/v2/users/$id',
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
}