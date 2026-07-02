// lib/core/utils/ui_error_handler.dart
import 'package:flutter/material.dart';
import '../errors/app_exceptions.dart';
import '../errors/failure.dart';
import '../constants/app_strings.dart';
import '../theme/app_colors.dart';
import '../../services/error_dialog_service.dart';

class UiErrorHandler {
  static Future<void> handleException(
    BuildContext context,
    dynamic error, {
    VoidCallback? onRetry,
    bool showDialog = true,
    bool showSnackBar = false,
  }) async {
    String message = _getUserFriendlyMessage(error);

    if (showDialog) {
      await ErrorDialogService.showErrorDialog(
        context,
        message: message,
        showRetry: onRetry != null,
        onRetry: onRetry,
      );
    } else if (showSnackBar) {
      await ErrorDialogService.showErrorSnackBar(context, message: message);
    }
  }

  static Future<void> handleFailure(
    BuildContext context,
    Failure failure, {
    VoidCallback? onRetry,
    bool showDialog = true,
    bool showSnackBar = false,
  }) async {
    String message = _getFailureMessage(failure);

    if (showDialog) {
      await ErrorDialogService.showErrorDialog(
        context,
        message: message,
        showRetry: onRetry != null,
        onRetry: onRetry,
      );
    } else if (showSnackBar) {
      await ErrorDialogService.showErrorSnackBar(context, message: message);
    }
  }

  static String _getUserFriendlyMessage(dynamic error) {
    if (error is AppException) {
      return _getExceptionMessage(error);
    }
    if (error is Failure) {
      return _getFailureMessage(error);
    }
    return error.toString().replaceFirst('Exception: ', '');
  }

  static String _getExceptionMessage(AppException exception) {
    switch (exception.runtimeType) {
      case NetworkException:
        return AppStrings.networkError;
      case TimeoutException:
        return AppStrings.connectionLost;
      case InvalidCredentialsException:
        return AppStrings.invalidEmail;
      case TokenExpiredException:
        return AppStrings.sessionExpired;
      case UnauthorizedException:
        return AppStrings.unauthorized;
      case ForbiddenException:
        return AppStrings.forbidden;
      case InternalServerException:
        return AppStrings.serverError;
      case ValidationException:
        return exception.message;
      default:
        return exception.message;
    }
  }

  static String _getFailureMessage(Failure failure) {
    switch (failure.runtimeType) {
      case NetworkFailure:
        return AppStrings.networkError;
      case TimeoutFailure:
        return AppStrings.connectionLost;
      case InvalidCredentialsFailure:
        return AppStrings.invalidEmail;
      case UnauthorizedFailure:
        return AppStrings.unauthorized;
      case SessionExpiredFailure:
        return AppStrings.sessionExpired;
      case ServerFailure:
        return AppStrings.serverError;
      case ValidationFailure:
        return failure.message;
      default:
        return failure.message;
    }
  }
}
