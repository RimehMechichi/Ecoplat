import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'Ecoplat'**
  String get appName;

  /// No description provided for @welcomeBack.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue sur Ecoplat'**
  String get welcomeBack;

  /// No description provided for @signIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire'**
  String get signUp;

  /// No description provided for @signOut.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get signOut;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get confirmPassword;

  /// No description provided for @forgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié?'**
  String get forgotPassword;

  /// No description provided for @enterEmailAndPassword.
  ///
  /// In fr, this message translates to:
  /// **'Entrer votre email et mot de passe'**
  String get enterEmailAndPassword;

  /// No description provided for @enterEmail.
  ///
  /// In fr, this message translates to:
  /// **'Entrer votre email'**
  String get enterEmail;

  /// No description provided for @createAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get createAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà inscrit?'**
  String get alreadyHaveAccount;

  /// No description provided for @dontHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pas de compte?'**
  String get dontHaveAccount;

  /// No description provided for @signInWithGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter avec Google'**
  String get signInWithGoogle;

  /// No description provided for @signUpWithGoogle.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire avec Google'**
  String get signUpWithGoogle;

  /// No description provided for @signInWithApple.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter avec Apple'**
  String get signInWithApple;

  /// No description provided for @signUpWithApple.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire avec Apple'**
  String get signUpWithApple;

  /// No description provided for @signInWithFacebook.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter avec Facebook'**
  String get signInWithFacebook;

  /// No description provided for @authRequired.
  ///
  /// In fr, this message translates to:
  /// **'Authentification requise'**
  String get authRequired;

  /// No description provided for @pleaseLogin.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez vous connecter pour voir vos commandes.'**
  String get pleaseLogin;

  /// No description provided for @signInFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échec de la connexion. Veuillez réessayer.'**
  String get signInFailed;

  /// No description provided for @signInCanceled.
  ///
  /// In fr, this message translates to:
  /// **'Connexion annulée.'**
  String get signInCanceled;

  /// No description provided for @signUpFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échec de l\'inscription. Veuillez réessayer.'**
  String get signUpFailed;

  /// No description provided for @invalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'Email ou mot de passe incorrect.'**
  String get invalidCredentials;

  /// No description provided for @accountLocked.
  ///
  /// In fr, this message translates to:
  /// **'Compte verrouillé. Veuillez contacter le support.'**
  String get accountLocked;

  /// No description provided for @tooManyAttempts.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Veuillez réessayer plus tard.'**
  String get tooManyAttempts;

  /// No description provided for @errorSignInFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échec de la connexion. Veuillez réessayer.'**
  String get errorSignInFailed;

  /// No description provided for @errorSignUpFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échec de l\'inscription. Veuillez réessayer.'**
  String get errorSignUpFailed;

  /// No description provided for @errorStoreProfileLoad.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger le profil du magasin.'**
  String get errorStoreProfileLoad;

  /// No description provided for @connectionLost.
  ///
  /// In fr, this message translates to:
  /// **'Connexion internet perdue. Veuillez vérifier votre réseau.'**
  String get connectionLost;

  /// No description provided for @requestTimeout.
  ///
  /// In fr, this message translates to:
  /// **'La requête a expiré. Veuillez réessayer.'**
  String get requestTimeout;

  /// No description provided for @serverUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Service indisponible. Veuillez réessayer plus tard.'**
  String get serverUnavailable;

  /// No description provided for @requestFailed.
  ///
  /// In fr, this message translates to:
  /// **'La requête a échoué. Veuillez réessayer.'**
  String get requestFailed;

  /// No description provided for @storeNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Magasin non trouvé.'**
  String get storeNotFound;

  /// No description provided for @storeLoadFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les informations du magasin.'**
  String get storeLoadFailed;

  /// No description provided for @errorLoadingStores.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du chargement des magasins'**
  String get errorLoadingStores;

  /// No description provided for @errorLoadingStore.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du chargement du magasin'**
  String get errorLoadingStore;

  /// No description provided for @errorUpdatingStore.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de la mise à jour du magasin'**
  String get errorUpdatingStore;

  /// No description provided for @errorLoadingStoresByCategory.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du chargement des magasins par catégorie'**
  String get errorLoadingStoresByCategory;

  /// No description provided for @userNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur non trouvé.'**
  String get userNotFound;

  /// No description provided for @userLoadFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les informations de l\'utilisateur.'**
  String get userLoadFailed;

  /// No description provided for @profileUpdateFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de mettre à jour le profil.'**
  String get profileUpdateFailed;

  /// No description provided for @errorLoadingUser.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du chargement de l\'utilisateur'**
  String get errorLoadingUser;

  /// No description provided for @errorUpdatingUser.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de la mise à jour de l\'utilisateur'**
  String get errorUpdatingUser;

  /// No description provided for @errorDeletingAccount.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de la suppression du compte'**
  String get errorDeletingAccount;

  /// No description provided for @store.
  ///
  /// In fr, this message translates to:
  /// **'Magasin'**
  String get store;

  /// No description provided for @createStoreAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte magasin'**
  String get createStoreAccount;

  /// No description provided for @storeInfo.
  ///
  /// In fr, this message translates to:
  /// **'Informations du magasin'**
  String get storeInfo;

  /// No description provided for @storeName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du magasin'**
  String get storeName;

  /// No description provided for @storeDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description du magasin'**
  String get storeDescription;

  /// No description provided for @storeAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse du magasin'**
  String get storeAddress;

  /// No description provided for @storePhone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone du magasin'**
  String get storePhone;

  /// No description provided for @storeEmail.
  ///
  /// In fr, this message translates to:
  /// **'Email du magasin'**
  String get storeEmail;

  /// No description provided for @storeLogo.
  ///
  /// In fr, this message translates to:
  /// **'Logo du magasin'**
  String get storeLogo;

  /// No description provided for @storeImage.
  ///
  /// In fr, this message translates to:
  /// **'Image du magasin'**
  String get storeImage;

  /// No description provided for @completeProfile.
  ///
  /// In fr, this message translates to:
  /// **'Compléter le profil'**
  String get completeProfile;

  /// No description provided for @generalInfo.
  ///
  /// In fr, this message translates to:
  /// **'Générales'**
  String get generalInfo;

  /// No description provided for @address.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get address;

  /// No description provided for @orders.
  ///
  /// In fr, this message translates to:
  /// **'Commandes'**
  String get orders;

  /// No description provided for @order.
  ///
  /// In fr, this message translates to:
  /// **'Commande'**
  String get order;

  /// No description provided for @orderNumber.
  ///
  /// In fr, this message translates to:
  /// **'Commande N°'**
  String get orderNumber;

  /// No description provided for @date.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @total.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @noOrders.
  ///
  /// In fr, this message translates to:
  /// **'Aucune commande'**
  String get noOrders;

  /// No description provided for @noOrdersMessage.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez pas encore passé de commande'**
  String get noOrdersMessage;

  /// No description provided for @browseProducts.
  ///
  /// In fr, this message translates to:
  /// **'Parcourir les produits'**
  String get browseProducts;

  /// No description provided for @orderDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détails de la commande'**
  String get orderDetails;

  /// No description provided for @orderStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get orderStatus;

  /// No description provided for @orderItems.
  ///
  /// In fr, this message translates to:
  /// **'Articles'**
  String get orderItems;

  /// No description provided for @orderTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total de la commande'**
  String get orderTotal;

  /// No description provided for @orderPlacedOn.
  ///
  /// In fr, this message translates to:
  /// **'Commandé le'**
  String get orderPlacedOn;

  /// No description provided for @quantity.
  ///
  /// In fr, this message translates to:
  /// **'Quantité'**
  String get quantity;

  /// No description provided for @errorLoadingOrders.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du chargement des commandes'**
  String get errorLoadingOrders;

  /// No description provided for @errorCreatingOrder.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de la création de la commande'**
  String get errorCreatingOrder;

  /// No description provided for @errorLoadingOrder.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du chargement de la commande'**
  String get errorLoadingOrder;

  /// No description provided for @errorCancellingOrder.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de l\'annulation de la commande.'**
  String get errorCancellingOrder;

  /// No description provided for @status.
  ///
  /// In fr, this message translates to:
  /// **'Statut'**
  String get status;

  /// No description provided for @statusPending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get statusPending;

  /// No description provided for @statusProcessing.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get statusProcessing;

  /// No description provided for @statusOnHold.
  ///
  /// In fr, this message translates to:
  /// **'En pause'**
  String get statusOnHold;

  /// No description provided for @statusCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get statusCompleted;

  /// No description provided for @statusCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulé'**
  String get statusCancelled;

  /// No description provided for @statusRefunded.
  ///
  /// In fr, this message translates to:
  /// **'Remboursé'**
  String get statusRefunded;

  /// No description provided for @statusFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échoué'**
  String get statusFailed;

  /// No description provided for @statusTrash.
  ///
  /// In fr, this message translates to:
  /// **'Corbeille'**
  String get statusTrash;

  /// No description provided for @statusConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Confirmé'**
  String get statusConfirmed;

  /// No description provided for @firstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get lastName;

  /// No description provided for @phoneNumber.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone'**
  String get phoneNumber;

  /// No description provided for @city.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get city;

  /// No description provided for @country.
  ///
  /// In fr, this message translates to:
  /// **'Pays'**
  String get country;

  /// No description provided for @postalCode.
  ///
  /// In fr, this message translates to:
  /// **'Code postal'**
  String get postalCode;

  /// No description provided for @street.
  ///
  /// In fr, this message translates to:
  /// **'Rue'**
  String get street;

  /// No description provided for @search.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher...'**
  String get search;

  /// No description provided for @state.
  ///
  /// In fr, this message translates to:
  /// **'État / Région'**
  String get state;

  /// No description provided for @username.
  ///
  /// In fr, this message translates to:
  /// **'Nom d\'utilisateur'**
  String get username;

  /// No description provided for @submit.
  ///
  /// In fr, this message translates to:
  /// **'Soumettre'**
  String get submit;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @continue_.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get continue_;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @update.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à jour'**
  String get update;

  /// No description provided for @back.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get back;

  /// No description provided for @next.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get next;

  /// No description provided for @previous.
  ///
  /// In fr, this message translates to:
  /// **'Précédent'**
  String get previous;

  /// No description provided for @confirm.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get confirm;

  /// No description provided for @viewAll.
  ///
  /// In fr, this message translates to:
  /// **'Voir tout'**
  String get viewAll;

  /// No description provided for @viewMore.
  ///
  /// In fr, this message translates to:
  /// **'Voir plus'**
  String get viewMore;

  /// No description provided for @clearAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout effacer'**
  String get clearAll;

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @refresh.
  ///
  /// In fr, this message translates to:
  /// **'Rafraîchir'**
  String get refresh;

  /// No description provided for @close.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get close;

  /// No description provided for @loading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement...'**
  String get loading;

  /// No description provided for @success.
  ///
  /// In fr, this message translates to:
  /// **'Succès!'**
  String get success;

  /// No description provided for @error.
  ///
  /// In fr, this message translates to:
  /// **'Erreur!'**
  String get error;

  /// No description provided for @warning.
  ///
  /// In fr, this message translates to:
  /// **'Attention!'**
  String get warning;

  /// No description provided for @info.
  ///
  /// In fr, this message translates to:
  /// **'Information'**
  String get info;

  /// No description provided for @somethingWentWrong.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue'**
  String get somethingWentWrong;

  /// No description provided for @pleaseTryAgain.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez réessayer'**
  String get pleaseTryAgain;

  /// No description provided for @fieldRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ est requis'**
  String get fieldRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'Email invalide'**
  String get invalidEmail;

  /// No description provided for @invalidPhone.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone invalide'**
  String get invalidPhone;

  /// No description provided for @passwordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe doit contenir au moins 6 caractères'**
  String get passwordTooShort;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas'**
  String get passwordsDoNotMatch;

  /// No description provided for @invalidPostalCode.
  ///
  /// In fr, this message translates to:
  /// **'Code postal invalide'**
  String get invalidPostalCode;

  /// No description provided for @networkError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de connexion'**
  String get networkError;

  /// No description provided for @serverError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur serveur'**
  String get serverError;

  /// No description provided for @unknownError.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur inattendue est survenue'**
  String get unknownError;

  /// No description provided for @sessionExpired.
  ///
  /// In fr, this message translates to:
  /// **'Session expirée. Veuillez vous reconnecter'**
  String get sessionExpired;

  /// No description provided for @unauthorized.
  ///
  /// In fr, this message translates to:
  /// **'Non autorisé'**
  String get unauthorized;

  /// No description provided for @forbidden.
  ///
  /// In fr, this message translates to:
  /// **'Accès interdit'**
  String get forbidden;

  /// No description provided for @notFound.
  ///
  /// In fr, this message translates to:
  /// **'Ressource non trouvée'**
  String get notFound;

  /// No description provided for @noInternet.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion internet'**
  String get noInternet;

  /// No description provided for @profileCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Profil complété avec succès!'**
  String get profileCompleted;

  /// No description provided for @storeCreated.
  ///
  /// In fr, this message translates to:
  /// **'Magasin créé avec succès!'**
  String get storeCreated;

  /// No description provided for @storeUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Magasin mis à jour avec succès!'**
  String get storeUpdated;

  /// No description provided for @imageUploaded.
  ///
  /// In fr, this message translates to:
  /// **'Image téléchargée avec succès!'**
  String get imageUploaded;

  /// No description provided for @orderPlaced.
  ///
  /// In fr, this message translates to:
  /// **'Commande passée avec succès!'**
  String get orderPlaced;

  /// No description provided for @changesSaved.
  ///
  /// In fr, this message translates to:
  /// **'Modifications enregistrées!'**
  String get changesSaved;

  /// No description provided for @home.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get home;

  /// No description provided for @profile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settings;

  /// No description provided for @ordersTab.
  ///
  /// In fr, this message translates to:
  /// **'Commandes'**
  String get ordersTab;

  /// No description provided for @products.
  ///
  /// In fr, this message translates to:
  /// **'Produits'**
  String get products;

  /// No description provided for @categories.
  ///
  /// In fr, this message translates to:
  /// **'Catégories'**
  String get categories;

  /// No description provided for @favorites.
  ///
  /// In fr, this message translates to:
  /// **'Favoris'**
  String get favorites;

  /// No description provided for @cart.
  ///
  /// In fr, this message translates to:
  /// **'Panier'**
  String get cart;

  /// No description provided for @notifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @productName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du produit'**
  String get productName;

  /// No description provided for @productPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get productPrice;

  /// No description provided for @productDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get productDescription;

  /// No description provided for @productCategory.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get productCategory;

  /// No description provided for @addToCart.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter au panier'**
  String get addToCart;

  /// No description provided for @addToFavorites.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter aux favoris'**
  String get addToFavorites;

  /// No description provided for @inStock.
  ///
  /// In fr, this message translates to:
  /// **'En stock'**
  String get inStock;

  /// No description provided for @outOfStock.
  ///
  /// In fr, this message translates to:
  /// **'Rupture de stock'**
  String get outOfStock;

  /// No description provided for @regularPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix régulier'**
  String get regularPrice;

  /// No description provided for @salePrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix de vente'**
  String get salePrice;

  /// No description provided for @productStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut du produit'**
  String get productStatus;

  /// No description provided for @published.
  ///
  /// In fr, this message translates to:
  /// **'Publié'**
  String get published;

  /// No description provided for @pending.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get pending;

  /// No description provided for @draft.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon'**
  String get draft;

  /// No description provided for @all.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get all;

  /// No description provided for @noProductsFound.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit trouvé'**
  String get noProductsFound;

  /// No description provided for @noProductsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit trouvé pour ce statut.'**
  String get noProductsMessage;

  /// No description provided for @productUpdatedSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Produit mis à jour avec succès'**
  String get productUpdatedSuccess;

  /// No description provided for @saveChanges.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer les modifications'**
  String get saveChanges;

  /// No description provided for @saving.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrement...'**
  String get saving;

  /// No description provided for @editProduct.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le produit'**
  String get editProduct;

  /// No description provided for @productImages.
  ///
  /// In fr, this message translates to:
  /// **'Images du produit'**
  String get productImages;

  /// No description provided for @productInfo.
  ///
  /// In fr, this message translates to:
  /// **'Informations'**
  String get productInfo;

  /// No description provided for @stock.
  ///
  /// In fr, this message translates to:
  /// **'Stock'**
  String get stock;

  /// No description provided for @sale.
  ///
  /// In fr, this message translates to:
  /// **'Vente'**
  String get sale;

  /// No description provided for @purchasable.
  ///
  /// In fr, this message translates to:
  /// **'Achetable'**
  String get purchasable;

  /// No description provided for @notPurchasable.
  ///
  /// In fr, this message translates to:
  /// **'Non achetable'**
  String get notPurchasable;

  /// No description provided for @fullDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description complète'**
  String get fullDescription;

  /// No description provided for @editProductButton.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le produit'**
  String get editProductButton;

  /// No description provided for @errorLoadingProducts.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du chargement des produits'**
  String get errorLoadingProducts;

  /// No description provided for @errorLoadingProduct.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du chargement du produit'**
  String get errorLoadingProduct;

  /// No description provided for @errorLoadingMyProducts.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du chargement de vos produits'**
  String get errorLoadingMyProducts;

  /// No description provided for @errorLoadingVendorProducts.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du chargement des produits du vendeur'**
  String get errorLoadingVendorProducts;

  /// No description provided for @errorLoadingCategoryProducts.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du chargement des produits par catégorie'**
  String get errorLoadingCategoryProducts;

  /// No description provided for @errorLoadingTagProducts.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du chargement des produits par tag'**
  String get errorLoadingTagProducts;

  /// No description provided for @errorCreatingProduct.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de la création du produit'**
  String get errorCreatingProduct;

  /// No description provided for @errorUpdatingProduct.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de la mise à jour du produit'**
  String get errorUpdatingProduct;

  /// No description provided for @errorSearchingProducts.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de la recherche de produits'**
  String get errorSearchingProducts;

  /// No description provided for @errorLoadingFeaturedProducts.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du chargement des produits vedettes'**
  String get errorLoadingFeaturedProducts;

  /// No description provided for @errorDeletingProduct.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de la suppression du produit.'**
  String get errorDeletingProduct;

  /// No description provided for @cartEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Panier vide'**
  String get cartEmpty;

  /// No description provided for @cartEmptyMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre panier est vide. Commencez à ajouter des produits!'**
  String get cartEmptyMessage;

  /// No description provided for @checkout.
  ///
  /// In fr, this message translates to:
  /// **'Passer à la caisse'**
  String get checkout;

  /// No description provided for @subtotal.
  ///
  /// In fr, this message translates to:
  /// **'Sous-total'**
  String get subtotal;

  /// No description provided for @shipping.
  ///
  /// In fr, this message translates to:
  /// **'Livraison'**
  String get shipping;

  /// No description provided for @tax.
  ///
  /// In fr, this message translates to:
  /// **'Taxes'**
  String get tax;

  /// No description provided for @totalPrice.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get totalPrice;

  /// No description provided for @remove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get remove;

  /// No description provided for @updateCart.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à jour le panier'**
  String get updateCart;

  /// No description provided for @yourCart.
  ///
  /// In fr, this message translates to:
  /// **'Votre panier'**
  String get yourCart;

  /// No description provided for @bookNow.
  ///
  /// In fr, this message translates to:
  /// **'Réserver'**
  String get bookNow;

  /// No description provided for @continueShopping.
  ///
  /// In fr, this message translates to:
  /// **'Continuer vos achats'**
  String get continueShopping;

  /// No description provided for @selectImage.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner une image'**
  String get selectImage;

  /// No description provided for @takePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In fr, this message translates to:
  /// **'Choisir de la galerie'**
  String get chooseFromGallery;

  /// No description provided for @imageError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de la sélection de l\'image'**
  String get imageError;

  /// No description provided for @imageTooLarge.
  ///
  /// In fr, this message translates to:
  /// **'L\'image ne doit pas dépasser 5MB'**
  String get imageTooLarge;

  /// No description provided for @imageUploadError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du téléchargement de l\'image'**
  String get imageUploadError;

  /// No description provided for @myProfile.
  ///
  /// In fr, this message translates to:
  /// **'Mon profil'**
  String get myProfile;

  /// No description provided for @editProfile.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get editProfile;

  /// No description provided for @changePassword.
  ///
  /// In fr, this message translates to:
  /// **'Changer le mot de passe'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe actuel'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau mot de passe'**
  String get newPassword;

  /// No description provided for @personalInfo.
  ///
  /// In fr, this message translates to:
  /// **'Informations personnelles'**
  String get personalInfo;

  /// No description provided for @enterFirstName.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre prénom'**
  String get enterFirstName;

  /// No description provided for @enterLastName.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre nom'**
  String get enterLastName;

  /// No description provided for @firstNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Prénom requis'**
  String get firstNameRequired;

  /// No description provided for @lastNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Nom requis'**
  String get lastNameRequired;

  /// No description provided for @profileUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Profil mis à jour avec succès!'**
  String get profileUpdated;

  /// No description provided for @guest.
  ///
  /// In fr, this message translates to:
  /// **'Invité'**
  String get guest;

  /// No description provided for @noEmail.
  ///
  /// In fr, this message translates to:
  /// **'Pas d\'email'**
  String get noEmail;

  /// No description provided for @myOrders.
  ///
  /// In fr, this message translates to:
  /// **'Mes commandes'**
  String get myOrders;

  /// No description provided for @myCart.
  ///
  /// In fr, this message translates to:
  /// **'Mon panier'**
  String get myCart;

  /// No description provided for @myProducts.
  ///
  /// In fr, this message translates to:
  /// **'Mes produits'**
  String get myProducts;

  /// No description provided for @editStoreInfo.
  ///
  /// In fr, this message translates to:
  /// **'Modifier informations magasin'**
  String get editStoreInfo;

  /// No description provided for @contactUs.
  ///
  /// In fr, this message translates to:
  /// **'Nous contacter'**
  String get contactUs;

  /// No description provided for @contactUsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Merci de nous contacter sur cet email : contact@ecoplat.tn'**
  String get contactUsMessage;

  /// No description provided for @privacyPolicy.
  ///
  /// In fr, this message translates to:
  /// **'Politique de confidentialité'**
  String get privacyPolicy;

  /// No description provided for @deleteAccount.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get deleteAccount;

  /// No description provided for @confirmDeleteAccount.
  ///
  /// In fr, this message translates to:
  /// **'Confirmation de suppression'**
  String get confirmDeleteAccount;

  /// No description provided for @confirmDeleteAccountMessage.
  ///
  /// In fr, this message translates to:
  /// **'Cette action est définitive.\nToutes vos données seront supprimées.\n\nVoulez-vous continuer ?'**
  String get confirmDeleteAccountMessage;

  /// No description provided for @deletingAccount.
  ///
  /// In fr, this message translates to:
  /// **'Suppression du compte...'**
  String get deletingAccount;

  /// No description provided for @logout.
  ///
  /// In fr, this message translates to:
  /// **'Déconnexion'**
  String get logout;

  /// No description provided for @myActivity.
  ///
  /// In fr, this message translates to:
  /// **'MON ACTIVITÉ'**
  String get myActivity;

  /// No description provided for @ecoMember.
  ///
  /// In fr, this message translates to:
  /// **'Eco member'**
  String get ecoMember;

  /// No description provided for @account.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get account;

  /// No description provided for @accountSettings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres du compte'**
  String get accountSettings;

  /// No description provided for @editProfileSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier vos informations personnelles'**
  String get editProfileSubtitle;

  /// No description provided for @changePasswordSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier votre mot de passe'**
  String get changePasswordSubtitle;

  /// No description provided for @changePhoneNumber.
  ///
  /// In fr, this message translates to:
  /// **'Changer le numéro de téléphone'**
  String get changePhoneNumber;

  /// No description provided for @changePhoneNumberSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier votre numéro de téléphone'**
  String get changePhoneNumberSubtitle;

  /// No description provided for @enterCurrentPassword.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre mot de passe actuel'**
  String get enterCurrentPassword;

  /// No description provided for @enterNewPassword.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre nouveau mot de passe'**
  String get enterNewPassword;

  /// No description provided for @confirmNewPassword.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez votre nouveau mot de passe'**
  String get confirmNewPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe changé avec succès!'**
  String get passwordChanged;

  /// No description provided for @errorChangingPassword.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du changement de mot de passe'**
  String get errorChangingPassword;

  /// No description provided for @phoneUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone mis à jour avec succès!'**
  String get phoneUpdated;

  /// No description provided for @errorUpdatingPhone.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de la mise à jour du téléphone'**
  String get errorUpdatingPhone;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre numéro de téléphone'**
  String get enterPhoneNumber;

  /// No description provided for @theme.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get theme;

  /// No description provided for @lightTheme.
  ///
  /// In fr, this message translates to:
  /// **'Clair'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In fr, this message translates to:
  /// **'Sombre'**
  String get darkTheme;

  /// No description provided for @systemTheme.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get systemTheme;

  /// No description provided for @language.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get language;

  /// No description provided for @notificationsSettings.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notificationsSettings;

  /// No description provided for @locationSettings.
  ///
  /// In fr, this message translates to:
  /// **'Localisation'**
  String get locationSettings;

  /// No description provided for @privacy.
  ///
  /// In fr, this message translates to:
  /// **'Confidentialité'**
  String get privacy;

  /// No description provided for @terms.
  ///
  /// In fr, this message translates to:
  /// **'Conditions d\'utilisation'**
  String get terms;

  /// No description provided for @about.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get about;

  /// No description provided for @version.
  ///
  /// In fr, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @changeSpace.
  ///
  /// In fr, this message translates to:
  /// **'Changer l\'espace profil?'**
  String get changeSpace;

  /// No description provided for @or.
  ///
  /// In fr, this message translates to:
  /// **'OU'**
  String get or;

  /// No description provided for @noInternetConnection.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion internet'**
  String get noInternetConnection;

  /// No description provided for @connectionRestored.
  ///
  /// In fr, this message translates to:
  /// **'Connexion rétablie'**
  String get connectionRestored;

  /// No description provided for @loadingFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échec du chargement'**
  String get loadingFailed;

  /// No description provided for @dataNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Données non trouvées'**
  String get dataNotFound;

  /// No description provided for @emptyStateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rien à afficher'**
  String get emptyStateTitle;

  /// No description provided for @emptyStateMessage.
  ///
  /// In fr, this message translates to:
  /// **'Il n\'y a rien ici pour le moment'**
  String get emptyStateMessage;

  /// No description provided for @storeAddressHint.
  ///
  /// In fr, this message translates to:
  /// **'Entrez l\'adresse de votre magasin'**
  String get storeAddressHint;

  /// No description provided for @pleaseFillAddress.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez remplir les détails de l\'adresse'**
  String get pleaseFillAddress;

  /// No description provided for @pleaseSelectImage.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez sélectionner une image'**
  String get pleaseSelectImage;

  /// No description provided for @profileCompleteSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Profil complété avec succès!'**
  String get profileCompleteSuccess;

  /// No description provided for @storeProfileError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger le profil du store'**
  String get storeProfileError;

  /// No description provided for @selectStoreLogo.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner le logo du magasin'**
  String get selectStoreLogo;

  /// No description provided for @uploadStoreImage.
  ///
  /// In fr, this message translates to:
  /// **'Télécharger l\'image du magasin'**
  String get uploadStoreImage;

  /// No description provided for @continueText.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get continueText;

  /// No description provided for @finish.
  ///
  /// In fr, this message translates to:
  /// **'Terminer'**
  String get finish;

  /// No description provided for @previousStep.
  ///
  /// In fr, this message translates to:
  /// **'Précédent'**
  String get previousStep;

  /// No description provided for @logoSelected.
  ///
  /// In fr, this message translates to:
  /// **'Logo sélectionné ✓'**
  String get logoSelected;

  /// No description provided for @pleaseSelectLogo.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez sélectionner une image pour le logo'**
  String get pleaseSelectLogo;

  /// No description provided for @welcomeToEcoplat.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue sur Ecoplat'**
  String get welcomeToEcoplat;

  /// No description provided for @enterEmailPassword.
  ///
  /// In fr, this message translates to:
  /// **'Entrer votre email et mot de passe'**
  String get enterEmailPassword;

  /// No description provided for @noAccount.
  ///
  /// In fr, this message translates to:
  /// **'Pas de compte?'**
  String get noAccount;

  /// No description provided for @createOne.
  ///
  /// In fr, this message translates to:
  /// **'Créer un'**
  String get createOne;

  /// No description provided for @changeProfileSpace.
  ///
  /// In fr, this message translates to:
  /// **'Changer l\'espace profil?'**
  String get changeProfileSpace;

  /// No description provided for @loadingStoreProfile.
  ///
  /// In fr, this message translates to:
  /// **'Chargement du profil...'**
  String get loadingStoreProfile;

  /// No description provided for @createAccountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get createAccountTitle;

  /// No description provided for @signUpDescription.
  ///
  /// In fr, this message translates to:
  /// **'Entrez votre nom, email et mot de passe pour vous inscrire.'**
  String get signUpDescription;

  /// No description provided for @storeSignUpDescription.
  ///
  /// In fr, this message translates to:
  /// **'Entrez vos informations générales pour vous inscrire en tant que magasin.'**
  String get storeSignUpDescription;

  /// No description provided for @storeInfoLabel.
  ///
  /// In fr, this message translates to:
  /// **'Informations du magasin'**
  String get storeInfoLabel;

  /// No description provided for @storeNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom du magasin'**
  String get storeNameLabel;

  /// No description provided for @storeDescriptionLabel.
  ///
  /// In fr, this message translates to:
  /// **'Description du magasin'**
  String get storeDescriptionLabel;

  /// No description provided for @storePhoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone du magasin'**
  String get storePhoneLabel;

  /// No description provided for @storeEmailLabel.
  ///
  /// In fr, this message translates to:
  /// **'Email du magasin'**
  String get storeEmailLabel;

  /// No description provided for @newProduct.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau produit'**
  String get newProduct;

  /// No description provided for @addProduct.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter le produit'**
  String get addProduct;

  /// No description provided for @addingProduct.
  ///
  /// In fr, this message translates to:
  /// **'Ajout du produit...'**
  String get addingProduct;

  /// No description provided for @productAddedSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Produit ajouté avec succès!'**
  String get productAddedSuccess;

  /// No description provided for @errorAddingProduct.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de l\'ajout du produit'**
  String get errorAddingProduct;

  /// No description provided for @errorLoadingCategories.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du chargement des catégories'**
  String get errorLoadingCategories;

  /// No description provided for @userNotLoggedIn.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur non connecté'**
  String get userNotLoggedIn;

  /// No description provided for @pleaseSelectCategory.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez sélectionner une catégorie'**
  String get pleaseSelectCategory;

  /// No description provided for @tapToAddImage.
  ///
  /// In fr, this message translates to:
  /// **'Appuyez pour ajouter une image'**
  String get tapToAddImage;

  /// No description provided for @productNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom du produit'**
  String get productNameHint;

  /// No description provided for @price.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get price;

  /// No description provided for @priceHint.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get priceHint;

  /// No description provided for @optional.
  ///
  /// In fr, this message translates to:
  /// **'Optionnel'**
  String get optional;

  /// No description provided for @category.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get category;

  /// No description provided for @selectCategory.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner une catégorie'**
  String get selectCategory;

  /// No description provided for @loadingCategories.
  ///
  /// In fr, this message translates to:
  /// **'Chargement des catégories...'**
  String get loadingCategories;

  /// No description provided for @shortDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description courte'**
  String get shortDescription;

  /// No description provided for @shortDescriptionHint.
  ///
  /// In fr, this message translates to:
  /// **'Description courte du produit'**
  String get shortDescriptionHint;

  /// No description provided for @descriptionHint.
  ///
  /// In fr, this message translates to:
  /// **'Description complète du produit'**
  String get descriptionHint;

  /// No description provided for @stockManagement.
  ///
  /// In fr, this message translates to:
  /// **'Gestion du stock'**
  String get stockManagement;

  /// No description provided for @manageStock.
  ///
  /// In fr, this message translates to:
  /// **'Gérer le stock'**
  String get manageStock;

  /// No description provided for @manageStockSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Activer le suivi de l\'inventaire pour ce produit'**
  String get manageStockSubtitle;

  /// No description provided for @stockQuantity.
  ///
  /// In fr, this message translates to:
  /// **'Quantité en stock'**
  String get stockQuantity;

  /// No description provided for @stockQuantityHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex: 100'**
  String get stockQuantityHint;

  /// No description provided for @pleaseEnterStockQuantity.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez entrer la quantité en stock'**
  String get pleaseEnterStockQuantity;

  /// No description provided for @lowStockThreshold.
  ///
  /// In fr, this message translates to:
  /// **'Seuil de stock faible'**
  String get lowStockThreshold;

  /// No description provided for @lowStockThresholdHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex: 10 (Optionnel)'**
  String get lowStockThresholdHint;

  /// No description provided for @stockStatus.
  ///
  /// In fr, this message translates to:
  /// **'Statut du stock'**
  String get stockStatus;

  /// No description provided for @onBackorder.
  ///
  /// In fr, this message translates to:
  /// **'En commande'**
  String get onBackorder;

  /// No description provided for @backorders.
  ///
  /// In fr, this message translates to:
  /// **'Commandes en attente'**
  String get backorders;

  /// No description provided for @backordersNo.
  ///
  /// In fr, this message translates to:
  /// **'Ne pas autoriser'**
  String get backordersNo;

  /// No description provided for @backordersNotify.
  ///
  /// In fr, this message translates to:
  /// **'Autoriser avec notification'**
  String get backordersNotify;

  /// No description provided for @backordersYes.
  ///
  /// In fr, this message translates to:
  /// **'Autoriser'**
  String get backordersYes;

  /// No description provided for @soldIndividually.
  ///
  /// In fr, this message translates to:
  /// **'Vendu individuellement'**
  String get soldIndividually;

  /// No description provided for @soldIndividuallySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Limiter à un article par commande'**
  String get soldIndividuallySubtitle;

  /// No description provided for @apiConfigMissing.
  ///
  /// In fr, this message translates to:
  /// **'Configuration API manquante'**
  String get apiConfigMissing;

  /// No description provided for @dashboard.
  ///
  /// In fr, this message translates to:
  /// **'Tableau de bord'**
  String get dashboard;

  /// No description provided for @loadingDashboard.
  ///
  /// In fr, this message translates to:
  /// **'Chargement du tableau de bord...'**
  String get loadingDashboard;

  /// No description provided for @totalOrders.
  ///
  /// In fr, this message translates to:
  /// **'Total Commandes'**
  String get totalOrders;

  /// No description provided for @publishedProducts.
  ///
  /// In fr, this message translates to:
  /// **'Produits Publiés'**
  String get publishedProducts;

  /// No description provided for @draftProducts.
  ///
  /// In fr, this message translates to:
  /// **'Produits Brouillon'**
  String get draftProducts;

  /// No description provided for @weeklySales.
  ///
  /// In fr, this message translates to:
  /// **'Ventes Hebdomadaires'**
  String get weeklySales;

  /// No description provided for @orderStatusDistribution.
  ///
  /// In fr, this message translates to:
  /// **'Statut des Commandes'**
  String get orderStatusDistribution;

  /// No description provided for @mon.
  ///
  /// In fr, this message translates to:
  /// **'Lun'**
  String get mon;

  /// No description provided for @tue.
  ///
  /// In fr, this message translates to:
  /// **'Mar'**
  String get tue;

  /// No description provided for @wed.
  ///
  /// In fr, this message translates to:
  /// **'Mer'**
  String get wed;

  /// No description provided for @thu.
  ///
  /// In fr, this message translates to:
  /// **'Jeu'**
  String get thu;

  /// No description provided for @fri.
  ///
  /// In fr, this message translates to:
  /// **'Ven'**
  String get fri;

  /// No description provided for @sat.
  ///
  /// In fr, this message translates to:
  /// **'Sam'**
  String get sat;

  /// No description provided for @sun.
  ///
  /// In fr, this message translates to:
  /// **'Dim'**
  String get sun;

  /// No description provided for @noStoreOrdersMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucune commande trouvée.'**
  String get noStoreOrdersMessage;

  /// No description provided for @loadingOrders.
  ///
  /// In fr, this message translates to:
  /// **'Chargement des commandes...'**
  String get loadingOrders;

  /// No description provided for @editStoreProfile.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil magasin'**
  String get editStoreProfile;

  /// No description provided for @storeProfileUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Profil magasin mis à jour avec succès!'**
  String get storeProfileUpdated;

  /// No description provided for @storeNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Entrez le nom de votre boutique'**
  String get storeNameHint;

  /// No description provided for @storePhoneHint.
  ///
  /// In fr, this message translates to:
  /// **'Entrez le numéro de téléphone'**
  String get storePhoneHint;

  /// No description provided for @addressLine1.
  ///
  /// In fr, this message translates to:
  /// **'Adresse ligne 1'**
  String get addressLine1;

  /// No description provided for @addressLine1Hint.
  ///
  /// In fr, this message translates to:
  /// **'Entrez l\'adresse ligne 1'**
  String get addressLine1Hint;

  /// No description provided for @addressLine2.
  ///
  /// In fr, this message translates to:
  /// **'Adresse ligne 2'**
  String get addressLine2;

  /// No description provided for @addressLine2Hint.
  ///
  /// In fr, this message translates to:
  /// **'Entrez l\'adresse ligne 2 (optionnel)'**
  String get addressLine2Hint;

  /// No description provided for @cityHint.
  ///
  /// In fr, this message translates to:
  /// **'Entrez la ville'**
  String get cityHint;

  /// No description provided for @postalCodeHint.
  ///
  /// In fr, this message translates to:
  /// **'Entrez le code postal'**
  String get postalCodeHint;

  /// No description provided for @stateRegion.
  ///
  /// In fr, this message translates to:
  /// **'État / Région'**
  String get stateRegion;

  /// No description provided for @stateRegionHint.
  ///
  /// In fr, this message translates to:
  /// **'Entrez l\'état ou la région'**
  String get stateRegionHint;

  /// No description provided for @countryHint.
  ///
  /// In fr, this message translates to:
  /// **'Pays'**
  String get countryHint;

  /// No description provided for @add.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get add;

  /// No description provided for @locationPermission.
  ///
  /// In fr, this message translates to:
  /// **'Permission de localisation'**
  String get locationPermission;

  /// No description provided for @locationPermissionRequired.
  ///
  /// In fr, this message translates to:
  /// **'Autorisation de localisation requise'**
  String get locationPermissionRequired;

  /// No description provided for @locationPermissionDescription.
  ///
  /// In fr, this message translates to:
  /// **'Pour vous offrir la meilleure expérience, nous avons besoin de votre position pour trouver les commerces près de chez vous.'**
  String get locationPermissionDescription;

  /// No description provided for @allowLocation.
  ///
  /// In fr, this message translates to:
  /// **'Autoriser la localisation'**
  String get allowLocation;

  /// No description provided for @skipForNow.
  ///
  /// In fr, this message translates to:
  /// **'Passer pour l\'instant'**
  String get skipForNow;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In fr, this message translates to:
  /// **'Permission de localisation refusée'**
  String get locationPermissionDenied;

  /// No description provided for @errorGettingLocation.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de la récupération de votre position'**
  String get errorGettingLocation;

  /// No description provided for @loadingLocation.
  ///
  /// In fr, this message translates to:
  /// **'Chargement de votre position...'**
  String get loadingLocation;

  /// No description provided for @errorLoadingLocation.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du chargement de votre position'**
  String get errorLoadingLocation;

  /// No description provided for @locationSkipped.
  ///
  /// In fr, this message translates to:
  /// **'Vous allez voir tous les restaurants disponibles'**
  String get locationSkipped;

  /// No description provided for @locationServiceDisabled.
  ///
  /// In fr, this message translates to:
  /// **'Service de localisation désactivé. Veuillez l\'activer dans les paramètres.'**
  String get locationServiceDisabled;

  /// No description provided for @locationPermissionDeniedMessage.
  ///
  /// In fr, this message translates to:
  /// **'Permission refusée, vous allez voir tous les restaurants'**
  String get locationPermissionDeniedMessage;

  /// No description provided for @locationSettingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Autorisation de localisation'**
  String get locationSettingsTitle;

  /// No description provided for @locationSettingsMessage.
  ///
  /// In fr, this message translates to:
  /// **'La permission de localisation est nécessaire pour trouver les restaurants près de chez vous. Veuillez l\'autoriser dans les paramètres.'**
  String get locationSettingsMessage;

  /// No description provided for @openSettings.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir les paramètres'**
  String get openSettings;

  /// No description provided for @gettingLocation.
  ///
  /// In fr, this message translates to:
  /// **'Récupération de votre position...'**
  String get gettingLocation;

  /// No description provided for @locationSaved.
  ///
  /// In fr, this message translates to:
  /// **'Position enregistrée avec succès!'**
  String get locationSaved;

  /// No description provided for @tapToAdjustPosition.
  ///
  /// In fr, this message translates to:
  /// **'Appuyez pour ajuster votre position'**
  String get tapToAdjustPosition;

  /// No description provided for @confirmMyPosition.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer ma position'**
  String get confirmMyPosition;

  /// No description provided for @gettingAddress.
  ///
  /// In fr, this message translates to:
  /// **'Récupération de l\'adresse...'**
  String get gettingAddress;

  /// No description provided for @tapMapToAdjust.
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez appuyer sur la carte pour ajuster votre position.'**
  String get tapMapToAdjust;

  /// No description provided for @welcomeMessage.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue sur notre app EcoPlat ! Profitez de repas à moitié prix tout en protégeant l\'environnement'**
  String get welcomeMessage;

  /// No description provided for @clientSpace.
  ///
  /// In fr, this message translates to:
  /// **'Espace Client'**
  String get clientSpace;

  /// No description provided for @storeSpace.
  ///
  /// In fr, this message translates to:
  /// **'Espace Commercial'**
  String get storeSpace;

  /// No description provided for @contactUsQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Contactez nous?'**
  String get contactUsQuestion;

  /// No description provided for @errorLoadingSpace.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors du chargement de l\'espace'**
  String get errorLoadingSpace;

  /// No description provided for @getStarted.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get getStarted;

  /// No description provided for @onboardingTitle1.
  ///
  /// In fr, this message translates to:
  /// **'Tous vos favoris'**
  String get onboardingTitle1;

  /// No description provided for @onboardingText1.
  ///
  /// In fr, this message translates to:
  /// **'Commandez depuis les meilleurs restaurants locaux\navec une livraison facile et à la demande.'**
  String get onboardingText1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In fr, this message translates to:
  /// **'Livraison gratuite'**
  String get onboardingTitle2;

  /// No description provided for @onboardingText2.
  ///
  /// In fr, this message translates to:
  /// **'Livraison gratuite pour les nouveaux clients via Apple Pay\net autres méthodes de paiement.'**
  String get onboardingText2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre nourriture'**
  String get onboardingTitle3;

  /// No description provided for @onboardingText3.
  ///
  /// In fr, this message translates to:
  /// **'Trouvez facilement votre type de nourriture préférée\net vous serez livré dans un large éventail.'**
  String get onboardingText3;

  /// No description provided for @restaurants.
  ///
  /// In fr, this message translates to:
  /// **'Restaurants'**
  String get restaurants;

  /// No description provided for @searchRestaurantHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un restaurant...'**
  String get searchRestaurantHint;

  /// No description provided for @loadingRestaurants.
  ///
  /// In fr, this message translates to:
  /// **'Chargement des restaurants...'**
  String get loadingRestaurants;

  /// No description provided for @noRestaurants.
  ///
  /// In fr, this message translates to:
  /// **'Aucun restaurant disponible'**
  String get noRestaurants;

  /// No description provided for @noRestaurantsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucun restaurant trouvé pour le moment.'**
  String get noRestaurantsMessage;

  /// No description provided for @unknownStore.
  ///
  /// In fr, this message translates to:
  /// **'Magasin inconnu'**
  String get unknownStore;

  /// No description provided for @various.
  ///
  /// In fr, this message translates to:
  /// **'Various'**
  String get various;

  /// No description provided for @uncategorized.
  ///
  /// In fr, this message translates to:
  /// **'Non catégorisé'**
  String get uncategorized;

  /// No description provided for @noSearchResults.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat'**
  String get noSearchResults;

  /// No description provided for @noSearchResultsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucun restaurant ne correspond à votre recherche.'**
  String get noSearchResultsMessage;

  /// No description provided for @clearSearch.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la recherche'**
  String get clearSearch;

  /// No description provided for @results.
  ///
  /// In fr, this message translates to:
  /// **'résultats'**
  String get results;

  /// No description provided for @reset.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get reset;

  /// No description provided for @searchProductHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un produit...'**
  String get searchProductHint;

  /// No description provided for @searchForProducts.
  ///
  /// In fr, this message translates to:
  /// **'Recherchez un produit pour commencer'**
  String get searchForProducts;

  /// No description provided for @loadingProducts.
  ///
  /// In fr, this message translates to:
  /// **'Chargement des produits...'**
  String get loadingProducts;

  /// No description provided for @noProductsAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit disponible'**
  String get noProductsAvailable;

  /// No description provided for @noProductsHomeMessage.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit trouvé. Essayez de réinitialiser les filtres.'**
  String get noProductsHomeMessage;

  /// No description provided for @noDescription.
  ///
  /// In fr, this message translates to:
  /// **'Aucune description disponible'**
  String get noDescription;

  /// No description provided for @open.
  ///
  /// In fr, this message translates to:
  /// **'Ouvert'**
  String get open;

  /// No description provided for @priceRange.
  ///
  /// In fr, this message translates to:
  /// **'Price Range'**
  String get priceRange;

  /// No description provided for @cookieSandwich.
  ///
  /// In fr, this message translates to:
  /// **'Cookie Sandwich'**
  String get cookieSandwich;

  /// No description provided for @cookieSandwichDescription.
  ///
  /// In fr, this message translates to:
  /// **'Shortbread, chocolate turtle cookies, and red velvet. 8 ounces cream cheese, softened.'**
  String get cookieSandwichDescription;

  /// No description provided for @required.
  ///
  /// In fr, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @paymentMethods.
  ///
  /// In fr, this message translates to:
  /// **'Méthodes de paiement'**
  String get paymentMethods;

  /// No description provided for @noPaymentMethods.
  ///
  /// In fr, this message translates to:
  /// **'Aucune méthode de paiement'**
  String get noPaymentMethods;

  /// No description provided for @addPaymentMethod.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une méthode de paiement'**
  String get addPaymentMethod;

  /// No description provided for @defaultPayment.
  ///
  /// In fr, this message translates to:
  /// **'Par défaut'**
  String get defaultPayment;

  /// No description provided for @cardHolder.
  ///
  /// In fr, this message translates to:
  /// **'Titulaire'**
  String get cardHolder;

  /// No description provided for @expiryDate.
  ///
  /// In fr, this message translates to:
  /// **'Date d\'expiration'**
  String get expiryDate;

  /// No description provided for @setDefault.
  ///
  /// In fr, this message translates to:
  /// **'Définir comme défaut'**
  String get setDefault;

  /// No description provided for @loadingPaymentMethods.
  ///
  /// In fr, this message translates to:
  /// **'Chargement des méthodes de paiement...'**
  String get loadingPaymentMethods;

  /// No description provided for @confirmDeletePaymentMessage.
  ///
  /// In fr, this message translates to:
  /// **'Êtes-vous sûr de vouloir supprimer cette carte'**
  String get confirmDeletePaymentMessage;

  /// No description provided for @paymentMethodDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Méthode de paiement supprimée avec succès!'**
  String get paymentMethodDeleted;

  /// No description provided for @editPaymentMethod.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la carte'**
  String get editPaymentMethod;

  /// No description provided for @noPaymentMethodsMessage.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez votre première carte de paiement'**
  String get noPaymentMethodsMessage;

  /// No description provided for @cardType.
  ///
  /// In fr, this message translates to:
  /// **'Type de carte'**
  String get cardType;

  /// No description provided for @cardNumber.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de carte'**
  String get cardNumber;

  /// No description provided for @paymentMethodAdded.
  ///
  /// In fr, this message translates to:
  /// **'Carte ajoutée avec succès'**
  String get paymentMethodAdded;

  /// No description provided for @paymentMethodUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Carte mise à jour avec succès'**
  String get paymentMethodUpdated;

  /// No description provided for @invalidCardNumber.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de carte invalide'**
  String get invalidCardNumber;

  /// No description provided for @invalidExpiryDate.
  ///
  /// In fr, this message translates to:
  /// **'Date d\'expiration invalide'**
  String get invalidExpiryDate;

  /// No description provided for @cardExpired.
  ///
  /// In fr, this message translates to:
  /// **'Cette carte a expiré'**
  String get cardExpired;

  /// No description provided for @cashOnDeliveryDescription.
  ///
  /// In fr, this message translates to:
  /// **'Le client paie à la réception de la commande.'**
  String get cashOnDeliveryDescription;

  /// No description provided for @onlinePaymentKonnect.
  ///
  /// In fr, this message translates to:
  /// **'Paiement en ligne Konnect'**
  String get onlinePaymentKonnect;

  /// No description provided for @onlinePaymentDescription.
  ///
  /// In fr, this message translates to:
  /// **'Le paiement par carte est effectué sur la page sécurisée Konnect pendant la commande.'**
  String get onlinePaymentDescription;

  /// No description provided for @dangerZone.
  ///
  /// In fr, this message translates to:
  /// **'Zone dangereuse'**
  String get dangerZone;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer définitivement votre compte et toutes vos données'**
  String get deleteAccountSubtitle;

  /// No description provided for @accountDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Compte supprimé avec succès!'**
  String get accountDeleted;

  /// No description provided for @confirmDelete.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer la suppression'**
  String get confirmDelete;

  /// No description provided for @errorUpdatingProfile.
  ///
  /// In fr, this message translates to:
  /// **'Erreur lors de la mise à jour du profil'**
  String get errorUpdatingProfile;

  /// No description provided for @selectPositionOnMap.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre position sur la carte ou saisissez une adresse.'**
  String get selectPositionOnMap;

  /// No description provided for @searchAddress.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une adresse'**
  String get searchAddress;

  /// No description provided for @selectAddress.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionner une adresse'**
  String get selectAddress;

  /// No description provided for @unknownAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse inconnue'**
  String get unknownAddress;

  /// No description provided for @tapOnMap.
  ///
  /// In fr, this message translates to:
  /// **'Appuyez sur la carte pour sélectionner votre adresse'**
  String get tapOnMap;

  /// No description provided for @confirmAddress.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer l\'adresse'**
  String get confirmAddress;

  /// No description provided for @selectValidAddress.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez sélectionner une adresse valide.'**
  String get selectValidAddress;

  /// No description provided for @addressNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Adresse non trouvée. Veuillez réessayer.'**
  String get addressNotFound;

  /// No description provided for @couldNotGetAddress.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'obtenir l\'adresse pour cette position.'**
  String get couldNotGetAddress;

  /// No description provided for @nearby.
  ///
  /// In fr, this message translates to:
  /// **'Nearby'**
  String get nearby;

  /// No description provided for @nearbyStores.
  ///
  /// In fr, this message translates to:
  /// **'Nearby Stores'**
  String get nearbyStores;

  /// No description provided for @noNearbyStores.
  ///
  /// In fr, this message translates to:
  /// **'No nearby stores found'**
  String get noNearbyStores;

  /// No description provided for @noNearbyStoresMessage.
  ///
  /// In fr, this message translates to:
  /// **'There are no stores within your area. Try adjusting your location or search radius.'**
  String get noNearbyStoresMessage;

  /// No description provided for @loadingNearbyStores.
  ///
  /// In fr, this message translates to:
  /// **'Loading nearby stores...'**
  String get loadingNearbyStores;

  /// No description provided for @errorLoadingNearbyStores.
  ///
  /// In fr, this message translates to:
  /// **'Error loading nearby stores'**
  String get errorLoadingNearbyStores;

  /// No description provided for @storesNearby.
  ///
  /// In fr, this message translates to:
  /// **'stores nearby'**
  String get storesNearby;

  /// No description provided for @distanceAway.
  ///
  /// In fr, this message translates to:
  /// **'away'**
  String get distanceAway;

  /// No description provided for @currentLocation.
  ///
  /// In fr, this message translates to:
  /// **'Your Location'**
  String get currentLocation;

  /// No description provided for @recenter.
  ///
  /// In fr, this message translates to:
  /// **'Recenter'**
  String get recenter;

  /// No description provided for @selectStore.
  ///
  /// In fr, this message translates to:
  /// **'Select a store to view details'**
  String get selectStore;

  /// No description provided for @errorCalculatingRoute.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de calculer le trajet'**
  String get errorCalculatingRoute;

  /// No description provided for @locatingStores.
  ///
  /// In fr, this message translates to:
  /// **'Localisation des magasins…'**
  String get locatingStores;

  /// No description provided for @viewStore.
  ///
  /// In fr, this message translates to:
  /// **'View Store'**
  String get viewStore;

  /// No description provided for @openNow.
  ///
  /// In fr, this message translates to:
  /// **'Open Now'**
  String get openNow;

  /// No description provided for @closed.
  ///
  /// In fr, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @currentPhoneNumber.
  ///
  /// In fr, this message translates to:
  /// **'Current Phone Number'**
  String get currentPhoneNumber;

  /// No description provided for @newPhoneNumber.
  ///
  /// In fr, this message translates to:
  /// **'New Phone Number'**
  String get newPhoneNumber;

  /// No description provided for @noPhoneNumberSet.
  ///
  /// In fr, this message translates to:
  /// **'No phone number set'**
  String get noPhoneNumberSet;

  /// No description provided for @addressSelected.
  ///
  /// In fr, this message translates to:
  /// **'Address selected successfully'**
  String get addressSelected;

  /// No description provided for @vendorNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications vendeur'**
  String get vendorNotifications;

  /// No description provided for @noNotificationsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune notification'**
  String get noNotificationsTitle;

  /// No description provided for @noNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez aucune notification pour le moment.'**
  String get noNotifications;

  /// No description provided for @noVendorNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez aucune notification de commande.'**
  String get noVendorNotifications;

  /// No description provided for @markAllAsRead.
  ///
  /// In fr, this message translates to:
  /// **'Tout marquer comme lu'**
  String get markAllAsRead;

  /// No description provided for @deleteAllNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer toutes les notifications'**
  String get deleteAllNotifications;

  /// No description provided for @deleteAllNotificationsConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Êtes-vous sûr de vouloir supprimer toutes vos notifications ?'**
  String get deleteAllNotificationsConfirm;

  /// No description provided for @allNotificationsMarkedAsRead.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les notifications ont été marquées comme lues.'**
  String get allNotificationsMarkedAsRead;

  /// No description provided for @allNotificationsDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les notifications ont été supprimées.'**
  String get allNotificationsDeleted;

  /// No description provided for @deleteAll.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer tout'**
  String get deleteAll;

  /// No description provided for @reserveYourOrder.
  ///
  /// In fr, this message translates to:
  /// **'Réserver votre commande'**
  String get reserveYourOrder;

  /// No description provided for @bookingInstructions.
  ///
  /// In fr, this message translates to:
  /// **'Pour finaliser votre réservation, veuillez compléter les champs obligatoires.'**
  String get bookingInstructions;

  /// No description provided for @useSavedInfo.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser mes informations enregistrées'**
  String get useSavedInfo;

  /// No description provided for @emailRequired.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez entrer votre email'**
  String get emailRequired;

  /// No description provided for @phoneRequired.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez entrer votre numéro de téléphone'**
  String get phoneRequired;

  /// No description provided for @orderNotesOptional.
  ///
  /// In fr, this message translates to:
  /// **'Notes de commande (facultatif)'**
  String get orderNotesOptional;

  /// No description provided for @orderNotesHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez des notes pour votre commande...'**
  String get orderNotesHint;

  /// No description provided for @onlinePayment.
  ///
  /// In fr, this message translates to:
  /// **'Paiement en ligne'**
  String get onlinePayment;

  /// No description provided for @onlinePaymentSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Paiement sécurisé via Konnect'**
  String get onlinePaymentSubtitle;

  /// No description provided for @cashOnDelivery.
  ///
  /// In fr, this message translates to:
  /// **'Paiement à la livraison'**
  String get cashOnDelivery;

  /// No description provided for @cashOnDeliverySubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Payer à la réception de votre commande'**
  String get cashOnDeliverySubtitle;

  /// No description provided for @totalToPay.
  ///
  /// In fr, this message translates to:
  /// **'Total à payer:'**
  String get totalToPay;

  /// No description provided for @currency.
  ///
  /// In fr, this message translates to:
  /// **'DT'**
  String get currency;

  /// No description provided for @processing.
  ///
  /// In fr, this message translates to:
  /// **'Traitement...'**
  String get processing;

  /// No description provided for @pay.
  ///
  /// In fr, this message translates to:
  /// **'Payer'**
  String get pay;

  /// No description provided for @confirmOrder.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer la commande'**
  String get confirmOrder;

  /// No description provided for @pleaseLoginForOnlinePayment.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez vous connecter pour payer en ligne.'**
  String get pleaseLoginForOnlinePayment;

  /// No description provided for @paymentPendingMessage.
  ///
  /// In fr, this message translates to:
  /// **'Commande en attente. Le paiement n\'est pas encore confirmé.'**
  String get paymentPendingMessage;

  /// No description provided for @verifyPayment.
  ///
  /// In fr, this message translates to:
  /// **'Vérification du paiement'**
  String get verifyPayment;

  /// No description provided for @paymentVerificationMessage.
  ///
  /// In fr, this message translates to:
  /// **'Après le paiement Konnect, revenez ici et vérifiez le statut.'**
  String get paymentVerificationMessage;

  /// No description provided for @paymentNotConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Paiement pas encore confirmé.'**
  String get paymentNotConfirmed;

  /// No description provided for @later.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get later;

  /// No description provided for @verify.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier'**
  String get verify;

  /// No description provided for @orderCancelled.
  ///
  /// In fr, this message translates to:
  /// **'La commande temporaire a été annulée.'**
  String get orderCancelled;

  /// No description provided for @orderNotCancelled.
  ///
  /// In fr, this message translates to:
  /// **'La commande temporaire n\'a pas pu être annulée automatiquement.'**
  String get orderNotCancelled;

  /// No description provided for @paymentFailedDetails.
  ///
  /// In fr, this message translates to:
  /// **'La commande temporaire a été annulée.'**
  String get paymentFailedDetails;

  /// No description provided for @paymentMethodTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mode de paiement'**
  String get paymentMethodTitle;

  /// No description provided for @privacyDataCollection.
  ///
  /// In fr, this message translates to:
  /// **'Collecte des informations'**
  String get privacyDataCollection;

  /// No description provided for @privacyDataCollectionContent.
  ///
  /// In fr, this message translates to:
  /// **'Nous collectons les informations que vous nous fournissez directement lors de votre utilisation de la plateforme ECOPLAT, telles que votre nom, adresse e-mail, numéro de téléphone et informations de paiement.'**
  String get privacyDataCollectionContent;

  /// No description provided for @privacyDataUsage.
  ///
  /// In fr, this message translates to:
  /// **'Utilisation des informations'**
  String get privacyDataUsage;

  /// No description provided for @privacyDataUsageContent.
  ///
  /// In fr, this message translates to:
  /// **'Les informations collectées sont utilisées pour :\n- Gérer vos réservations et commandes.\n- Communiquer avec vous concernant votre compte ou vos réservations.\n- Améliorer nos services et personnaliser votre expérience.\n- Respecter nos obligations légales et réglementaires.'**
  String get privacyDataUsageContent;

  /// No description provided for @privacyDataSecurity.
  ///
  /// In fr, this message translates to:
  /// **'Sécurité des données'**
  String get privacyDataSecurity;

  /// No description provided for @privacyDataSecurityContent.
  ///
  /// In fr, this message translates to:
  /// **'Nous mettons en place des mesures techniques et organisationnelles pour protéger vos données personnelles contre tout accès non autorisé, altération, divulgation ou destruction.'**
  String get privacyDataSecurityContent;

  /// No description provided for @privacyYourRights.
  ///
  /// In fr, this message translates to:
  /// **'Vos droits'**
  String get privacyYourRights;

  /// No description provided for @privacyYourRightsContent.
  ///
  /// In fr, this message translates to:
  /// **'- Droit d\'accès à vos données personnelles.\n- Droit de rectification des informations inexactes.'**
  String get privacyYourRightsContent;

  /// No description provided for @privacyDataSharing.
  ///
  /// In fr, this message translates to:
  /// **'Partage des informations'**
  String get privacyDataSharing;

  /// No description provided for @privacyDataSharingContent.
  ///
  /// In fr, this message translates to:
  /// **'ECOPLAT ne vend pas vos données personnelles. Elles peuvent être partagées uniquement avec :\n- Les commerciales pour exécuter la réservation.\n- Nos prestataires de services techniques (paiement, hébergement, Analytics).\n- Les autorités légales si la loi l\'exige.'**
  String get privacyDataSharingContent;

  /// No description provided for @privacyCookies.
  ///
  /// In fr, this message translates to:
  /// **'Cookies'**
  String get privacyCookies;

  /// No description provided for @privacyCookiesContent.
  ///
  /// In fr, this message translates to:
  /// **'La plateforme utilise des cookies pour améliorer votre expérience utilisateur, analyser le trafic et vous proposer des contenus adaptés.'**
  String get privacyCookiesContent;

  /// No description provided for @privacyPolicyChanges.
  ///
  /// In fr, this message translates to:
  /// **'Modifications de la politique'**
  String get privacyPolicyChanges;

  /// No description provided for @privacyPolicyChangesContent.
  ///
  /// In fr, this message translates to:
  /// **'ECOPLAT se réserve le droit de modifier cette Politique de Confidentialité à tout moment. Les changements seront publiés sur cette page avec la date de mise à jour.'**
  String get privacyPolicyChangesContent;

  /// No description provided for @privacyUserResponsibility.
  ///
  /// In fr, this message translates to:
  /// **'Responsabilité des utilisateurs et vendeurs'**
  String get privacyUserResponsibility;

  /// No description provided for @privacyUserResponsibilityContent.
  ///
  /// In fr, this message translates to:
  /// **'Les utilisateurs et commerciales sont seuls responsables des contenus qu\'ils publient sur la plateforme ECOPLAT, notamment les photos, vidéos, descriptions, avis ou messages.\n\nEn publiant du contenu sur ECOPLAT, vous déclarez :\n- Être l\'auteur ou détenir les droits nécessaires sur ce contenu.\n- Ne pas violer les droits d\'autrui (droit à l\'image, propriété intellectuelle, vie privée).\n- Ne pas diffuser de contenu offensant, discriminatoire, diffamatoire ou contraire à la loi tunisienne.\n\nECOPLAT ne saurait être tenue responsable du contenu diffusé par ses utilisateurs ou commerciales, ni des conséquences liées à leur publication, partage ou republication sur la plateforme.'**
  String get privacyUserResponsibilityContent;

  /// No description provided for @privacyContentLicense.
  ///
  /// In fr, this message translates to:
  /// **'Autorisation d\'utilisation du contenu'**
  String get privacyContentLicense;

  /// No description provided for @privacyContentLicenseContent.
  ///
  /// In fr, this message translates to:
  /// **'En publiant un contenu sur ECOPLAT (photo, vidéo, description, etc.), vous accordez à ECOPLAT une licence non exclusive, mondiale, gratuite et transférable pour :\n- Héberger, afficher, reproduire et diffuser ce contenu sur la plateforme et ses canaux officiels (site, application, réseaux sociaux).\n- L\'utiliser à des fins de promotion, communication ou valorisation de la plateforme, uniquement dans le respect de votre droit à l\'image et de votre vie privée.'**
  String get privacyContentLicenseContent;

  /// No description provided for @privacyContentRemoval.
  ///
  /// In fr, this message translates to:
  /// **'Suppression ou signalement'**
  String get privacyContentRemoval;

  /// No description provided for @privacyContentRemovalContent.
  ///
  /// In fr, this message translates to:
  /// **'ECOPLAT se réserve le droit de supprimer, masquer ou suspendre tout contenu jugé contraire à ses conditions d\'utilisation ou à la loi tunisienne, sans préavis ni indemnité.'**
  String get privacyContentRemovalContent;

  /// No description provided for @privacyContact.
  ///
  /// In fr, this message translates to:
  /// **'Contact'**
  String get privacyContact;

  /// No description provided for @privacyContactContent.
  ///
  /// In fr, this message translates to:
  /// **'Pour toute question relative à la protection de vos données personnelles, contactez-nous à : contact@ecoplat.tn'**
  String get privacyContactContent;

  /// No description provided for @orderCustomer.
  ///
  /// In fr, this message translates to:
  /// **'/wc/v3/orders?customer='**
  String get orderCustomer;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
