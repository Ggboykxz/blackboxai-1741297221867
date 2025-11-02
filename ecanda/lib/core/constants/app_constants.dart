class AppConstants {
  static const String appName = 'eCanda';
  static const String appVersion = '1.0.0';
  static const String currency = 'FCFA';
  static const String countryCode = '+241'; // Gabon
  
  // User Roles
  static const String roleClient = 'client';
  static const String roleVendeur = 'vendeur';
  
  // Payment Methods
  static const String airtelMoney = 'Airtel Money';
  static const String moovMoney = 'Moov Money';
  
  // Firebase Collections
  static const String usersCollection = 'users';
  static const String productsCollection = 'products';
  static const String ordersCollection = 'orders';
  static const String shopsCollection = 'shops';
  static const String categoriesCollection = 'categories';
  
  // Order Status
  static const String orderPending = 'en_attente';
  static const String orderConfirmed = 'confirmée';
  static const String orderInProgress = 'en_cours';
  static const String orderDelivered = 'livrée';
  static const String orderCancelled = 'annulée';
  
  // Product Categories
  static const List<String> productCategories = [
    'Électronique',
    'Mode & Vêtements',
    'Alimentation',
    'Maison & Jardin',
    'Beauté & Santé',
    'Sports & Loisirs',
    'Livres & Médias',
    'Jouets & Enfants',
    'Automobile',
    'Autres',
  ];
  
  // Validation
  static const int minPasswordLength = 6;
  static const int maxProductNameLength = 100;
  static const int maxDescriptionLength = 500;
}
