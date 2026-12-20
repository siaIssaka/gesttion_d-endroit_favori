# Gestion des endroits favoris

Application mobile développée avec **Flutter** permettant d'enregistrer, de consulter, de modifier et de supprimer des endroits favoris.

Chaque endroit peut contenir :

- un nom ;
- une photo prise avec la caméra ;
- une position GPS ;
- une adresse obtenue par géocodage ;
- une mini-carte Google Maps ;
- une page de détail.

Les données sont enregistrées localement dans une base de données **SQLite**. Les photos sont copiées dans le stockage privé de l'application afin de rester disponibles après sa fermeture ou son redémarrage.

## Fonctionnalités principales

### 1. Ajouter un endroit

- Saisir le nom de l'endroit.
- Prendre une photo avec la caméra.
- Récupérer la position GPS.
- Obtenir l'adresse correspondante par géocodage.
- Enregistrer les informations dans SQLite.
- Sauvegarder durablement la photo.

### 2. Consulter un endroit

- Afficher la liste des endroits enregistrés.
- Consulter la photo et le nom.
- Afficher l'adresse lorsqu'elle est disponible.
- Accéder à une page de détail.
- Visualiser la position sur une carte Google Maps lorsque les coordonnées sont disponibles.

### 3. Modifier un endroit

Pour modifier un endroit :

1. Effectuer un appui long sur l'endroit souhaité.
2. Vérifier la photo, le nom et l'adresse affichés dans le menu.
3. Choisir **Modifier cet endroit**.
4. Le formulaire s'ouvre avec les informations existantes.
5. Modifier le nom, la photo ou la localisation.
6. Enregistrer les modifications.

L'identifiant de l'endroit est conservé pendant la modification. Si aucune nouvelle photo n'est choisie, l'ancienne photo est conservée.

### 4. Supprimer un endroit

Pour supprimer un endroit :

1. Effectuer un appui long sur l'élément souhaité.
2. Vérifier son nom et sa photo dans le menu.
3. Choisir **Supprimer cet endroit**.
4. Confirmer la suppression.

La suppression retire :
- l'enregistrement de la base SQLite ;
- l'endroit de la liste affichée ;
- la photo correspondante du stockage de l'application.

Une confirmation est demandée avant la suppression définitive.

## Technologies utilisées

- Flutter stable 3.50.3
- Dart 3.14.3
- Riverpod 3.5.0
- SQLite avec sqflite
- Google Maps Flutter 2.20.1
- Geolocator 14.2.0
- Geocoding 5.1.0
- Image Picker 1.2.4
- UUID 4.7.0
- Path
- Path Provider

## Prérequis

### Windows

1. Installer Flutter stable depuis https://docs.flutter.dev/get-started/install/windows.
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

Pour un test sur téléphone physique, activer le **débogage USB** sur Android et brancher le téléphone.

Vérifier que l'appareil est reconnu :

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

## Structure du projet

```text
gestion_endroits_favori/
│
├── android/
├── ios/
├── lib/
│   ├── main.dart
│   │
│   ├── modele/
│   │   └── endroit.dart
│   │
│   ├── database/
│   │   └── database_helper.dart
│   │
│   ├── providers/
│   │   └── endroits_provider.dart
│   │
│   ├── vue/
│   │   ├── ajout_endroit.dart
│   │   ├── endroit_detail.dart
│   │   └── endroits_interface.dart
│   │
│   └── widgets/
│       ├── image_prise.dart
│       ├── localisation_prise.dart
│       └── endroits_list.dart
│
├── test/
│   └── widget_test.dart
│
├── pubspec.yaml
└── README.md
```

### Rôle des principaux fichiers

| Fichier | Responsabilité |
|---|---|
| `main.dart` | Point d'entrée de l'application |
| `modele/endroit.dart` | Modèle de données Endroit |
| `database/database_helper.dart` | Création et opérations SQLite |
| `providers/endroits_provider.dart` | Gestion de l'état et logique métier |
| `vue/ajout_endroit.dart` | Ajout et modification |
| `vue/endroit_detail.dart` | Affichage des détails |
| `vue/endroits_interface.dart` | Interface principale |
| `widgets/image_prise.dart` | Prise de photo |
| `widgets/localisation_prise.dart` | Récupération de la localisation |
| `widgets/endroits_list.dart` | Affichage de la liste et actions contextuelles |

## Stockage des données

L'application utilise SQLite pour conserver les informations des endroits.

La base de données est créée automatiquement au premier lancement.

Nom de la base :

```text
endroits_favoris.db
```

Nom de la table :

```text
endroits
```

Structure de la table :

| Champ | Type | Description |
|---|---|---|
| id | TEXT | Identifiant unique |
| nom | TEXT | Nom de l'endroit |
| image | TEXT | Chemin de la photo |
| latitude | REAL | Latitude GPS |
| longitude | REAL | Longitude GPS |
| adresse | TEXT | Adresse géographique |

Les photos sont copiées dans un dossier `photos` situé dans le stockage privé de l'application.

Les informations restent disponibles après la fermeture de l'application. Elles peuvent toutefois être perdues si les données de l'application sont effacées ou si celle-ci est désinstallée.

## Configuration de Google Maps sur Android

1. Créer un projet Google Cloud.
2. Activer **Maps SDK for Android**.
3. Créer une clé API.
4. Restreindre la clé à l'application Android avec :
   - le package : `com.example.gestion_endroits_favori` ;
   - le SHA-1 du certificat de développement ou de publication.
5. Ajouter la clé dans `android/app/src/main/AndroidManifest.xml` :

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="VOTRE_CLE_API"/>
```

Le manifeste Android doit également contenir les permissions nécessaires :

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
```

Ne publiez jamais une clé API réelle sans restriction. Pour une publication professionnelle, utilisez une configuration adaptée à chaque variante de compilation.

## Configuration iOS

La plateforme iOS existe dans le projet, mais la configuration Google Maps et les descriptions de permissions doivent être vérifiées avant utilisation.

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

Lancer l'application sur un appareil connecté :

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

L'application est principalement destinée à Android, notamment pour l'utilisation de la caméra, du GPS et de Google Maps.

Les plateformes Windows, Web et iOS doivent être testées séparément, car certaines fonctionnalités dépendent des plugins et de leur configuration.

## Utilisation

### Ajouter un endroit

1. Démarrer l'application.
2. Appuyer sur le bouton `+`.
3. Saisir le nom de l'endroit.
4. Appuyer sur **Prendre une photo**.
5. Autoriser l'accès à la caméra.
6. Prendre la photo.
7. Appuyer sur **Obtenir ma localisation**.
8. Autoriser l'accès à la localisation.
9. Vérifier l'adresse et la mini-carte.
10. Appuyer sur **Enregistrer l'endroit**.

La photo est obligatoire. La localisation est facultative.

### Consulter un endroit

1. Depuis l'écran principal, appuyer sur un élément de la liste.
2. La page de détail affiche la photo, le nom, l'adresse et la carte si les coordonnées sont disponibles.

### Modifier un endroit

1. Effectuer un appui long sur un endroit.
2. Identifier l'endroit grâce à sa photo et à son nom.
3. Appuyer sur **Modifier cet endroit**.
4. Effectuer les changements souhaités.
5. Enregistrer les modifications.

### Supprimer un endroit

1. Effectuer un appui long sur un endroit.
2. Identifier l'endroit sélectionné.
3. Appuyer sur **Supprimer cet endroit**.
4. Confirmer la suppression.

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

### Tests SQLite sur Windows

Le plugin `sqflite` utilise une configuration spécifique pour les tests sur les plateformes de bureau.

Si les tests sont exécutés sur Windows avec `sqflite_common_ffi`, installer cette dépendance de développement :

```powershell
flutter pub add --dev sqflite_common_ffi
```

Initialiser la base de données dans `test/widget_test.dart` :

```dart
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  // Conserver les tests existants.
}
```

Cette configuration concerne les tests sur les plateformes de bureau, pas le fonctionnement normal de l'application Android.

## Génération d'une APK Android

APK de débogage :

```powershell
flutter build apk --debug
```

APK de publication :

```powershell
flutter build apk --release
```

L'APK est généré dans :

```text
build/app/outputs/flutter-apk/
```

## Dépannage

### La caméra ne s'ouvre pas

- Vérifier que l'autorisation caméra est accordée.
- Vérifier que la caméra fonctionne dans une autre application.
- Sur émulateur, utiliser un appareil virtuel configuré avec une caméra.

### La localisation reste indisponible

- Activer le GPS.
- Autoriser la localisation pendant l'utilisation de l'application.
- Vérifier la connexion Internet si le géocodage en dépend.
- Sur émulateur, définir une position simulée.

### La carte reste blanche

- Vérifier que la clé Google Maps est valide.
- Vérifier que Maps SDK for Android est activé.
- Vérifier les restrictions de package et de certificat.
- Vérifier la connexion Internet.

### Les endroits ne s'affichent plus

- Vérifier que la base SQLite est correctement initialisée.
- Vérifier que les fichiers des photos existent toujours.
- Vérifier les erreurs dans la console Flutter.

### L'application utilise une ancienne configuration Android

Exécuter :

```powershell
flutter clean
flutter pub get
flutter run
```

---

## Auteur

Projet réalisé dans le cadre d'un apprentissage du développement d'applications mobiles avec Flutter et Dart.
