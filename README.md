# Gestion des endroits favoris

Application Flutter permettant d'enregistrer des lieux favoris avec :

- un nom ;
- une photo prise avec la caméra ;
- une position GPS ;
- une adresse obtenue par géocodage ;
- une mini-carte Google Maps ;
- une page de détail pour chaque endroit.

Les données sont conservées uniquement pendant l'exécution de l'application. Elles ne sont pas enregistrées sur le disque entre deux redémarrages.

## Technologies utilisées

- Flutter stable 3.50.3
- Dart 3.14.3
- Riverpod 3.5.0
- Google Maps Flutter 2.20.1
- Geolocator 14.2.0
- Geocoding 5.1.0
- Image Picker 1.2.4
- UUID 4.7.0

## Prérequis

### Windows

1. Installer Flutter stable depuis `https://docs.flutter.dev/get-started/install/windows`.
2. Ajouter le dossier `flutter\bin` au `PATH` Windows.
3. Installer Android Studio.
4. Depuis Android Studio, installer :
   - Android SDK ;
   - Android SDK Command-line Tools ;
   - Android SDK Platform Tools ;
   - Android Emulator.
5. Accepter les licences Android :

```powershell
flutter doctor --android-licenses
```

6. Vérifier l'installation :

```powershell
flutter doctor -v
```

Pour un test sur téléphone physique, activer le **débogage USB** sur Android et brancher le téléphone. Il doit apparaître dans la commande suivante :

```powershell
flutter devices
```

Une clé API Google Maps est nécessaire pour afficher les cartes.

## Installation du projet

Depuis PowerShell, à la racine du projet :

```powershell
cd C:\flutter_projet\gestion_endroits_favori
flutter pub get
flutter doctor
```

Les fichiers sont organisés ainsi :

- `lib/main.dart` : point d'entrée et configuration de l'application ;
- `lib/modele/endroit.dart` : modèle de données ;
- `lib/providers/endroits_provider.dart` : état Riverpod ;
- `lib/vue/` : écrans principal, ajout et détail ;
- `lib/widgets/` : photo, localisation et liste ;
- `test/widget_test.dart` : test principal Flutter.

## Configuration de Google Maps sur Android

1. Créer un projet Google Cloud.
2. Activer **Maps SDK for Android**.
3. Créer une clé API.
4. Restreindre la clé à l'application Android avec :
   - le package : `com.example.gestion_endroits_favori` ;
   - le SHA-1 de votre certificat de développement ou de publication.
5. Remplacer la valeur du `meta-data` dans `android/app/src/main/AndroidManifest.xml` :

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="VOTRE_CLE_API"/>
```

Le projet contient déjà les permissions suivantes dans le manifeste Android :

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

Ne commitez jamais une clé réelle sans restriction. Pour une publication professionnelle, utilisez une configuration par variante, non une clé ouverte.

## Configuration iOS

La plateforme iOS existe dans le projet, mais la configuration Google Maps et les descriptions de permissions ne sont pas encore présentes.

Avant de lancer l'application sur iPhone ou simulateur iOS :

1. Activer **Maps SDK for iOS** dans Google Cloud.
2. Ajouter la clé dans `ios/Runner/AppDelegate.swift` :

```swift
import GoogleMaps

GMSServices.provideAPIKey("VOTRE_CLE_API")
```

Appeler cette méthode avant `return super.application(...)`.

3. Ajouter dans `ios/Runner/Info.plist` :

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>L'application utilise votre position pour enregistrer vos lieux favoris.</string>
<key>NSCameraUsageDescription</key>
<string>L'application utilise la caméra pour prendre une photo du lieu.</string>
```

4. Sur macOS, exécuter :

```bash
cd ios
pod install
cd ..
flutter run
```

## Lancement de l'application

Lister les appareils disponibles :

```powershell
flutter devices
```

Lancer avec un appareil connecté :

```powershell
flutter run -d <ID_APPAREIL>
```

Exemples :

```powershell
flutter run -d 095973737D046352
flutter run -d windows
flutter run -d chrome
```

Pour lancer sur un émulateur Android :

```powershell
flutter emulators
flutter emulators --launch <NOM_EMULATEUR>
flutter run
```

Cette application est surtout prévue pour Android, avec la caméra, la localisation et Google Maps. Windows, Web et iOS doivent être considérés comme des plateformes à valider davantage.

## Utilisation

### 1. Ajouter un endroit

1. Démarrer l'application.
2. Appuyer sur le bouton `+` dans la barre supérieure.
3. Saisir le nom de l'endroit.
4. Appuyer sur **Prendre une photo**.
5. Autoriser l'accès à la caméra.
6. Prendre la photo.
7. Appuyer sur **Obtenir ma localisation**.
8. Autoriser l'accès à la localisation.
9. Vérifier l'adresse affichée et la mini-carte.
10. Appuyer sur **Enregistrer l'endroit**.

La photo, les coordonnées et l'adresse sont obligatoirement enregistrées dans l'état de l'application selon les informations saisies. La photo est obligatoire ; la localisation est optionnelle.

### 2. Consulter un endroit

1. Depuis l'écran principal, appuyer sur un élément de la liste.
2. La page de détail affiche :
   - la photo ;
   - le nom ;
   - l'adresse ;
   - une carte centrée sur les coordonnées, si elles sont disponibles.

### 3. Supprimer un endroit

La fonctionnalité de suppression existe dans le `EndroitsNotifier`, mais aucun bouton de suppression n'est actuellement exposé dans l'interface.

### 4. Limitations actuelles

- aucune persistance locale ni base de données ;
- aucun compte utilisateur ;
- aucune sauvegarde après fermeture complète ;
- aucun bouton de suppression dans l'interface ;
- aucune modification d'un endroit existant ;
- aucune connexion Internet requise pour démarrer, mais nécessaire pour les cartes.

## Vérification et tests

Analyser le code :

```powershell
flutter analyze
```

Exécuter les tests :

```powershell
flutter test
```

Vérifier les dépendances obsolètes :

```powershell
flutter pub outdated
```

Mettre à jour les dépendances compatibles :

```powershell
flutter pub upgrade
```

## Génération d'une APK Android

APK de débogage :

```powershell
flutter build apk --debug
```

APK de publication :

```powershell
flutter build apk --release
```

L'APK est généré dans `build/app/outputs/flutter-apk/`.

## Dépannage

### La caméra ne s'ouvre pas

- Vérifier que l'autorisation caméra est accordée pour l'application.
- Vérifier que la caméra fonctionne dans une autre application.
- Sur émulateur, utiliser un émulateur configuré avec une caméra virtuelle.

### La localisation reste indisponible

- Activer le GPS.
- Autoriser la localisation à **l'utilisation de l'application**.
- Vérifier les données mobiles ou le Wi-Fi.
- Sur émulateur, définir une position simulée depuis les paramètres de l'émulateur.

### La carte reste blanche

- Vérifier que la clé Google Maps est valide.
- Vérifier que Maps SDK for Android est activé.
- Vérifier les restrictions de package et de certificat.
- Vérifier l'accès Internet.

### L'application utilise une ancienne configuration Android

Exécuter :

```powershell
flutter clean
flutter pub get
flutter run
```
