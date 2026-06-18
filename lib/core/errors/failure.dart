// lib/core/errors/failure.dart
import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final int? statusCode;
  
  const Failure({required this.message, this.statusCode});
  
  @override
  List<Object?> get props => [message, statusCode];
}

// Server failures
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.statusCode});
}

class ApiFailure extends Failure {
  const ApiFailure({required super.message, super.statusCode});
}

class NetworkFailure extends Failure {
  const NetworkFailure({required super.message, super.statusCode = 0});
}

class TimeoutFailure extends Failure {
  const TimeoutFailure({required super.message, super.statusCode = 408});
}

class CacheFailure extends Failure {
  const CacheFailure({required super.message});
}

// Authentication failures
class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.statusCode});
}

class InvalidCredentialsFailure extends AuthFailure {
  const InvalidCredentialsFailure({required super.message, super.statusCode = 401});
}

class UnauthorizedFailure extends AuthFailure {
  const UnauthorizedFailure({required super.message, super.statusCode = 401});
}

class SessionExpiredFailure extends AuthFailure {
  const SessionExpiredFailure({required super.message, super.statusCode = 401});
}

// Validation failures
class ValidationFailure extends Failure {
  final Map<String, List<String>>? errors;
  
  const ValidationFailure({
    required super.message,
    this.errors,
    super.statusCode = 422,
  });
  
  @override
  List<Object?> get props => [...super.props, errors];
}

class FieldRequiredFailure extends ValidationFailure {
  const FieldRequiredFailure({required super.message});
}

class InvalidEmailFailure extends ValidationFailure {
  const InvalidEmailFailure({required super.message});
}

class InvalidPhoneFailure extends ValidationFailure {
  const InvalidPhoneFailure({required super.message});
}

// Store failures
class StoreFailure extends Failure {
  const StoreFailure({required super.message, super.statusCode});
}

class StoreNotFoundFailure extends StoreFailure {
  const StoreNotFoundFailure({required super.message, super.statusCode = 404});
}

class StoreAlreadyExistsFailure extends StoreFailure {
  const StoreAlreadyExistsFailure({required super.message, super.statusCode = 409});
}

// Upload failures
class UploadFailure extends Failure {
  const UploadFailure({required super.message, super.statusCode});
}

class ImageTooLargeFailure extends UploadFailure {
  const ImageTooLargeFailure({required super.message});
}

class InvalidImageFormatFailure extends UploadFailure {
  const InvalidImageFormatFailure({required super.message});
}

// Permission failures
class PermissionFailure extends Failure {
  const PermissionFailure({required super.message});
}

class LocationPermissionFailure extends PermissionFailure {
  const LocationPermissionFailure({required super.message});
}

class CameraPermissionFailure extends PermissionFailure {
  const CameraPermissionFailure({required super.message});
}

class GalleryPermissionFailure extends PermissionFailure {
  const GalleryPermissionFailure({required super.message});
}