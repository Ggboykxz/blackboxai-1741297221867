# eCanda - Application E-Commerce Gabonaise 🇬🇦

![eCanda Logo](assets/images/logo.png)

## 📱 À propos

**eCanda** est une application mobile e-commerce conçue spécifiquement pour le marché gabonais. Elle permet aux clients d'acheter des produits locaux et aux vendeurs de gérer leur boutique en ligne avec facilité.

### Fonctionnalités principales

#### Pour les Clients 🛍️
- **Catalogue de produits** : Parcourez des milliers de produits locaux
- **Recherche et filtres** : Trouvez rapidement ce que vous cherchez
- **Panier d'achat** : Ajoutez vos produits favoris
- **Paiement mobile** : Payez en FCFA via Airtel Money ou Moov Money
- **Localisation des boutiques** : Trouvez les boutiques près de chez vous sur une carte interactive
- **Suivi des commandes** : Suivez vos commandes en temps réel
- **Historique d'achats** : Consultez vos achats précédents

#### Pour les Vendeurs 🏪
- **Tableau de bord** : Vue d'ensemble de votre activité
- **Gestion des produits** : Ajoutez, modifiez et supprimez vos produits
- **Gestion des commandes** : Suivez et gérez les commandes de vos clients
- **Gestion de la boutique** : Configurez votre boutique (nom, localisation, horaires)
- **Statistiques** : Suivez vos ventes et revenus
- **Gestion du stock** : Gérez votre inventaire en temps réel

## 🛠️ Technologies utilisées

- **Framework** : Flutter 3.0+
- **Langage** : Dart
- **Backend** : Firebase
  - Firebase Authentication
  - Cloud Firestore
  - Firebase Storage
- **State Management** : BLoC Pattern
- **Cartes** : Google Maps Flutter
- **Paiements** : Airtel Money & Moov Money API

## 📋 Prérequis

- Flutter SDK (3.0.0 ou supérieur)
- Dart SDK (2.17.0 ou supérieur)
- Android Studio / Xcode
- Compte Firebase
- Clés API Google Maps

## 🚀 Installation

### 1. Cloner le projet

```bash
git clone https://github.com/votre-username/ecanda.git
cd ecanda
```

### 2. Installer les dépendances

```bash
flutter pub get
```

### 3. Configuration Firebase

1. Créez un projet Firebase sur [console.firebase.google.com](https://console.firebase.google.com)
2. Ajoutez une application Android et iOS
3. Téléchargez les fichiers de configuration :
   - `google-services.json` pour Android (placez dans `android/app/`)
   - `GoogleService-Info.plist` pour iOS (placez dans `ios/Runner/`)

4. Activez les services Firebase :
   - Authentication (Email/Password)
   - Cloud Firestore
   - Firebase Storage

### 4. Configuration Google Maps

1. Obtenez une clé API Google Maps
2. Ajoutez la clé dans :
   - Android : `android/app/src/main/AndroidManifest.xml`
   - iOS : `ios/Runner/AppDelegate.swift`

### 5. Lancer l'application

```bash
# Pour Android
flutter run

# Pour iOS
flutter run -d ios
```

## 📱 Structure du projet

```
ecanda/
├── lib/
│   ├── main.dart
│   ├── core/
│   │   ├── constants/      # Constantes de l'application
│   │   ├── theme/          # Thème et styles
│   │   └── utils/          # Utilitaires
│   ├── features/
│   │   ├── auth/           # Authentification
│   │   ├── client/         # Interface client
│   │   ├── vendeur/        # Interface vendeur
│   │   ├── products/       # Gestion des produits
│   │   ├── cart/           # Panier d'achat
│   │   ├── orders/         # Commandes
│   │   ├── payment/        # Paiements
│   │   └── location/       # Localisation
│   └── shared/
│       └── widgets/        # Widgets réutilisables
├── assets/
│   ├── images/
│   └── icons/
└── test/
```

## 🎨 Design

L'application utilise les couleurs du drapeau gabonais :
- **Vert** (#009E60) : Couleur principale
- **Jaune** (#FFD100) : Couleur secondaire
- **Bleu** (#3A75C4) : Couleur tertiaire

## 💳 Méthodes de paiement

### Airtel Money
- Paiement instantané
- Confirmation par SMS
- Sécurisé et fiable

### Moov Money
- Paiement rapide
- Notification push
- Transaction sécurisée

## 🗺️ Localisation

L'application utilise Google Maps pour :
- Afficher les boutiques sur une carte
- Calculer les distances
- Fournir des itinéraires

## 🔐 Sécurité

- Authentification sécurisée avec Firebase
- Données chiffrées
- Transactions sécurisées
- Validation côté serveur

## 📊 Base de données

### Collections Firestore

#### users
```json
{
  "id": "string",
  "email": "string",
  "name": "string",
  "phone": "string",
  "role": "client | vendeur",
  "address": "string",
  "shopId": "string",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

#### products
```json
{
  "id": "string",
  "name": "string",
  "description": "string",
  "price": "number",
  "category": "string",
  "images": ["string"],
  "vendeurId": "string",
  "shopId": "string",
  "stock": "number",
  "isAvailable": "boolean",
  "createdAt": "timestamp"
}
```

#### orders
```json
{
  "id": "string",
  "clientId": "string",
  "vendeurId": "string",
  "items": [{}],
  "totalAmount": "number",
  "status": "string",
  "paymentMethod": "string",
  "deliveryAddress": "string",
  "createdAt": "timestamp"
}
```

#### shops
```json
{
  "id": "string",
  "name": "string",
  "vendeurId": "string",
  "location": {
    "latitude": "number",
    "longitude": "number",
    "address": "string"
  },
  "isOpen": "boolean",
  "createdAt": "timestamp"
}
```

## 🧪 Tests

```bash
# Tests unitaires
flutter test

# Tests d'intégration
flutter test integration_test/
```

## 📦 Build

### Android (APK)
```bash
flutter build apk --release
```

### Android (App Bundle)
```bash
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## 🤝 Contribution

Les contributions sont les bienvenues ! Pour contribuer :

1. Fork le projet
2. Créez une branche (`git checkout -b feature/AmazingFeature`)
3. Commit vos changements (`git commit -m 'Add some AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrez une Pull Request

## 📄 Licence

Ce projet est sous licence MIT. Voir le fichier `LICENSE` pour plus de détails.

## 👥 Auteurs

- **Votre Nom** - *Développeur principal* - [GitHub](https://github.com/votre-username)

## 📞 Support

Pour toute question ou support :
- Email : support@ecanda.ga
- Téléphone : +241 XX XX XX XX

## 🙏 Remerciements

- Firebase pour l'infrastructure backend
- Flutter pour le framework mobile
- La communauté open-source

---

**eCanda** - Votre marketplace gabonaise 🇬🇦
