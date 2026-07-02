// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Ecoplat';

  @override
  String get welcomeBack => 'Bienvenue sur Ecoplat';

  @override
  String get signIn => 'Se connecter';

  @override
  String get signUp => 'S\'inscrire';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get email => 'Email';

  @override
  String get password => 'Mot de passe';

  @override
  String get confirmPassword => 'Confirmer le mot de passe';

  @override
  String get forgotPassword => 'Mot de passe oublié?';

  @override
  String get enterEmailAndPassword => 'Entrer votre email et mot de passe';

  @override
  String get enterEmail => 'Entrer votre email';

  @override
  String get createAccount => 'Créer un compte';

  @override
  String get alreadyHaveAccount => 'Déjà inscrit?';

  @override
  String get dontHaveAccount => 'Pas de compte?';

  @override
  String get signInWithGoogle => 'Se connecter avec Google';

  @override
  String get signUpWithGoogle => 'S\'inscrire avec Google';

  @override
  String get signInWithApple => 'Se connecter avec Apple';

  @override
  String get signUpWithApple => 'S\'inscrire avec Apple';

  @override
  String get signInWithFacebook => 'Se connecter avec Facebook';

  @override
  String get authRequired => 'Authentification requise';

  @override
  String get pleaseLogin => 'Veuillez vous connecter pour voir vos commandes.';

  @override
  String get signInFailed => 'Échec de la connexion. Veuillez réessayer.';

  @override
  String get signInCanceled => 'Connexion annulée.';

  @override
  String get signUpFailed => 'Échec de l\'inscription. Veuillez réessayer.';

  @override
  String get invalidCredentials => 'Email ou mot de passe incorrect.';

  @override
  String get accountLocked =>
      'Compte verrouillé. Veuillez contacter le support.';

  @override
  String get tooManyAttempts =>
      'Trop de tentatives. Veuillez réessayer plus tard.';

  @override
  String get errorSignInFailed => 'Échec de la connexion. Veuillez réessayer.';

  @override
  String get errorSignUpFailed =>
      'Échec de l\'inscription. Veuillez réessayer.';

  @override
  String get errorStoreProfileLoad =>
      'Impossible de charger le profil du magasin.';

  @override
  String get connectionLost =>
      'Connexion internet perdue. Veuillez vérifier votre réseau.';

  @override
  String get requestTimeout => 'La requête a expiré. Veuillez réessayer.';

  @override
  String get serverUnavailable =>
      'Service indisponible. Veuillez réessayer plus tard.';

  @override
  String get requestFailed => 'La requête a échoué. Veuillez réessayer.';

  @override
  String get storeNotFound => 'Magasin non trouvé.';

  @override
  String get storeLoadFailed =>
      'Impossible de charger les informations du magasin.';

  @override
  String get errorLoadingStores => 'Erreur lors du chargement des magasins';

  @override
  String get errorLoadingStore => 'Erreur lors du chargement du magasin';

  @override
  String get errorUpdatingStore => 'Erreur lors de la mise à jour du magasin';

  @override
  String get errorLoadingStoresByCategory =>
      'Erreur lors du chargement des magasins par catégorie';

  @override
  String get userNotFound => 'Utilisateur non trouvé.';

  @override
  String get userLoadFailed =>
      'Impossible de charger les informations de l\'utilisateur.';

  @override
  String get profileUpdateFailed => 'Impossible de mettre à jour le profil.';

  @override
  String get errorLoadingUser => 'Erreur lors du chargement de l\'utilisateur';

  @override
  String get errorUpdatingUser =>
      'Erreur lors de la mise à jour de l\'utilisateur';

  @override
  String get errorDeletingAccount => 'Erreur lors de la suppression du compte';

  @override
  String get store => 'Magasin';

  @override
  String get createStoreAccount => 'Créer un compte magasin';

  @override
  String get storeInfo => 'Informations du magasin';

  @override
  String get storeName => 'Nom du magasin';

  @override
  String get storeDescription => 'Description du magasin';

  @override
  String get storeAddress => 'Adresse du magasin';

  @override
  String get storePhone => 'Téléphone du magasin';

  @override
  String get storeEmail => 'Email du magasin';

  @override
  String get storeLogo => 'Logo du magasin';

  @override
  String get storeImage => 'Image du magasin';

  @override
  String get completeProfile => 'Compléter le profil';

  @override
  String get generalInfo => 'Générales';

  @override
  String get address => 'Adresse';

  @override
  String get orders => 'Commandes';

  @override
  String get order => 'Commande';

  @override
  String get orderNumber => 'Commande N°';

  @override
  String get date => 'Date';

  @override
  String get total => 'Total';

  @override
  String get noOrders => 'Aucune commande';

  @override
  String get noOrdersMessage => 'Vous n\'avez pas encore passé de commande';

  @override
  String get browseProducts => 'Parcourir les produits';

  @override
  String get orderDetails => 'Détails de la commande';

  @override
  String get orderStatus => 'Statut';

  @override
  String get orderItems => 'Articles';

  @override
  String get orderTotal => 'Total de la commande';

  @override
  String get orderPlacedOn => 'Commandé le';

  @override
  String get quantity => 'Quantité';

  @override
  String get errorLoadingOrders => 'Erreur lors du chargement des commandes';

  @override
  String get errorCreatingOrder => 'Erreur lors de la création de la commande';

  @override
  String get errorLoadingOrder => 'Erreur lors du chargement de la commande';

  @override
  String get errorCancellingOrder =>
      'Erreur lors de l\'annulation de la commande.';

  @override
  String get status => 'Statut';

  @override
  String get statusPending => 'En attente';

  @override
  String get statusProcessing => 'En cours';

  @override
  String get statusOnHold => 'En pause';

  @override
  String get statusCompleted => 'Terminé';

  @override
  String get statusCancelled => 'Annulé';

  @override
  String get statusRefunded => 'Remboursé';

  @override
  String get statusFailed => 'Échoué';

  @override
  String get statusTrash => 'Corbeille';

  @override
  String get statusConfirmed => 'Confirmé';

  @override
  String get firstName => 'Prénom';

  @override
  String get lastName => 'Nom';

  @override
  String get phoneNumber => 'Numéro de téléphone';

  @override
  String get city => 'Ville';

  @override
  String get country => 'Pays';

  @override
  String get postalCode => 'Code postal';

  @override
  String get street => 'Rue';

  @override
  String get search => 'Rechercher...';

  @override
  String get state => 'État / Région';

  @override
  String get username => 'Nom d\'utilisateur';

  @override
  String get submit => 'Soumettre';

  @override
  String get cancel => 'Annuler';

  @override
  String get continue_ => 'Continuer';

  @override
  String get save => 'Enregistrer';

  @override
  String get edit => 'Modifier';

  @override
  String get delete => 'Supprimer';

  @override
  String get update => 'Mettre à jour';

  @override
  String get back => 'Retour';

  @override
  String get next => 'Suivant';

  @override
  String get previous => 'Précédent';

  @override
  String get confirm => 'Confirmer';

  @override
  String get viewAll => 'Voir tout';

  @override
  String get viewMore => 'Voir plus';

  @override
  String get clearAll => 'Tout effacer';

  @override
  String get retry => 'Réessayer';

  @override
  String get refresh => 'Rafraîchir';

  @override
  String get close => 'Fermer';

  @override
  String get loading => 'Chargement...';

  @override
  String get success => 'Succès!';

  @override
  String get error => 'Erreur!';

  @override
  String get warning => 'Attention!';

  @override
  String get info => 'Information';

  @override
  String get somethingWentWrong => 'Une erreur est survenue';

  @override
  String get pleaseTryAgain => 'Veuillez réessayer';

  @override
  String get fieldRequired => 'Ce champ est requis';

  @override
  String get invalidEmail => 'Email invalide';

  @override
  String get invalidPhone => 'Numéro de téléphone invalide';

  @override
  String get passwordTooShort =>
      'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get passwordsDoNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get invalidPostalCode => 'Code postal invalide';

  @override
  String get networkError => 'Erreur de connexion';

  @override
  String get serverError => 'Erreur serveur';

  @override
  String get unknownError => 'Une erreur inattendue est survenue';

  @override
  String get sessionExpired => 'Session expirée. Veuillez vous reconnecter';

  @override
  String get unauthorized => 'Non autorisé';

  @override
  String get forbidden => 'Accès interdit';

  @override
  String get notFound => 'Ressource non trouvée';

  @override
  String get noInternet => 'Pas de connexion internet';

  @override
  String get profileCompleted => 'Profil complété avec succès!';

  @override
  String get storeCreated => 'Magasin créé avec succès!';

  @override
  String get storeUpdated => 'Magasin mis à jour avec succès!';

  @override
  String get imageUploaded => 'Image téléchargée avec succès!';

  @override
  String get orderPlaced => 'Commande passée avec succès!';

  @override
  String get changesSaved => 'Modifications enregistrées!';

  @override
  String get home => 'Accueil';

  @override
  String get profile => 'Profil';

  @override
  String get settings => 'Paramètres';

  @override
  String get ordersTab => 'Commandes';

  @override
  String get products => 'Produits';

  @override
  String get categories => 'Catégories';

  @override
  String get favorites => 'Favoris';

  @override
  String get cart => 'Panier';

  @override
  String get notifications => 'Notifications';

  @override
  String get productName => 'Nom du produit';

  @override
  String get productPrice => 'Prix';

  @override
  String get productDescription => 'Description';

  @override
  String get productCategory => 'Catégorie';

  @override
  String get addToCart => 'Ajouter au panier';

  @override
  String get addToFavorites => 'Ajouter aux favoris';

  @override
  String get inStock => 'En stock';

  @override
  String get outOfStock => 'Rupture de stock';

  @override
  String get regularPrice => 'Prix régulier';

  @override
  String get salePrice => 'Prix de vente';

  @override
  String get productStatus => 'Statut du produit';

  @override
  String get published => 'Publié';

  @override
  String get pending => 'En attente';

  @override
  String get draft => 'Brouillon';

  @override
  String get all => 'Tous';

  @override
  String get noProductsFound => 'Aucun produit trouvé';

  @override
  String get noProductsMessage => 'Aucun produit trouvé pour ce statut.';

  @override
  String get productUpdatedSuccess => 'Produit mis à jour avec succès';

  @override
  String get saveChanges => 'Enregistrer les modifications';

  @override
  String get saving => 'Enregistrement...';

  @override
  String get editProduct => 'Modifier le produit';

  @override
  String get productImages => 'Images du produit';

  @override
  String get productInfo => 'Informations';

  @override
  String get stock => 'Stock';

  @override
  String get sale => 'Vente';

  @override
  String get purchasable => 'Achetable';

  @override
  String get notPurchasable => 'Non achetable';

  @override
  String get fullDescription => 'Description complète';

  @override
  String get editProductButton => 'Modifier le produit';

  @override
  String get errorLoadingProducts => 'Erreur lors du chargement des produits';

  @override
  String get errorLoadingProduct => 'Erreur lors du chargement du produit';

  @override
  String get errorLoadingMyProducts =>
      'Erreur lors du chargement de vos produits';

  @override
  String get errorLoadingVendorProducts =>
      'Erreur lors du chargement des produits du vendeur';

  @override
  String get errorLoadingCategoryProducts =>
      'Erreur lors du chargement des produits par catégorie';

  @override
  String get errorLoadingTagProducts =>
      'Erreur lors du chargement des produits par tag';

  @override
  String get errorCreatingProduct => 'Erreur lors de la création du produit';

  @override
  String get errorUpdatingProduct => 'Erreur lors de la mise à jour du produit';

  @override
  String get errorSearchingProducts =>
      'Erreur lors de la recherche de produits';

  @override
  String get errorLoadingFeaturedProducts =>
      'Erreur lors du chargement des produits vedettes';

  @override
  String get errorDeletingProduct =>
      'Erreur lors de la suppression du produit.';

  @override
  String get cartEmpty => 'Panier vide';

  @override
  String get cartEmptyMessage =>
      'Votre panier est vide. Commencez à ajouter des produits!';

  @override
  String get checkout => 'Passer à la caisse';

  @override
  String get subtotal => 'Sous-total';

  @override
  String get shipping => 'Livraison';

  @override
  String get tax => 'Taxes';

  @override
  String get totalPrice => 'Total';

  @override
  String get remove => 'Retirer';

  @override
  String get updateCart => 'Mettre à jour le panier';

  @override
  String get yourCart => 'Votre panier';

  @override
  String get bookNow => 'Réserver';

  @override
  String get continueShopping => 'Continuer vos achats';

  @override
  String get selectImage => 'Sélectionner une image';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get chooseFromGallery => 'Choisir de la galerie';

  @override
  String get imageError => 'Erreur lors de la sélection de l\'image';

  @override
  String get imageTooLarge => 'L\'image ne doit pas dépasser 5MB';

  @override
  String get imageUploadError => 'Erreur lors du téléchargement de l\'image';

  @override
  String get myProfile => 'Mon profil';

  @override
  String get editProfile => 'Modifier le profil';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get currentPassword => 'Mot de passe actuel';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get personalInfo => 'Informations personnelles';

  @override
  String get enterFirstName => 'Entrez votre prénom';

  @override
  String get enterLastName => 'Entrez votre nom';

  @override
  String get firstNameRequired => 'Prénom requis';

  @override
  String get lastNameRequired => 'Nom requis';

  @override
  String get profileUpdated => 'Profil mis à jour avec succès!';

  @override
  String get guest => 'Invité';

  @override
  String get noEmail => 'Pas d\'email';

  @override
  String get myOrders => 'Mes commandes';

  @override
  String get myCart => 'Mon panier';

  @override
  String get myProducts => 'Mes produits';

  @override
  String get editStoreInfo => 'Modifier informations magasin';

  @override
  String get contactUs => 'Nous contacter';

  @override
  String get contactUsMessage =>
      'Merci de nous contacter sur cet email : contact@ecoplat.tn';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get deleteAccount => 'Supprimer mon compte';

  @override
  String get confirmDeleteAccount => 'Confirmation de suppression';

  @override
  String get confirmDeleteAccountMessage =>
      'Cette action est définitive.\nToutes vos données seront supprimées.\n\nVoulez-vous continuer ?';

  @override
  String get deletingAccount => 'Suppression du compte...';

  @override
  String get logout => 'Déconnexion';

  @override
  String get myActivity => 'MON ACTIVITÉ';

  @override
  String get ecoMember => 'Eco member';

  @override
  String get account => 'Compte';

  @override
  String get accountSettings => 'Paramètres du compte';

  @override
  String get editProfileSubtitle => 'Modifier vos informations personnelles';

  @override
  String get changePasswordSubtitle => 'Modifier votre mot de passe';

  @override
  String get changePhoneNumber => 'Changer le numéro de téléphone';

  @override
  String get changePhoneNumberSubtitle => 'Modifier votre numéro de téléphone';

  @override
  String get enterCurrentPassword => 'Entrez votre mot de passe actuel';

  @override
  String get enterNewPassword => 'Entrez votre nouveau mot de passe';

  @override
  String get confirmNewPassword => 'Confirmez votre nouveau mot de passe';

  @override
  String get passwordChanged => 'Mot de passe changé avec succès!';

  @override
  String get errorChangingPassword =>
      'Erreur lors du changement de mot de passe';

  @override
  String get phoneUpdated => 'Numéro de téléphone mis à jour avec succès!';

  @override
  String get errorUpdatingPhone => 'Erreur lors de la mise à jour du téléphone';

  @override
  String get enterPhoneNumber => 'Entrez votre numéro de téléphone';

  @override
  String get theme => 'Thème';

  @override
  String get lightTheme => 'Clair';

  @override
  String get darkTheme => 'Sombre';

  @override
  String get systemTheme => 'Système';

  @override
  String get language => 'Langue';

  @override
  String get notificationsSettings => 'Notifications';

  @override
  String get locationSettings => 'Localisation';

  @override
  String get privacy => 'Confidentialité';

  @override
  String get terms => 'Conditions d\'utilisation';

  @override
  String get about => 'À propos';

  @override
  String get version => 'Version';

  @override
  String get changeSpace => 'Changer l\'espace profil?';

  @override
  String get or => 'OU';

  @override
  String get noInternetConnection => 'Pas de connexion internet';

  @override
  String get connectionRestored => 'Connexion rétablie';

  @override
  String get loadingFailed => 'Échec du chargement';

  @override
  String get dataNotFound => 'Données non trouvées';

  @override
  String get emptyStateTitle => 'Rien à afficher';

  @override
  String get emptyStateMessage => 'Il n\'y a rien ici pour le moment';

  @override
  String get storeAddressHint => 'Entrez l\'adresse de votre magasin';

  @override
  String get pleaseFillAddress => 'Veuillez remplir les détails de l\'adresse';

  @override
  String get pleaseSelectImage => 'Veuillez sélectionner une image';

  @override
  String get profileCompleteSuccess => 'Profil complété avec succès!';

  @override
  String get storeProfileError => 'Impossible de charger le profil du store';

  @override
  String get selectStoreLogo => 'Sélectionner le logo du magasin';

  @override
  String get uploadStoreImage => 'Télécharger l\'image du magasin';

  @override
  String get continueText => 'Continuer';

  @override
  String get finish => 'Terminer';

  @override
  String get previousStep => 'Précédent';

  @override
  String get logoSelected => 'Logo sélectionné ✓';

  @override
  String get pleaseSelectLogo => 'Veuillez sélectionner une image pour le logo';

  @override
  String get welcomeToEcoplat => 'Bienvenue sur Ecoplat';

  @override
  String get enterEmailPassword => 'Entrer votre email et mot de passe';

  @override
  String get noAccount => 'Pas de compte?';

  @override
  String get createOne => 'Créer un';

  @override
  String get changeProfileSpace => 'Changer l\'espace profil?';

  @override
  String get loadingStoreProfile => 'Chargement du profil...';

  @override
  String get createAccountTitle => 'Créer un compte';

  @override
  String get signUpDescription =>
      'Entrez votre nom, email et mot de passe pour vous inscrire.';

  @override
  String get storeSignUpDescription =>
      'Entrez vos informations générales pour vous inscrire en tant que magasin.';

  @override
  String get storeInfoLabel => 'Informations du magasin';

  @override
  String get storeNameLabel => 'Nom du magasin';

  @override
  String get storeDescriptionLabel => 'Description du magasin';

  @override
  String get storePhoneLabel => 'Téléphone du magasin';

  @override
  String get storeEmailLabel => 'Email du magasin';

  @override
  String get newProduct => 'Nouveau produit';

  @override
  String get addProduct => 'Ajouter le produit';

  @override
  String get addingProduct => 'Ajout du produit...';

  @override
  String get productAddedSuccess => 'Produit ajouté avec succès!';

  @override
  String get errorAddingProduct => 'Erreur lors de l\'ajout du produit';

  @override
  String get errorLoadingCategories =>
      'Erreur lors du chargement des catégories';

  @override
  String get userNotLoggedIn => 'Utilisateur non connecté';

  @override
  String get pleaseSelectCategory => 'Veuillez sélectionner une catégorie';

  @override
  String get tapToAddImage => 'Appuyez pour ajouter une image';

  @override
  String get productNameHint => 'Nom du produit';

  @override
  String get price => 'Prix';

  @override
  String get priceHint => 'Prix';

  @override
  String get optional => 'Optionnel';

  @override
  String get category => 'Catégorie';

  @override
  String get selectCategory => 'Sélectionner une catégorie';

  @override
  String get loadingCategories => 'Chargement des catégories...';

  @override
  String get shortDescription => 'Description courte';

  @override
  String get shortDescriptionHint => 'Description courte du produit';

  @override
  String get descriptionHint => 'Description complète du produit';

  @override
  String get stockManagement => 'Gestion du stock';

  @override
  String get manageStock => 'Gérer le stock';

  @override
  String get manageStockSubtitle =>
      'Activer le suivi de l\'inventaire pour ce produit';

  @override
  String get stockQuantity => 'Quantité en stock';

  @override
  String get stockQuantityHint => 'Ex: 100';

  @override
  String get pleaseEnterStockQuantity => 'Veuillez entrer la quantité en stock';

  @override
  String get lowStockThreshold => 'Seuil de stock faible';

  @override
  String get lowStockThresholdHint => 'Ex: 10 (Optionnel)';

  @override
  String get stockStatus => 'Statut du stock';

  @override
  String get onBackorder => 'En commande';

  @override
  String get backorders => 'Commandes en attente';

  @override
  String get backordersNo => 'Ne pas autoriser';

  @override
  String get backordersNotify => 'Autoriser avec notification';

  @override
  String get backordersYes => 'Autoriser';

  @override
  String get soldIndividually => 'Vendu individuellement';

  @override
  String get soldIndividuallySubtitle => 'Limiter à un article par commande';

  @override
  String get apiConfigMissing => 'Configuration API manquante';

  @override
  String get dashboard => 'Tableau de bord';

  @override
  String get loadingDashboard => 'Chargement du tableau de bord...';

  @override
  String get totalOrders => 'Total Commandes';

  @override
  String get publishedProducts => 'Produits Publiés';

  @override
  String get draftProducts => 'Produits Brouillon';

  @override
  String get weeklySales => 'Ventes Hebdomadaires';

  @override
  String get orderStatusDistribution => 'Statut des Commandes';

  @override
  String get mon => 'Lun';

  @override
  String get tue => 'Mar';

  @override
  String get wed => 'Mer';

  @override
  String get thu => 'Jeu';

  @override
  String get fri => 'Ven';

  @override
  String get sat => 'Sam';

  @override
  String get sun => 'Dim';

  @override
  String get noStoreOrdersMessage => 'Aucune commande trouvée.';

  @override
  String get loadingOrders => 'Chargement des commandes...';

  @override
  String get editStoreProfile => 'Modifier le profil magasin';

  @override
  String get storeProfileUpdated => 'Profil magasin mis à jour avec succès!';

  @override
  String get storeNameHint => 'Entrez le nom de votre boutique';

  @override
  String get storePhoneHint => 'Entrez le numéro de téléphone';

  @override
  String get addressLine1 => 'Adresse ligne 1';

  @override
  String get addressLine1Hint => 'Entrez l\'adresse ligne 1';

  @override
  String get addressLine2 => 'Adresse ligne 2';

  @override
  String get addressLine2Hint => 'Entrez l\'adresse ligne 2 (optionnel)';

  @override
  String get cityHint => 'Entrez la ville';

  @override
  String get postalCodeHint => 'Entrez le code postal';

  @override
  String get stateRegion => 'État / Région';

  @override
  String get stateRegionHint => 'Entrez l\'état ou la région';

  @override
  String get countryHint => 'Pays';

  @override
  String get add => 'Ajouter';

  @override
  String get locationPermission => 'Permission de localisation';

  @override
  String get locationPermissionRequired =>
      'Autorisation de localisation requise';

  @override
  String get locationPermissionDescription =>
      'Pour vous offrir la meilleure expérience, nous avons besoin de votre position pour trouver les commerces près de chez vous.';

  @override
  String get allowLocation => 'Autoriser la localisation';

  @override
  String get skipForNow => 'Passer pour l\'instant';

  @override
  String get locationPermissionDenied => 'Permission de localisation refusée';

  @override
  String get errorGettingLocation =>
      'Erreur lors de la récupération de votre position';

  @override
  String get loadingLocation => 'Chargement de votre position...';

  @override
  String get errorLoadingLocation =>
      'Erreur lors du chargement de votre position';

  @override
  String get locationSkipped =>
      'Vous allez voir tous les restaurants disponibles';

  @override
  String get locationServiceDisabled =>
      'Service de localisation désactivé. Veuillez l\'activer dans les paramètres.';

  @override
  String get locationPermissionDeniedMessage =>
      'Permission refusée, vous allez voir tous les restaurants';

  @override
  String get locationSettingsTitle => 'Autorisation de localisation';

  @override
  String get locationSettingsMessage =>
      'La permission de localisation est nécessaire pour trouver les restaurants près de chez vous. Veuillez l\'autoriser dans les paramètres.';

  @override
  String get openSettings => 'Ouvrir les paramètres';

  @override
  String get gettingLocation => 'Récupération de votre position...';

  @override
  String get locationSaved => 'Position enregistrée avec succès!';

  @override
  String get tapToAdjustPosition => 'Appuyez pour ajuster votre position';

  @override
  String get confirmMyPosition => 'Confirmer ma position';

  @override
  String get gettingAddress => 'Récupération de l\'adresse...';

  @override
  String get tapMapToAdjust =>
      'Vous pouvez appuyer sur la carte pour ajuster votre position.';

  @override
  String get welcomeMessage =>
      'Bienvenue sur notre app EcoPlat ! Profitez de repas à moitié prix tout en protégeant l\'environnement';

  @override
  String get clientSpace => 'Espace Client';

  @override
  String get storeSpace => 'Espace Commercial';

  @override
  String get contactUsQuestion => 'Contactez nous?';

  @override
  String get errorLoadingSpace => 'Erreur lors du chargement de l\'espace';

  @override
  String get getStarted => 'Commencer';

  @override
  String get onboardingTitle1 => 'Tous vos favoris';

  @override
  String get onboardingText1 =>
      'Commandez depuis les meilleurs restaurants locaux\navec une livraison facile et à la demande.';

  @override
  String get onboardingTitle2 => 'Livraison gratuite';

  @override
  String get onboardingText2 =>
      'Livraison gratuite pour les nouveaux clients via Apple Pay\net autres méthodes de paiement.';

  @override
  String get onboardingTitle3 => 'Choisissez votre nourriture';

  @override
  String get onboardingText3 =>
      'Trouvez facilement votre type de nourriture préférée\net vous serez livré dans un large éventail.';

  @override
  String get restaurants => 'Restaurants';

  @override
  String get searchRestaurantHint => 'Rechercher un restaurant...';

  @override
  String get loadingRestaurants => 'Chargement des restaurants...';

  @override
  String get noRestaurants => 'Aucun restaurant disponible';

  @override
  String get noRestaurantsMessage => 'Aucun restaurant trouvé pour le moment.';

  @override
  String get unknownStore => 'Magasin inconnu';

  @override
  String get various => 'Various';

  @override
  String get uncategorized => 'Non catégorisé';

  @override
  String get noSearchResults => 'Aucun résultat';

  @override
  String get noSearchResultsMessage =>
      'Aucun restaurant ne correspond à votre recherche.';

  @override
  String get clearSearch => 'Effacer la recherche';

  @override
  String get results => 'résultats';

  @override
  String get reset => 'Réinitialiser';

  @override
  String get searchProductHint => 'Rechercher un produit...';

  @override
  String get searchForProducts => 'Recherchez un produit pour commencer';

  @override
  String get loadingProducts => 'Chargement des produits...';

  @override
  String get noProductsAvailable => 'Aucun produit disponible';

  @override
  String get noProductsHomeMessage =>
      'Aucun produit trouvé. Essayez de réinitialiser les filtres.';

  @override
  String get noDescription => 'Aucune description disponible';

  @override
  String get open => 'Ouvert';

  @override
  String get priceRange => 'Price Range';

  @override
  String get cookieSandwich => 'Cookie Sandwich';

  @override
  String get cookieSandwichDescription =>
      'Shortbread, chocolate turtle cookies, and red velvet. 8 ounces cream cheese, softened.';

  @override
  String get required => 'Required';

  @override
  String get paymentMethods => 'Méthodes de paiement';

  @override
  String get noPaymentMethods => 'Aucune méthode de paiement';

  @override
  String get addPaymentMethod => 'Ajouter une méthode de paiement';

  @override
  String get defaultPayment => 'Par défaut';

  @override
  String get cardHolder => 'Titulaire';

  @override
  String get expiryDate => 'Date d\'expiration';

  @override
  String get setDefault => 'Définir comme défaut';

  @override
  String get loadingPaymentMethods => 'Chargement des méthodes de paiement...';

  @override
  String get confirmDeletePaymentMessage =>
      'Êtes-vous sûr de vouloir supprimer cette carte';

  @override
  String get paymentMethodDeleted =>
      'Méthode de paiement supprimée avec succès!';

  @override
  String get editPaymentMethod => 'Modifier la carte';

  @override
  String get noPaymentMethodsMessage =>
      'Ajoutez votre première carte de paiement';

  @override
  String get cardType => 'Type de carte';

  @override
  String get cardNumber => 'Numéro de carte';

  @override
  String get paymentMethodAdded => 'Carte ajoutée avec succès';

  @override
  String get paymentMethodUpdated => 'Carte mise à jour avec succès';

  @override
  String get invalidCardNumber => 'Numéro de carte invalide';

  @override
  String get invalidExpiryDate => 'Date d\'expiration invalide';

  @override
  String get cardExpired => 'Cette carte a expiré';

  @override
  String get cashOnDeliveryDescription =>
      'Le client paie à la réception de la commande.';

  @override
  String get onlinePaymentKonnect => 'Paiement en ligne Konnect';

  @override
  String get onlinePaymentDescription =>
      'Le paiement par carte est effectué sur la page sécurisée Konnect pendant la commande.';

  @override
  String get dangerZone => 'Zone dangereuse';

  @override
  String get deleteAccountSubtitle =>
      'Supprimer définitivement votre compte et toutes vos données';

  @override
  String get accountDeleted => 'Compte supprimé avec succès!';

  @override
  String get confirmDelete => 'Confirmer la suppression';

  @override
  String get errorUpdatingProfile => 'Erreur lors de la mise à jour du profil';

  @override
  String get selectPositionOnMap =>
      'Choisissez votre position sur la carte ou saisissez une adresse.';

  @override
  String get searchAddress => 'Rechercher une adresse';

  @override
  String get selectAddress => 'Sélectionner une adresse';

  @override
  String get unknownAddress => 'Adresse inconnue';

  @override
  String get tapOnMap => 'Appuyez sur la carte pour sélectionner votre adresse';

  @override
  String get confirmAddress => 'Confirmer l\'adresse';

  @override
  String get selectValidAddress => 'Veuillez sélectionner une adresse valide.';

  @override
  String get addressNotFound => 'Adresse non trouvée. Veuillez réessayer.';

  @override
  String get couldNotGetAddress =>
      'Impossible d\'obtenir l\'adresse pour cette position.';

  @override
  String get nearby => 'Nearby';

  @override
  String get nearbyStores => 'Nearby Stores';

  @override
  String get noNearbyStores => 'No nearby stores found';

  @override
  String get noNearbyStoresMessage =>
      'There are no stores within your area. Try adjusting your location or search radius.';

  @override
  String get loadingNearbyStores => 'Loading nearby stores...';

  @override
  String get errorLoadingNearbyStores => 'Error loading nearby stores';

  @override
  String get storesNearby => 'stores nearby';

  @override
  String get distanceAway => 'away';

  @override
  String get currentLocation => 'Your Location';

  @override
  String get recenter => 'Recenter';

  @override
  String get selectStore => 'Select a store to view details';

  @override
  String get errorCalculatingRoute => 'Impossible de calculer le trajet';

  @override
  String get locatingStores => 'Localisation des magasins…';

  @override
  String get viewStore => 'View Store';

  @override
  String get openNow => 'Open Now';

  @override
  String get closed => 'Closed';

  @override
  String get currentPhoneNumber => 'Current Phone Number';

  @override
  String get newPhoneNumber => 'New Phone Number';

  @override
  String get noPhoneNumberSet => 'No phone number set';

  @override
  String get addressSelected => 'Address selected successfully';

  @override
  String get vendorNotifications => 'Notifications vendeur';

  @override
  String get noNotificationsTitle => 'Aucune notification';

  @override
  String get noNotifications =>
      'Vous n\'avez aucune notification pour le moment.';

  @override
  String get noVendorNotifications =>
      'Vous n\'avez aucune notification de commande.';

  @override
  String get markAllAsRead => 'Tout marquer comme lu';

  @override
  String get deleteAllNotifications => 'Supprimer toutes les notifications';

  @override
  String get deleteAllNotificationsConfirm =>
      'Êtes-vous sûr de vouloir supprimer toutes vos notifications ?';

  @override
  String get allNotificationsMarkedAsRead =>
      'Toutes les notifications ont été marquées comme lues.';

  @override
  String get allNotificationsDeleted =>
      'Toutes les notifications ont été supprimées.';

  @override
  String get deleteAll => 'Supprimer tout';

  @override
  String get reserveYourOrder => 'Réserver votre commande';

  @override
  String get bookingInstructions =>
      'Pour finaliser votre réservation, veuillez compléter les champs obligatoires.';

  @override
  String get useSavedInfo => 'Utiliser mes informations enregistrées';

  @override
  String get emailRequired => 'Veuillez entrer votre email';

  @override
  String get phoneRequired => 'Veuillez entrer votre numéro de téléphone';

  @override
  String get orderNotesOptional => 'Notes de commande (facultatif)';

  @override
  String get orderNotesHint => 'Ajoutez des notes pour votre commande...';

  @override
  String get onlinePayment => 'Paiement en ligne';

  @override
  String get onlinePaymentSubtitle => 'Paiement sécurisé via Konnect';

  @override
  String get cashOnDelivery => 'Paiement à la livraison';

  @override
  String get cashOnDeliverySubtitle => 'Payer à la réception de votre commande';

  @override
  String get totalToPay => 'Total à payer:';

  @override
  String get currency => 'DT';

  @override
  String get processing => 'Traitement...';

  @override
  String get pay => 'Payer';

  @override
  String get confirmOrder => 'Confirmer la commande';

  @override
  String get pleaseLoginForOnlinePayment =>
      'Veuillez vous connecter pour payer en ligne.';

  @override
  String get paymentPendingMessage =>
      'Commande en attente. Le paiement n\'est pas encore confirmé.';

  @override
  String get verifyPayment => 'Vérification du paiement';

  @override
  String get paymentVerificationMessage =>
      'Après le paiement Konnect, revenez ici et vérifiez le statut.';

  @override
  String get paymentNotConfirmed => 'Paiement pas encore confirmé.';

  @override
  String get later => 'Plus tard';

  @override
  String get verify => 'Vérifier';

  @override
  String get orderCancelled => 'La commande temporaire a été annulée.';

  @override
  String get orderNotCancelled =>
      'La commande temporaire n\'a pas pu être annulée automatiquement.';

  @override
  String get paymentFailedDetails => 'La commande temporaire a été annulée.';

  @override
  String get paymentMethodTitle => 'Mode de paiement';

  @override
  String get privacyDataCollection => 'Collecte des informations';

  @override
  String get privacyDataCollectionContent =>
      'Nous collectons les informations que vous nous fournissez directement lors de votre utilisation de la plateforme ECOPLAT, telles que votre nom, adresse e-mail, numéro de téléphone et informations de paiement.';

  @override
  String get privacyDataUsage => 'Utilisation des informations';

  @override
  String get privacyDataUsageContent =>
      'Les informations collectées sont utilisées pour :\n- Gérer vos réservations et commandes.\n- Communiquer avec vous concernant votre compte ou vos réservations.\n- Améliorer nos services et personnaliser votre expérience.\n- Respecter nos obligations légales et réglementaires.';

  @override
  String get privacyDataSecurity => 'Sécurité des données';

  @override
  String get privacyDataSecurityContent =>
      'Nous mettons en place des mesures techniques et organisationnelles pour protéger vos données personnelles contre tout accès non autorisé, altération, divulgation ou destruction.';

  @override
  String get privacyYourRights => 'Vos droits';

  @override
  String get privacyYourRightsContent =>
      '- Droit d\'accès à vos données personnelles.\n- Droit de rectification des informations inexactes.';

  @override
  String get privacyDataSharing => 'Partage des informations';

  @override
  String get privacyDataSharingContent =>
      'ECOPLAT ne vend pas vos données personnelles. Elles peuvent être partagées uniquement avec :\n- Les commerciales pour exécuter la réservation.\n- Nos prestataires de services techniques (paiement, hébergement, Analytics).\n- Les autorités légales si la loi l\'exige.';

  @override
  String get privacyCookies => 'Cookies';

  @override
  String get privacyCookiesContent =>
      'La plateforme utilise des cookies pour améliorer votre expérience utilisateur, analyser le trafic et vous proposer des contenus adaptés.';

  @override
  String get privacyPolicyChanges => 'Modifications de la politique';

  @override
  String get privacyPolicyChangesContent =>
      'ECOPLAT se réserve le droit de modifier cette Politique de Confidentialité à tout moment. Les changements seront publiés sur cette page avec la date de mise à jour.';

  @override
  String get privacyUserResponsibility =>
      'Responsabilité des utilisateurs et vendeurs';

  @override
  String get privacyUserResponsibilityContent =>
      'Les utilisateurs et commerciales sont seuls responsables des contenus qu\'ils publient sur la plateforme ECOPLAT, notamment les photos, vidéos, descriptions, avis ou messages.\n\nEn publiant du contenu sur ECOPLAT, vous déclarez :\n- Être l\'auteur ou détenir les droits nécessaires sur ce contenu.\n- Ne pas violer les droits d\'autrui (droit à l\'image, propriété intellectuelle, vie privée).\n- Ne pas diffuser de contenu offensant, discriminatoire, diffamatoire ou contraire à la loi tunisienne.\n\nECOPLAT ne saurait être tenue responsable du contenu diffusé par ses utilisateurs ou commerciales, ni des conséquences liées à leur publication, partage ou republication sur la plateforme.';

  @override
  String get privacyContentLicense => 'Autorisation d\'utilisation du contenu';

  @override
  String get privacyContentLicenseContent =>
      'En publiant un contenu sur ECOPLAT (photo, vidéo, description, etc.), vous accordez à ECOPLAT une licence non exclusive, mondiale, gratuite et transférable pour :\n- Héberger, afficher, reproduire et diffuser ce contenu sur la plateforme et ses canaux officiels (site, application, réseaux sociaux).\n- L\'utiliser à des fins de promotion, communication ou valorisation de la plateforme, uniquement dans le respect de votre droit à l\'image et de votre vie privée.';

  @override
  String get privacyContentRemoval => 'Suppression ou signalement';

  @override
  String get privacyContentRemovalContent =>
      'ECOPLAT se réserve le droit de supprimer, masquer ou suspendre tout contenu jugé contraire à ses conditions d\'utilisation ou à la loi tunisienne, sans préavis ni indemnité.';

  @override
  String get privacyContact => 'Contact';

  @override
  String get privacyContactContent =>
      'Pour toute question relative à la protection de vos données personnelles, contactez-nous à : contact@ecoplat.tn';

  @override
  String get orderCustomer => '/wc/v3/orders?customer=';
}
