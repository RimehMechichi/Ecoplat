import 'package:form_field_validator/form_field_validator.dart';
import '../constants/app_constants.dart';

class AppValidators {
  // Form field validators using form_field_validator package
  static final passwordValidator = MultiValidator([
    RequiredValidator(errorText: 'Le mot de passe est requis'),
    MinLengthValidator(
      8,
      errorText: 'Le mot de passe doit contenir au moins 8 caractères',
    ),
    PatternValidator(
      r'(?=.*?[#?!@$%^&*-/])',
      errorText: 'Le mot de passe doit contenir au moins un caractère spécial',
    ),
  ]);

  static final emailValidator = MultiValidator([
    RequiredValidator(errorText: 'L\'email est requis'),
    EmailValidator(errorText: 'Entrez une adresse email valide'),
  ]);

  static final requiredValidator = RequiredValidator(
    errorText: 'Ce champ est requis',
  );
  
  static final matchValidator = MatchValidator(
    errorText: 'Les mots de passe ne correspondent pas',
  );

  static final phoneNumberValidator = MinLengthValidator(
    8,
    errorText: 'Le numéro de téléphone doit contenir au moins 8 chiffres',
  );
  
  // Static methods for manual validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email est requis';
    }
    final emailRegex = RegExp(AppConstants.emailRegex);
    if (!emailRegex.hasMatch(value)) {
      return 'Email invalide';
    }
    return null;
  }
  
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Mot de passe est requis';
    }
    if (value.length < 6) {
      return 'Mot de passe doit contenir au moins 6 caractères';
    }
    return null;
  }
  
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Numéro de téléphone est requis';
    }
    final phoneRegex = RegExp(AppConstants.phoneRegex);
    if (!phoneRegex.hasMatch(value)) {
      return 'Numéro de téléphone invalide';
    }
    return null;
  }
  
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName est requis';
    }
    return null;
  }
  
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Confirmation du mot de passe est requise';
    }
    if (value != password) {
      return 'Les mots de passe ne correspondent pas';
    }
    return null;
  }
  
  static String? validatePostalCode(String? value) {
    if (value == null || value.isEmpty) {
      return 'Code postal est requis';
    }
    final postalRegex = RegExp(AppConstants.postalCodeRegex);
    if (!postalRegex.hasMatch(value)) {
      return 'Code postal invalide';
    }
    return null;
  }
}

// Keep legacy validators for backward compatibility
final passwordValidator = AppValidators.passwordValidator;
final emailValidator = AppValidators.emailValidator;
final requiredValidator = AppValidators.requiredValidator;
final matchValidator = AppValidators.matchValidator;
final phoneNumberValidator = AppValidators.phoneNumberValidator;