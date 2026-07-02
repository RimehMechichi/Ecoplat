// lib/core/constants/app_strings.dart
class AppStrings {
  // ============================================================
  // APP
  // ============================================================
  static const String appName = 'Ecoplat';

  // ============================================================
  // AUTHENTICATION
  // ============================================================
  static const String welcomeBack = 'Bienvenue sur Ecoplat';
  static const String signIn = 'Se connecter';
  static const String signUp = "S'inscrire";
  static const String signOut = 'Se déconnecter';
  static const String email = 'Email';
  static const String password = 'Mot de passe';
  static const String confirmPassword = 'Confirmer le mot de passe';
  static const String forgotPassword = 'Mot de passe oublié?';
  static const String enterEmailAndPassword =
      'Entrer votre email et mot de passe';
  static const String enterEmail = 'Entrer votre email';
  static const String createAccount = 'Créer un compte';
  static const String alreadyHaveAccount = 'Déjà inscrit?';
  static const String dontHaveAccount = 'Pas de compte?';
  static const String signInWithGoogle = 'Se connecter avec Google';
  static const String signUpWithGoogle = "S'inscrire avec Google";
  static const String signInWithApple = 'Se connecter avec Apple';
  static const String signUpWithApple = "S'inscrire avec Apple";
  static const String signInWithFacebook = 'Se connecter avec Facebook';
  static const String authRequired = 'Authentification requise';
  static const String pleaseLogin =
      'Veuillez vous connecter pour voir vos commandes.';

  // ============================================================
  // AUTHENTICATION ERRORS
  // ============================================================
  static const String signInFailed =
      'Échec de la connexion. Veuillez réessayer.';
  static const String signInCanceled = 'Connexion annulée.';
  static const String signUpFailed =
      "Échec de l'inscription. Veuillez réessayer.";
  static const String invalidCredentials = 'Email ou mot de passe incorrect.';
  static const String accountLocked =
      'Compte verrouillé. Veuillez contacter le support.';
  static const String tooManyAttempts =
      'Trop de tentatives. Veuillez réessayer plus tard.';
  static const String errorSignInFailed =
      'Échec de la connexion. Veuillez réessayer.';
  static const String errorSignUpFailed =
      "Échec de l'inscription. Veuillez réessayer.";
  static const String errorStoreProfileLoad =
      'Impossible de charger le profil du magasin.';
  // ============================================================
  // NETWORK ERRORS
  // ============================================================
  static const String connectionLost =
      'Connexion internet perdue. Veuillez vérifier votre réseau.';
  static const String requestTimeout =
      'La requête a expiré. Veuillez réessayer.';
  static const String serverUnavailable =
      'Service indisponible. Veuillez réessayer plus tard.';
  static const String requestFailed =
      'La requête a échoué. Veuillez réessayer.';

  // ============================================================
  // STORE ERRORS
  // ============================================================
  static const String storeNotFound = 'Magasin non trouvé.';
  static const String storeLoadFailed =
      'Impossible de charger les informations du magasin.';
  static const String errorLoadingStores =
      'Erreur lors du chargement des magasins';
  static const String errorLoadingStore =
      'Erreur lors du chargement du magasin';
  static const String errorUpdatingStore =
      'Erreur lors de la mise à jour du magasin';
  static const String errorLoadingStoresByCategory =
      'Erreur lors du chargement des magasins par catégorie';

  // ============================================================
  // USER ERRORS
  // ============================================================
  static const String userNotFound = 'Utilisateur non trouvé.';
  static const String userLoadFailed =
      'Impossible de charger les informations de l\'utilisateur.';
  static const String profileUpdateFailed =
      'Impossible de mettre à jour le profil.';
  static const String errorLoadingUser =
      'Erreur lors du chargement de l\'utilisateur';
  static const String errorUpdatingUser =
      'Erreur lors de la mise à jour de l\'utilisateur';
  static const String errorDeletingAccount =
      'Erreur lors de la suppression du compte';

  // ============================================================
  // STORE
  // ============================================================
  static const String store = 'Magasin';
  static const String createStoreAccount = 'Créer un compte magasin';
  static const String storeInfo = 'Informations du magasin';
  static const String storeName = 'Nom du magasin';
  static const String storeDescription = 'Description du magasin';
  static const String storeAddress = 'Adresse du magasin';
  static const String storePhone = 'Téléphone du magasin';
  static const String storeEmail = 'Email du magasin';
  static const String storeLogo = 'Logo du magasin';
  static const String storeImage = 'Image du magasin';
  static const String completeProfile = 'Compléter le profil';
  static const String generalInfo = 'Générales';
  static const String address = 'Adresse';

  // ============================================================
  // ORDERS
  // ============================================================
  static const String orders = 'Commandes';
  static const String order = 'Commande';
  static const String orderNumber = 'Commande N°';
  static const String date = 'Date';
  static const String total = 'Total';
  static const String noOrders = 'Aucune commande';
  static const String noOrdersMessage =
      'Vous n\'avez pas encore passé de commande';
  static const String browseProducts = 'Parcourir les produits';
  static const String orderDetails = 'Détails de la commande';
  static const String orderStatus = 'Statut';
  static const String orderItems = 'Articles';
  static const String orderTotal = 'Total de la commande';
  static const String orderPlacedOn = 'Commandé le';
  static const String quantity = 'Quantité';
  static const String errorLoadingOrders =
      'Erreur lors du chargement des commandes';
  static const String errorCreatingOrder =
      'Erreur lors de la création de la commande';
  static const String errorLoadingOrder =
      'Erreur lors du chargement de la commande';
  static const String errorCancellingOrder =
      'Erreur lors de l\'annulation de la commande.';

  // ============================================================
  // ORDER STATUS
  // ============================================================
  static const String status = 'Statut';
  static const String statusPending = 'En attente';
  static const String statusProcessing = 'En cours';
  static const String statusOnHold = 'En pause';
  static const String statusCompleted = 'Terminé';
  static const String statusCancelled = 'Annulé';
  static const String statusRefunded = 'Remboursé';
  static const String statusFailed = 'Échoué';
  static const String statusTrash = 'Corbeille';
  static const String statusConfirmed = 'Confirmé';

  // ============================================================
  // FORM LABELS
  // ============================================================
  static const String firstName = 'Prénom';
  static const String lastName = 'Nom';
  static const String phoneNumber = 'Numéro de téléphone';
  static const String city = 'Ville';
  static const String country = 'Pays';
  static const String postalCode = 'Code postal';
  static const String street = 'Rue';
  static const String search = 'Rechercher...';
  static const String state = 'État / Région';
  static const String username = 'Nom d\'utilisateur';

  // ============================================================
  // BUTTONS
  // ============================================================
  static const String submit = 'Soumettre';
  static const String cancel = 'Annuler';
  static const String continue_ = 'Continuer';
  static const String save = 'Enregistrer';
  static const String edit = 'Modifier';
  static const String delete = 'Supprimer';
  static const String update = 'Mettre à jour';
  static const String back = 'Retour';
  static const String next = 'Suivant';
  static const String previous = 'Précédent';
  static const String confirm = 'Confirmer';
  static const String viewAll = 'Voir tout';
  static const String viewMore = 'Voir plus';
  static const String clearAll = 'Tout effacer';
  static const String retry = 'Réessayer';
  static const String refresh = 'Rafraîchir';
  static const String close = 'Fermer';

  // ============================================================
  // MESSAGES
  // ============================================================
  static const String loading = 'Chargement...';
  static const String success = 'Succès!';
  static const String error = 'Erreur!';
  static const String warning = 'Attention!';
  static const String info = 'Information';
  static const String somethingWentWrong = 'Une erreur est survenue';
  static const String pleaseTryAgain = 'Veuillez réessayer';

  // ============================================================
  // VALIDATION
  // ============================================================
  static const String fieldRequired = 'Ce champ est requis';
  static const String invalidEmail = 'Email invalide';
  static const String invalidPhone = 'Numéro de téléphone invalide';
  static const String passwordTooShort =
      'Le mot de passe doit contenir au moins 6 caractères';
  static const String passwordsDoNotMatch =
      'Les mots de passe ne correspondent pas';
  static const String invalidPostalCode = 'Code postal invalide';

  // ============================================================
  // ERRORS
  // ============================================================
  static const String networkError = 'Erreur de connexion';
  static const String serverError = 'Erreur serveur';
  static const String unknownError = 'Une erreur inattendue est survenue';
  static const String sessionExpired =
      'Session expirée. Veuillez vous reconnecter';
  static const String unauthorized = 'Non autorisé';
  static const String forbidden = 'Accès interdit';
  static const String notFound = 'Ressource non trouvée';
  static const String noInternet = 'Pas de connexion internet';

  // ============================================================
  // SUCCESS MESSAGES
  // ============================================================
  static const String profileCompleted = 'Profil complété avec succès!';
  static const String storeCreated = 'Magasin créé avec succès!';
  static const String storeUpdated = 'Magasin mis à jour avec succès!';
  static const String imageUploaded = 'Image téléchargée avec succès!';
  static const String orderPlaced = 'Commande passée avec succès!';
  static const String changesSaved = 'Modifications enregistrées!';

  // ============================================================
  // NAVIGATION
  // ============================================================
  static const String home = 'Accueil';
  static const String profile = 'Profil';
  static const String settings = 'Paramètres';
  static const String ordersTab = 'Commandes';
  static const String products = 'Produits';
  static const String categories = 'Catégories';
  static const String favorites = 'Favoris';
  static const String cart = 'Panier';
  static const String notifications = 'Notifications';

  // ============================================================
  // PRODUCTS
  // ============================================================
  static const String productName = 'Nom du produit';
  static const String productPrice = 'Prix';
  static const String productDescription = 'Description';
  static const String productCategory = 'Catégorie';
  static const String addToCart = 'Ajouter au panier';
  static const String addToFavorites = 'Ajouter aux favoris';
  static const String inStock = 'En stock';
  static const String outOfStock = 'Rupture de stock';
  static const String regularPrice = 'Prix régulier';
  static const String salePrice = 'Prix de vente';
  static const String productStatus = 'Statut du produit';
  static const String published = 'Publié';
  static const String pending = 'En attente';
  static const String draft = 'Brouillon';
  static const String all = 'Tous';
  static const String noProductsFound = 'Aucun produit trouvé';
  static const String noProductsMessage =
      'Aucun produit trouvé pour ce statut.';
  static const String productUpdatedSuccess = 'Produit mis à jour avec succès';
  static const String saveChanges = 'Enregistrer les modifications';
  static const String saving = 'Enregistrement...';
  static const String editProduct = 'Modifier le produit';
  static const String productImages = 'Images du produit';
  static const String productInfo = 'Informations';
  static const String stock = 'Stock';
  static const String sale = 'Vente';
  static const String purchasable = 'Achetable';
  static const String notPurchasable = 'Non achetable';
  static const String fullDescription = 'Description complète';
  static const String editProductButton = 'Modifier le produit';

  // ============================================================
  // PRODUCT ERRORS
  // ============================================================
  static const String errorLoadingProducts =
      'Erreur lors du chargement des produits';
  static const String errorLoadingProduct =
      'Erreur lors du chargement du produit';
  static const String errorLoadingMyProducts =
      'Erreur lors du chargement de vos produits';
  static const String errorLoadingVendorProducts =
      'Erreur lors du chargement des produits du vendeur';
  static const String errorLoadingCategoryProducts =
      'Erreur lors du chargement des produits par catégorie';
  static const String errorLoadingTagProducts =
      'Erreur lors du chargement des produits par tag';
  static const String errorCreatingProduct =
      'Erreur lors de la création du produit';
  static const String errorUpdatingProduct =
      'Erreur lors de la mise à jour du produit';
  static const String errorSearchingProducts =
      'Erreur lors de la recherche de produits';
  static const String errorLoadingFeaturedProducts =
      'Erreur lors du chargement des produits vedettes';
  static const String errorDeletingProduct =
      'Erreur lors de la suppression du produit.';

  // ============================================================
  // CART
  // ============================================================
  static const String cartEmpty = 'Panier vide';
  static const String cartEmptyMessage =
      'Votre panier est vide. Commencez à ajouter des produits!';
  static const String checkout = 'Passer à la caisse';
  static const String subtotal = 'Sous-total';
  static const String shipping = 'Livraison';
  static const String tax = 'Taxes';
  static const String totalPrice = 'Total';
  static const String remove = 'Retirer';
  static const String updateCart = 'Mettre à jour le panier';
  static const String yourCart = 'Votre panier';
  static const String bookNow = 'Réserver';
  static const String continueShopping = 'Continuer vos achats';

  // ============================================================
  // IMAGE PICKER
  // ============================================================
  static const String selectImage = 'Sélectionner une image';
  static const String takePhoto = 'Prendre une photo';
  static const String chooseFromGallery = 'Choisir de la galerie';
  static const String imageError = 'Erreur lors de la sélection de l\'image';
  static const String imageTooLarge = 'L\'image ne doit pas dépasser 5MB';
  static const String imageUploadError =
      'Erreur lors du téléchargement de l\'image';

  // ============================================================
  // PROFILE
  // ============================================================
  static const String myProfile = 'Mon profil';
  static const String editProfile = 'Modifier le profil';
  static const String changePassword = 'Changer le mot de passe';
  static const String currentPassword = 'Mot de passe actuel';
  static const String newPassword = 'Nouveau mot de passe';
  static const String personalInfo = 'Informations personnelles';
  static const String enterFirstName = 'Entrez votre prénom';
  static const String enterLastName = 'Entrez votre nom';
  static const String firstNameRequired = 'Prénom requis';
  static const String lastNameRequired = 'Nom requis';
  static const String profileUpdated = 'Profil mis à jour avec succès!';
  static const String guest = 'Invité';
  static const String noEmail = 'Pas d\'email';
  static const String myOrders = 'Mes commandes';
  static const String myCart = 'Mon panier';
  static const String myProducts = 'Mes produits';
  static const String editStoreInfo = 'Modifier informations magasin';
  static const String contactUs = 'Nous contacter';
  static const String contactUsMessage =
      'Merci de nous contacter sur cet email : contact@ecoplat.tn';
  static const String privacyPolicy = 'Politique de confidentialité';
  static const String deleteAccount = 'Supprimer mon compte';
  static const String confirmDeleteAccount = 'Confirmation de suppression';
  static const String confirmDeleteAccountMessage =
      'Cette action est définitive.\nToutes vos données seront supprimées.\n\nVoulez-vous continuer ?';
  static const String deletingAccount = 'Suppression du compte...';
  static const String logout = 'Déconnexion';
  static const String myActivity = 'MON ACTIVITÉ';
  static const String ecoMember = 'Eco member';
  static const String account = 'Compte';
  static const String accountSettings = 'Paramètres du compte';
  static const String editProfileSubtitle =
      'Modifier vos informations personnelles';
  static const String changePasswordSubtitle = 'Modifier votre mot de passe';
  static const String changePhoneNumber = 'Changer le numéro de téléphone';
  static const String changePhoneNumberSubtitle =
      'Modifier votre numéro de téléphone';
  static const String enterCurrentPassword = 'Entrez votre mot de passe actuel';
  static const String enterNewPassword = 'Entrez votre nouveau mot de passe';
  static const String confirmNewPassword =
      'Confirmez votre nouveau mot de passe';
  static const String passwordChanged = 'Mot de passe changé avec succès!';
  static const String errorChangingPassword =
      'Erreur lors du changement de mot de passe';
  static const String phoneUpdated =
      'Numéro de téléphone mis à jour avec succès!';
  static const String errorUpdatingPhone =
      'Erreur lors de la mise à jour du téléphone';
  static const String enterPhoneNumber = 'Entrez votre numéro de téléphone';

  // ============================================================
  // SETTINGS
  // ============================================================
  static const String theme = 'Thème';
  static const String lightTheme = 'Clair';
  static const String darkTheme = 'Sombre';
  static const String systemTheme = 'Système';
  static const String language = 'Langue';
  static const String notificationsSettings = 'Notifications';
  static const String locationSettings = 'Localisation';
  static const String privacy = 'Confidentialité';
  static const String terms = 'Conditions d\'utilisation';
  static const String about = 'À propos';
  static const String version = 'Version';

  // ============================================================
  // CHANGE SPACE
  // ============================================================
  static const String changeSpace = "Changer l'espace profil?";
  static const String or = 'OU';

  // ============================================================
  // MISC
  // ============================================================
  static const String noInternetConnection = 'Pas de connexion internet';
  static const String connectionRestored = 'Connexion rétablie';
  static const String loadingFailed = 'Échec du chargement';
  static const String dataNotFound = 'Données non trouvées';
  static const String emptyStateTitle = 'Rien à afficher';
  static const String emptyStateMessage = 'Il n\'y a rien ici pour le moment';

  // ============================================================
  // COMPLETE STORE PROFILE
  // ============================================================
  static const String storeAddressHint = 'Entrez l\'adresse de votre magasin';
  static const String pleaseFillAddress =
      'Veuillez remplir les détails de l\'adresse';
  static const String pleaseSelectImage = 'Veuillez sélectionner une image';
  static const String profileCompleteSuccess = 'Profil complété avec succès!';
  static const String storeProfileError =
      'Impossible de charger le profil du store';
  static const String selectStoreLogo = 'Sélectionner le logo du magasin';
  static const String uploadStoreImage = 'Télécharger l\'image du magasin';
  static const String continueText = 'Continuer';
  static const String finish = 'Terminer';
  static const String previousStep = 'Précédent';
  static const String logoSelected = 'Logo sélectionné ✓';
  static const String pleaseSelectLogo =
      'Veuillez sélectionner une image pour le logo';

  // ============================================================
  // SIGN IN / SIGN UP
  // ============================================================
  static const String welcomeToEcoplat = 'Bienvenue sur Ecoplat';
  static const String enterEmailPassword = 'Entrer votre email et mot de passe';
  static const String noAccount = 'Pas de compte?';
  static const String createOne = 'Créer un';
  static const String changeProfileSpace = 'Changer l\'espace profil?';
  static const String loadingStoreProfile = 'Chargement du profil...';
  static const String createAccountTitle = 'Créer un compte';
  static const String signUpDescription =
      'Entrez votre nom, email et mot de passe pour vous inscrire.';
  static const String storeSignUpDescription =
      'Entrez vos informations générales pour vous inscrire en tant que magasin.';
  static const String storeInfoLabel = 'Informations du magasin';
  static const String storeNameLabel = 'Nom du magasin';
  static const String storeDescriptionLabel = 'Description du magasin';
  static const String storePhoneLabel = 'Téléphone du magasin';
  static const String storeEmailLabel = 'Email du magasin';

  // ============================================================
  // ADD PRODUCT
  // ============================================================
  static const String newProduct = 'Nouveau produit';
  static const String addProduct = 'Ajouter le produit';
  static const String addingProduct = 'Ajout du produit...';
  static const String productAddedSuccess = 'Produit ajouté avec succès!';
  static const String errorAddingProduct = 'Erreur lors de l\'ajout du produit';
  static const String errorLoadingCategories =
      'Erreur lors du chargement des catégories';
  static const String userNotLoggedIn = 'Utilisateur non connecté';
  static const String pleaseSelectCategory =
      'Veuillez sélectionner une catégorie';
  static const String tapToAddImage = 'Appuyez pour ajouter une image';
  static const String productNameHint = 'Nom du produit';
  static const String price = 'Prix';
  static const String priceHint = 'Prix';
  static const String optional = 'Optionnel';
  static const String category = 'Catégorie';
  static const String selectCategory = 'Sélectionner une catégorie';
  static const String loadingCategories = 'Chargement des catégories...';
  static const String shortDescription = 'Description courte';
  static const String shortDescriptionHint = 'Description courte du produit';
  static const String descriptionHint = 'Description complète du produit';

  // ============================================================
  // STOCK MANAGEMENT
  // ============================================================
  static const String stockManagement = 'Gestion du stock';
  static const String manageStock = 'Gérer le stock';
  static const String manageStockSubtitle =
      'Activer le suivi de l\'inventaire pour ce produit';
  static const String stockQuantity = 'Quantité en stock';
  static const String stockQuantityHint = 'Ex: 100';
  static const String pleaseEnterStockQuantity =
      'Veuillez entrer la quantité en stock';
  static const String lowStockThreshold = 'Seuil de stock faible';
  static const String lowStockThresholdHint = 'Ex: 10 (Optionnel)';
  static const String stockStatus = 'Statut du stock';
  static const String onBackorder = 'En commande';
  static const String backorders = 'Commandes en attente';
  static const String backordersNo = 'Ne pas autoriser';
  static const String backordersNotify = 'Autoriser avec notification';
  static const String backordersYes = 'Autoriser';
  static const String soldIndividually = 'Vendu individuellement';
  static const String soldIndividuallySubtitle =
      'Limiter à un article par commande';

  // ============================================================
  // API ERRORS
  // ============================================================
  static const String apiConfigMissing = 'Configuration API manquante';

  // ============================================================
  // DASHBOARD
  // ============================================================
  static const String dashboard = 'Tableau de bord';
  static const String loadingDashboard = 'Chargement du tableau de bord...';
  static const String totalOrders = 'Total Commandes';
  static const String publishedProducts = 'Produits Publiés';
  static const String draftProducts = 'Produits Brouillon';
  static const String weeklySales = 'Ventes Hebdomadaires';
  static const String orderStatusDistribution = 'Statut des Commandes';
  static const String mon = 'Lun';
  static const String tue = 'Mar';
  static const String wed = 'Mer';
  static const String thu = 'Jeu';
  static const String fri = 'Ven';
  static const String sat = 'Sam';
  static const String sun = 'Dim';

  // ============================================================
  // STORE ORDERS
  // ============================================================
  static const String noStoreOrdersMessage = 'Aucune commande trouvée.';
  static const String loadingOrders = 'Chargement des commandes...';

  // ============================================================
  // STORE PROFILE
  // ============================================================
  static const String editStoreProfile = 'Modifier le profil magasin';
  static const String storeProfileUpdated =
      'Profil magasin mis à jour avec succès!';
  static const String storeNameHint = 'Entrez le nom de votre boutique';
  static const String storePhoneHint = 'Entrez le numéro de téléphone';
  static const String addressLine1 = 'Adresse ligne 1';
  static const String addressLine1Hint = 'Entrez l\'adresse ligne 1';
  static const String addressLine2 = 'Adresse ligne 2';
  static const String addressLine2Hint =
      'Entrez l\'adresse ligne 2 (optionnel)';
  static const String cityHint = 'Entrez la ville';
  static const String postalCodeHint = 'Entrez le code postal';
  static const String stateRegion = 'État / Région';
  static const String stateRegionHint = 'Entrez l\'état ou la région';
  static const String countryHint = 'Pays';

  // ============================================================
  // TAB NAVIGATION
  // ============================================================
  static const String add = 'Ajouter';

  // ============================================================
  // LOCATION
  // ============================================================
  static const String locationPermission = 'Permission de localisation';
  static const String locationPermissionRequired =
      'Autorisation de localisation requise';
  static const String locationPermissionDescription =
      'Pour vous offrir la meilleure expérience, nous avons besoin de votre position pour trouver les commerces près de chez vous.';
  static const String allowLocation = 'Autoriser la localisation';
  static const String skipForNow = 'Passer pour l\'instant';
  static const String locationPermissionDenied =
      'Permission de localisation refusée';
  static const String errorGettingLocation =
      'Erreur lors de la récupération de votre position';
  static const String loadingLocation = 'Chargement de votre position...';
  static const String errorLoadingLocation =
      'Erreur lors du chargement de votre position';
  static const String locationSkipped =
      'Vous allez voir tous les restaurants disponibles';
  static const String locationServiceDisabled =
      'Service de localisation désactivé. Veuillez l\'activer dans les paramètres.';
  static const String locationPermissionDeniedMessage =
      'Permission refusée, vous allez voir tous les restaurants';
  static const String locationSettingsTitle = 'Autorisation de localisation';
  static const String locationSettingsMessage =
      'La permission de localisation est nécessaire pour trouver les restaurants près de chez vous. Veuillez l\'autoriser dans les paramètres.';
  static const String openSettings = 'Ouvrir les paramètres';
  static const String gettingLocation = 'Récupération de votre position...';
  static const String locationSaved = 'Position enregistrée avec succès!';
  static const String tapToAdjustPosition =
      'Appuyez pour ajuster votre position';
  static const String confirmMyPosition = 'Confirmer ma position';
  static const String gettingAddress = 'Récupération de l\'adresse...';
  static const String tapMapToAdjust =
      'Vous pouvez appuyer sur la carte pour ajuster votre position.';

  // ============================================================
  // WELCOME
  // ============================================================
  static const String welcomeMessage =
      'Bienvenue sur notre app EcoPlat ! Profitez de repas à moitié prix tout en protégeant l\'environnement';
  static const String clientSpace = 'Espace Client';
  static const String storeSpace = 'Espace Commercial';
  static const String contactUsQuestion = 'Contactez nous?';

  // ============================================================
  // LOADING & ERRORS
  // ============================================================
  static const String errorLoadingSpace =
      'Erreur lors du chargement de l\'espace';

  // ============================================================
  // ONBOARDING
  // ============================================================
  static const String getStarted = "Commencer";
  static const String onboardingTitle1 = "Tous vos favoris";
  static const String onboardingText1 =
      "Commandez depuis les meilleurs restaurants locaux\navec une livraison facile et à la demande.";
  static const String onboardingTitle2 = "Livraison gratuite";
  static const String onboardingText2 =
      "Livraison gratuite pour les nouveaux clients via Apple Pay\net autres méthodes de paiement.";
  static const String onboardingTitle3 = "Choisissez votre nourriture";
  static const String onboardingText3 =
      "Trouvez facilement votre type de nourriture préférée\net vous serez livré dans un large éventail.";

  // ============================================================
  // STORES
  // ============================================================
  static const String restaurants = 'Restaurants';
  static const String searchRestaurantHint = 'Rechercher un restaurant...';
  static const String loadingRestaurants = 'Chargement des restaurants...';
  static const String noRestaurants = 'Aucun restaurant disponible';
  static const String noRestaurantsMessage =
      'Aucun restaurant trouvé pour le moment.';
  static const String unknownStore = 'Magasin inconnu';
  static const String various = 'Various';
  static const String uncategorized = 'Non catégorisé';

  // ============================================================
  // SEARCH
  // ============================================================
  static const String noSearchResults = 'Aucun résultat';
  static const String noSearchResultsMessage =
      'Aucun restaurant ne correspond à votre recherche.';
  static const String clearSearch = 'Effacer la recherche';
  static const String results = 'résultats';
  static const String reset = 'Réinitialiser';
  static const String searchProductHint = 'Rechercher un produit...';
  static const String searchForProducts =
      'Recherchez un produit pour commencer';

  // ============================================================
  // PRODUCTS (Home & Search)
  // ============================================================
  static const String loadingProducts = 'Chargement des produits...';
  static const String noProductsAvailable = 'Aucun produit disponible';
  static const String noProductsHomeMessage =
      'Aucun produit trouvé. Essayez de réinitialiser les filtres.';
  static const String noDescription = 'Aucune description disponible';

  // ============================================================
  // PRODUCT CARD
  // ============================================================
  static const String open = 'Ouvert';
  static const String priceRange = 'Price Range';

  // ============================================================
  // INFO
  // ============================================================
  static const String cookieSandwich = "Cookie Sandwich";
  static const String cookieSandwichDescription =
      "Shortbread, chocolate turtle cookies, and red velvet. 8 ounces cream cheese, softened.";
  static const String required = "Required";

  // ============================================================
  // PAYMENT METHODS
  // ============================================================
  static const String paymentMethods = 'Méthodes de paiement';
  static const String noPaymentMethods = 'Aucune méthode de paiement';
  static const String addPaymentMethod = 'Ajouter une méthode de paiement';
  static const String defaultPayment = 'Par défaut';
  static const String cardHolder = 'Titulaire';
  static const String expiryDate = 'Date d\'expiration';
  static const String setDefault = 'Définir comme défaut';
  static const String loadingPaymentMethods =
      'Chargement des méthodes de paiement...';
  static const String confirmDeletePaymentMessage =
      'Êtes-vous sûr de vouloir supprimer cette carte';
  static const String paymentMethodDeleted =
      'Méthode de paiement supprimée avec succès!';
  static const String editPaymentMethod = 'Modifier la carte';
  static const String noPaymentMethodsMessage =
      'Ajoutez votre première carte de paiement';
  static const String cardType = 'Type de carte';
  static const String cardNumber = 'Numéro de carte';
  static const String paymentMethodAdded = 'Carte ajoutée avec succès';
  static const String paymentMethodUpdated = 'Carte mise à jour avec succès';
  static const String invalidCardNumber = 'Numéro de carte invalide';
  static const String invalidExpiryDate = 'Date d\'expiration invalide';
  static const String cardExpired = 'Cette carte a expiré';
  static const String cashOnDeliveryDescription =
      'Le client paie à la réception de la commande.';
  static const String onlinePaymentKonnect = 'Paiement en ligne Konnect';
  static const String onlinePaymentDescription =
      'Le paiement par carte est effectué sur la page sécurisée Konnect pendant la commande.';

  // ============================================================
  // DANGER ZONE
  // ============================================================
  static const String dangerZone = 'Zone dangereuse';
  static const String deleteAccountSubtitle =
      'Supprimer définitivement votre compte et toutes vos données';
  static const String accountDeleted = 'Compte supprimé avec succès!';
  static const String confirmDelete = 'Confirmer la suppression';
  static const String errorUpdatingProfile =
      'Erreur lors de la mise à jour du profil';

  // ============================================================
  // ADDRESS FORM
  // ============================================================
  static const String selectPositionOnMap =
      'Choisissez votre position sur la carte ou saisissez une adresse.';
  static const String searchAddress = 'Rechercher une adresse';
  static const String selectAddress = 'Sélectionner une adresse';
  static const String unknownAddress = 'Adresse inconnue';
  static const String tapOnMap =
      'Appuyez sur la carte pour sélectionner votre adresse';
  static const String confirmAddress = 'Confirmer l\'adresse';
  static const String selectValidAddress =
      'Veuillez sélectionner une adresse valide.';
  static const String addressNotFound =
      'Adresse non trouvée. Veuillez réessayer.';
  static const String couldNotGetAddress =
      'Impossible d\'obtenir l\'adresse pour cette position.';

  // ============================================================
  // NEARBY STORES
  // ============================================================
  static const String nearby = 'Nearby';
  static const String nearbyStores = 'Nearby Stores';
  static const String noNearbyStores = 'No nearby stores found';
  static const String noNearbyStoresMessage =
      'There are no stores within your area. Try adjusting your location or search radius.';
  static const String loadingNearbyStores = 'Loading nearby stores...';
  static const String errorLoadingNearbyStores = 'Error loading nearby stores';
  static const String storesNearby = 'stores nearby';
  static const String distanceAway = 'away';
  static const String currentLocation = 'Your Location';
  static const String recenter = 'Recenter';
  static const String selectStore = 'Select a store to view details';
  static const String errorCalculatingRoute =
      'Impossible de calculer le trajet';
  static const String locatingStores = 'Localisation des magasins…';

  // ============================================================
  // STORE INFO
  // ============================================================
  static const String viewStore = 'View Store';
  static const String openNow = 'Open Now';
  static const String closed = 'Closed';
  static const String currentPhoneNumber = 'Current Phone Number';
  static const String newPhoneNumber = 'New Phone Number';
  static const String noPhoneNumberSet = 'No phone number set';
  static const String addressSelected = 'Address selected successfully';

  // ============================================================
  // NOTIFICATIONS
  // ============================================================
  static const String vendorNotifications = 'Notifications vendeur';
  static const String noNotificationsTitle = 'Aucune notification';
  static const String noNotifications =
      'Vous n\'avez aucune notification pour le moment.';
  static const String noVendorNotifications =
      'Vous n\'avez aucune notification de commande.';
  static const String markAllAsRead = 'Tout marquer comme lu';
  static const String deleteAllNotifications =
      'Supprimer toutes les notifications';
  static const String deleteAllNotificationsConfirm =
      'Êtes-vous sûr de vouloir supprimer toutes vos notifications ?';
  static const String allNotificationsMarkedAsRead =
      'Toutes les notifications ont été marquées comme lues.';
  static const String allNotificationsDeleted =
      'Toutes les notifications ont été supprimées.';
  static const String deleteAll = 'Supprimer tout';

  // ============================================================
  // BOOKING / ORDER
  // ============================================================
  static const String reserveYourOrder = 'Réserver votre commande';
  static const String bookingInstructions =
      'Pour finaliser votre réservation, veuillez compléter les champs obligatoires.';
  static const String useSavedInfo = 'Utiliser mes informations enregistrées';
  static const String emailRequired = 'Veuillez entrer votre email';
  static const String phoneRequired =
      'Veuillez entrer votre numéro de téléphone';
  static const String orderNotesOptional = 'Notes de commande (facultatif)';
  static const String orderNotesHint =
      'Ajoutez des notes pour votre commande...';
  static const String onlinePayment = 'Paiement en ligne';
  static const String onlinePaymentSubtitle = 'Paiement sécurisé via Konnect';
  static const String cashOnDelivery = 'Paiement à la livraison';
  static const String cashOnDeliverySubtitle =
      'Payer à la réception de votre commande';
  static const String totalToPay = 'Total à payer:';
  static const String currency = 'DT';
  static const String processing = 'Traitement...';
  static const String pay = 'Payer';
  static const String confirmOrder = 'Confirmer la commande';
  static const String pleaseLoginForOnlinePayment =
      'Veuillez vous connecter pour payer en ligne.';
  static const String paymentPendingMessage =
      'Commande en attente. Le paiement n\'est pas encore confirmé.';
  static const String verifyPayment = 'Vérification du paiement';
  static const String paymentVerificationMessage =
      'Après le paiement Konnect, revenez ici et vérifiez le statut.';
  static const String paymentNotConfirmed = 'Paiement pas encore confirmé.';
  static const String later = 'Plus tard';
  static const String verify = 'Vérifier';
  static const String orderCancelled = 'La commande temporaire a été annulée.';
  static const String orderNotCancelled =
      'La commande temporaire n\'a pas pu être annulée automatiquement.';
  static const String paymentFailedDetails =
      'La commande temporaire a été annulée.';
  static const String paymentMethodTitle = 'Mode de paiement';

  // ============================================================
  // PRIVACY POLICY
  // ============================================================
  static const String privacyDataCollection = 'Collecte des informations';
  static const String privacyDataCollectionContent =
      'Nous collectons les informations que vous nous fournissez directement lors de votre utilisation de la plateforme ECOPLAT, telles que votre nom, adresse e-mail, numéro de téléphone et informations de paiement.';
  static const String privacyDataUsage = 'Utilisation des informations';
  static const String privacyDataUsageContent =
      'Les informations collectées sont utilisées pour :\n- Gérer vos réservations et commandes.\n- Communiquer avec vous concernant votre compte ou vos réservations.\n- Améliorer nos services et personnaliser votre expérience.\n- Respecter nos obligations légales et réglementaires.';
  static const String privacyDataSecurity = 'Sécurité des données';
  static const String privacyDataSecurityContent =
      'Nous mettons en place des mesures techniques et organisationnelles pour protéger vos données personnelles contre tout accès non autorisé, altération, divulgation ou destruction.';
  static const String privacyYourRights = 'Vos droits';
  static const String privacyYourRightsContent =
      '- Droit d\'accès à vos données personnelles.\n- Droit de rectification des informations inexactes.';
  static const String privacyDataSharing = 'Partage des informations';
  static const String privacyDataSharingContent =
      'ECOPLAT ne vend pas vos données personnelles. Elles peuvent être partagées uniquement avec :\n- Les commerciales pour exécuter la réservation.\n- Nos prestataires de services techniques (paiement, hébergement, Analytics).\n- Les autorités légales si la loi l\'exige.';
  static const String privacyCookies = 'Cookies';
  static const String privacyCookiesContent =
      'La plateforme utilise des cookies pour améliorer votre expérience utilisateur, analyser le trafic et vous proposer des contenus adaptés.';
  static const String privacyPolicyChanges = 'Modifications de la politique';
  static const String privacyPolicyChangesContent =
      'ECOPLAT se réserve le droit de modifier cette Politique de Confidentialité à tout moment. Les changements seront publiés sur cette page avec la date de mise à jour.';
  static const String privacyUserResponsibility =
      'Responsabilité des utilisateurs et vendeurs';
  static const String privacyUserResponsibilityContent =
      'Les utilisateurs et commerciales sont seuls responsables des contenus qu\'ils publient sur la plateforme ECOPLAT, notamment les photos, vidéos, descriptions, avis ou messages.\n\nEn publiant du contenu sur ECOPLAT, vous déclarez :\n- Être l\'auteur ou détenir les droits nécessaires sur ce contenu.\n- Ne pas violer les droits d\'autrui (droit à l\'image, propriété intellectuelle, vie privée).\n- Ne pas diffuser de contenu offensant, discriminatoire, diffamatoire ou contraire à la loi tunisienne.\n\nECOPLAT ne saurait être tenue responsable du contenu diffusé par ses utilisateurs ou commerciales, ni des conséquences liées à leur publication, partage ou republication sur la plateforme.';
  static const String privacyContentLicense =
      'Autorisation d\'utilisation du contenu';
  static const String privacyContentLicenseContent =
      'En publiant un contenu sur ECOPLAT (photo, vidéo, description, etc.), vous accordez à ECOPLAT une licence non exclusive, mondiale, gratuite et transférable pour :\n- Héberger, afficher, reproduire et diffuser ce contenu sur la plateforme et ses canaux officiels (site, application, réseaux sociaux).\n- L\'utiliser à des fins de promotion, communication ou valorisation de la plateforme, uniquement dans le respect de votre droit à l\'image et de votre vie privée.';
  static const String privacyContentRemoval = 'Suppression ou signalement';
  static const String privacyContentRemovalContent =
      'ECOPLAT se réserve le droit de supprimer, masquer ou suspendre tout contenu jugé contraire à ses conditions d\'utilisation ou à la loi tunisienne, sans préavis ni indemnité.';
  static const String privacyContact = 'Contact';
  static const String privacyContactContent =
      'Pour toute question relative à la protection de vos données personnelles, contactez-nous à : contact@ecoplat.tn';

  // ============================================================
  // API ENDPOINTS (Constants)
  // ============================================================
  static const String orderCustomer = '/wc/v3/orders?customer=';
}
