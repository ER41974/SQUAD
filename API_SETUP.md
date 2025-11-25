# Configuration des API Google

Ce document explique comment obtenir et configurer les clés d'API nécessaires pour les fonctionnalités de l'application Family Hub.

## 1. Clé d'API Google Maps (pour la géolocalisation)

La géolocalisation et l'affichage de la carte nécessitent une clé d'API Google Maps.

### Étapes :
1.  **Accédez à la Google Cloud Console** : [https://console.cloud.google.com/](https://console.cloud.google.com/)
2.  **Créez un nouveau projet** (ou sélectionnez-en un existant).
3.  **Activez les APIs nécessaires** pour Flutter :
    *   **Maps SDK for Android**
    *   **Maps SDK for iOS**
4.  **Créez une clé d'API** :
    *   Allez dans "Identifiants" (Credentials).
    *   Cliquez sur "Créer des identifiants" -> "Clé d'API".
    *   **Important :** Restreignez la clé pour sécuriser son utilisation. Ajoutez des restrictions pour les applications Android (par nom de package et signature SHA-1) et iOS (par ID de bundle).
5.  **Intégrez la clé dans le projet Flutter** :

    *   **Pour Android** (`android/app/src/main/AndroidManifest.xml`) :
        ```xml
        <application ...>
            <meta-data android:name="com.google.android.geo.API_KEY"
                       android:value="VOTRE_CLE_API_ICI"/>
            ...
        </application>
        ```
    *   **Pour iOS** (`ios/Runner/AppDelegate.swift`) :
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
            GMSServices.provideAPIKey("VOTRE_CLE_API_ICI")
            GeneratedPluginRegistrant.register(with: self)
            return super.application(application, didFinishLaunchingWithOptions: launchOptions)
          }
        }
        ```

## 2. API Google Photos & Google Drive

Pour interagir avec un album partagé Google Photos et potentiellement lister des fichiers Drive, vous aurez besoin de configurer un accès OAuth 2.0.

### Étapes :
1.  Dans la Google Cloud Console, **activez les APIs suivantes** pour votre projet :
    *   **Google Photos Library API**
    *   **Google Drive API**
2.  **Configurez l'écran de consentement OAuth** :
    *   Allez dans "Écran de consentement OAuth".
    *   Choisissez "Externe" (External).
    *   Remplissez les informations de l'application (nom, email, etc.).
    *   **Ajoutez les scopes (champs d'application)** nécessaires :
        *   Pour Google Photos : `https://www.googleapis.com/auth/photoslibrary.appendonly`
        *   Pour Google Drive (si intégration avancée) : `https://www.googleapis.com/auth/drive.readonly`
3.  **Créez des identifiants OAuth 2.0** :
    *   Allez dans "Identifiants" -> "Créer des identifiants" -> "ID client OAuth".
    *   Sélectionnez le type d'application (**Android** et **iOS**).
    *   Suivez les instructions pour obtenir les **ID Client** pour chaque plateforme. Vous aurez besoin du nom de package (Android) et de l'ID de bundle (iOS).
4.  **Intégration** : L'authentification se fera via le package `google_sign_in`. La configuration de ce package dans l'application (notamment pour iOS) vous demandera de fournir ces informations.

---

**Note sur la sécurité :** Ne stockez jamais vos clés d'API directement dans le code source versionné. Pour un vrai projet, utilisez des variables d'environnement via un fichier `.env` (avec un package comme `flutter_dotenv`) et ajoutez ce fichier au `.gitignore`.
