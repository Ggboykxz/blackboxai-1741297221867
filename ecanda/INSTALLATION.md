# Guide d'installation eCanda

## Configuration complète de l'application

### 1. Prérequis

Assurez-vous d'avoir installé :
- Flutter SDK 3.0+ ([Installation Flutter](https://flutter.dev/docs/get-started/install))
- Android Studio ou Xcode
- Git
- Un éditeur de code (VS Code recommandé)

### 2. Installation des dépendances

```bash
cd ecanda
flutter pub get
```

### 3. Configuration Firebase

#### Étape 1 : Créer un projet Firebase

1. Allez sur [Firebase Console](https://console.firebase.google.com)
2. Cliquez sur "Ajouter un projet"
3. Nommez votre projet "eCanda"
4. Suivez les étapes de création

#### Étape 2 : Ajouter les applications

**Pour Android :**
1. Dans Firebase Console, cliquez sur l'icône Android
2. Package name : `com.gabon.ecanda`
3. Téléchargez `google-services.json`
4. Placez-le dans `android/app/`

**Pour iOS :**
1. Dans Firebase Console, cliquez sur l'icône iOS
2. Bundle ID : `com.gabon.ecanda`
3. Téléchargez `GoogleService-Info.plist`
4. Placez-le dans `ios/Runner/`

#### Étape 3 : Activer les services Firebase

Dans Firebase Console, activez :

1. **Authentication**
   - Allez dans Authentication > Sign-in method
   - Activez "Email/Password"

2. **Cloud Firestore**
   - Allez dans Firestore Database
   - Créez une base de données en mode test
   - Règles de sécurité (à configurer) :

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Products collection
    match /products/{productId} {
      allow read: if true;
      allow create: if request.auth != null && 
                      get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'vendeur';
      allow update, delete: if request.auth != null && 
                               resource.data.vendeurId == request.auth.uid;
    }
    
    // Orders collection
    match /orders/{orderId} {
      allow read: if request.auth != null && 
                    (resource.data.clientId == request.auth.uid || 
                     resource.data.vendeurId == request.auth.uid);
      allow create: if request.auth != null;
      allow update: if request.auth != null && 
                      resource.data.vendeurId == request.auth.uid;
    }
    
    // Shops collection
    match /shops/{shopId} {
      allow read: if true;
      allow write: if request.auth != null && 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'vendeur';
    }
  }
}
```

3. **Firebase Storage**
   - Allez dans Storage
   - Démarrez en mode test
   - Règles de sécurité :

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /products/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    match /shops/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
    match /users/{userId}/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### 4. Configuration Google Maps

#### Obtenir une clé API

1. Allez sur [Google Cloud Console](https://console.cloud.google.com)
2. Créez un nouveau projet ou sélectionnez un projet existant
3. Activez les APIs suivantes :
   - Maps SDK for Android
   - Maps SDK for iOS
   - Places API
   - Geocoding API
4. Créez des identifiants (API Key)

#### Configurer la clé API

**Pour Android :**

Éditez `android/app/src/main/AndroidManifest.xml` et remplacez `YOUR_GOOGLE_MAPS_API_KEY_HERE` par votre clé API.

**Pour iOS :**

1. Ouvrez `ios/Runner/AppDelegate.swift`
2. Ajoutez votre clé API :

```swift
import UIKit
import Flutter
import GoogleMaps

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("YOUR_GOOGLE_MAPS_API_KEY_HERE")
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
```

3. Éditez `ios/Runner/Info.plist` et ajoutez :

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Cette application a besoin de votre localisation pour trouver les boutiques près de vous</string>
<key>NSLocationAlwaysUsageDescription</key>
<string>Cette application a besoin de votre localisation pour trouver les boutiques près de vous</string>
```

### 5. Configuration des paiements mobiles

#### Airtel Money

1. Contactez Airtel Gabon pour obtenir les identifiants API
2. Documentation : [Airtel Money API](https://developers.airtel.africa)

#### Moov Money

1. Contactez Moov Africa Gabon pour obtenir les identifiants API
2. Documentation : Contactez Moov directement

**Note :** L'implémentation actuelle utilise une simulation de paiement. Pour la production, vous devrez intégrer les vraies APIs.

### 6. Lancer l'application

#### Mode développement

```bash
# Vérifier les appareils disponibles
flutter devices

# Lancer sur Android
flutter run

# Lancer sur iOS
flutter run -d ios

# Lancer en mode debug avec hot reload
flutter run --debug
```

#### Build de production

**Android (APK) :**
```bash
flutter build apk --release
```

**Android (App Bundle pour Play Store) :**
```bash
flutter build appbundle --release
```

**iOS :**
```bash
flutter build ios --release
```

### 7. Tests

```bash
# Tests unitaires
flutter test

# Analyse du code
flutter analyze

# Vérifier les dépendances
flutter pub outdated
```

### 8. Problèmes courants

#### Erreur : "Firebase not initialized"
- Vérifiez que `google-services.json` et `GoogleService-Info.plist` sont bien placés
- Assurez-vous que Firebase est initialisé dans `main.dart`

#### Erreur : "Google Maps not showing"
- Vérifiez que la clé API est correcte
- Assurez-vous que les APIs sont activées dans Google Cloud Console
- Vérifiez les permissions de localisation

#### Erreur : "Build failed"
- Nettoyez le projet : `flutter clean`
- Réinstallez les dépendances : `flutter pub get`
- Vérifiez la version de Flutter : `flutter doctor`

### 9. Déploiement

#### Google Play Store (Android)

1. Créez un compte développeur Google Play
2. Générez une clé de signature :
```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
3. Configurez `android/key.properties`
4. Build l'App Bundle : `flutter build appbundle --release`
5. Uploadez sur Play Console

#### Apple App Store (iOS)

1. Créez un compte Apple Developer
2. Configurez les certificats et profils de provisioning
3. Build l'application : `flutter build ios --release`
4. Ouvrez Xcode et archivez l'application
5. Uploadez via App Store Connect

### 10. Support

Pour toute question :
- Email : support@ecanda.ga
- Documentation Flutter : https://flutter.dev/docs
- Documentation Firebase : https://firebase.google.com/docs

---

Bonne chance avec votre application eCanda ! 🚀
