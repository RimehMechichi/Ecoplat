// lib/core/errors/app_exceptions.dart
import 'package:equatable/equatable.dart';

abstract class AppException extends Equatable implements Exception {
  final String message;
  final int? statusCode;
  
  const AppException({required this.message, this.statusCode});
  
  @override
  List<Object?> get props => [message, statusCode];
  
  @override
  String toString() => message;
}

// Network exceptions - These are concrete classes that can be instantiated
class NetworkException extends AppException {
  const NetworkException({required super.message, super.statusCode = 0});
}

class TimeoutException extends AppException {
  const TimeoutException({required super.message, super.statusCode = 408});
}

// Server exceptions
class ServerException extends AppException {
  const ServerException({required super.message, super.statusCode});
}

class InternalServerException extends ServerException {
  const InternalServerException({super.message = 'Internal server error', super.statusCode = 500});
}

class BadRequestException extends ServerException {
  const BadRequestException({required super.message, super.statusCode = 400});
}

// Authentication exceptions
class AuthException extends AppException {
  const AuthException({required super.message, super.statusCode});
}

class InvalidCredentialsException extends AuthException {
  const InvalidCredentialsException({
    super.message = 'Invalid email or password',
    super.statusCode = 401,
  });
}

class TokenExpiredException extends AuthException {
  const TokenExpiredException({
    super.message = 'Session expired. Please login again',
    super.statusCode = 401,
  });
}

class UnauthorizedException extends AuthException {
  const UnauthorizedException({
    super.message = 'Unauthorized access',
    super.statusCode = 401,
  });
}

class ForbiddenException extends AuthException {
  const ForbiddenException({
    super.message = 'Access forbidden',
    super.statusCode = 403,
  });
}

// Validation exceptions
class ValidationException extends AppException {
  final Map<String, List<String>>? errors;
  
  const ValidationException({required super.message, this.errors, super.statusCode = 422});
  
  @override
  List<Object?> get props => [...super.props, errors];
}

// Cache exceptions
class CacheException extends AppException {
  const CacheException({required super.message});
}

// Store exceptions
class StoreException extends AppException {
  const StoreException({required super.message, super.statusCode});
}

class StoreNotFoundException extends StoreException {
  const StoreNotFoundException({super.message = 'Store not found', super.statusCode = 404});
}

// Upload exceptions
class UploadException extends AppException {
  const UploadException({required super.message, super.statusCode});
}

class ImageTooLargeException extends UploadException {
  const ImageTooLargeException({super.message = 'Image size exceeds limit'});
}

class InvalidImageFormatException extends UploadException {
  const InvalidImageFormatException({super.message = 'Invalid image format'});
}

// Helper function to map exceptions to user-friendly messages
String mapExceptionToMessage(AppException exception) {
  if (exception is NetworkException) {
    return 'Vérifiez votre connexion internet';
  } else if (exception is TimeoutException) {
    return 'La requête a expiré. Veuillez réessayer';
  } else if (exception is InvalidCredentialsException) {
    return 'Email ou mot de passe incorrect';
  } else if (exception is TokenExpiredException) {
    return 'Session expirée. Veuillez vous reconnecter';
  } else if (exception is UnauthorizedException) {
    return 'Non autorisé. Veuillez vous connecter';
  } else if (exception is ForbiddenException) {
    return 'Vous n\'avez pas les droits nécessaires';
  } else if (exception is InternalServerException) {
    return 'Erreur serveur. Veuillez réessayer plus tard';
  } else if (exception is ValidationException) {
    return exception.message;
  } else if (exception is StoreNotFoundException) {
    return 'Magasin non trouvé';
  } else {
    return exception.message;
  }
}