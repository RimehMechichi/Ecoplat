// lib/core/network/error_handler.dart
import 'package:dio/dio.dart';
import '../errors/app_exceptions.dart';
import '../errors/failure.dart';

class ErrorHandler {
  static AppException handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return TimeoutException(
          message: 'La requête a expiré. Veuillez réessayer.',
          statusCode: 408,
        );
        
      case DioExceptionType.connectionError:
        return NetworkException(
          message: 'Vérifiez votre connexion internet.',
          statusCode: 0,
        );
        
      case DioExceptionType.badResponse:
        return _handleBadResponse(error.response);
        
      case DioExceptionType.cancel:
        return NetworkException(
          message: 'La requête a été annulée.',
          statusCode: 499,
        );
        
      default:
        return NetworkException(
          message: 'Une erreur inattendue est survenue.',
          statusCode: 500,
        );
    }
  }
  
  static AppException _handleBadResponse(Response? response) {
    final statusCode = response?.statusCode ?? 500;
    String message = 'Une erreur est survenue.';
    
    // Try to get error message from response
    try {
      if (response?.data != null) {
        final data = response?.data as Map<String, dynamic>?;
        message = data?['message'] ?? 
                  data?['error'] ?? 
                  data?['msg'] ?? 
                  'Erreur $statusCode';
      }
    } catch (_) {
      message = 'Erreur $statusCode';
    }
    
    switch (statusCode) {
      case 400:
        return BadRequestException(
          message: message,
          statusCode: statusCode,
        );
      case 401:
        return UnauthorizedException(
          message: 'Non autorisé. Veuillez vous connecter.',
          statusCode: statusCode,
        );
      case 403:
        return ForbiddenException(
          message: 'Accès interdit.',
          statusCode: statusCode,
        );
      case 404:
        return BadRequestException(
          message: 'Ressource non trouvée.',
          statusCode: statusCode,
        );
      case 422:
        return ValidationException(
          message: message,
          statusCode: statusCode,
          errors: response?.data?['errors'] as Map<String, List<String>>?,
        );
      case 500:
        return InternalServerException(
          message: 'Erreur serveur. Veuillez réessayer plus tard.',
          statusCode: statusCode,
        );
      default:
        return ServerException(
          message: message,
          statusCode: statusCode,
        );
    }
  }
  
  static Failure mapExceptionToFailure(AppException exception) {
    if (exception is NetworkException) {
      return NetworkFailure(message: exception.message);
    } else if (exception is TimeoutException) {
      return TimeoutFailure(message: exception.message);
    } else if (exception is UnauthorizedException) {
      return UnauthorizedFailure(message: exception.message);
    } else if (exception is ForbiddenException) {
      return AuthFailure(message: exception.message);
    } else if (exception is ValidationException) {
      return ValidationFailure(
        message: exception.message,
        errors: exception.errors,
        statusCode: exception.statusCode,
      );
    } else {
      return ServerFailure(
        message: exception.message,
        statusCode: exception.statusCode,
      );
    }
  }
}