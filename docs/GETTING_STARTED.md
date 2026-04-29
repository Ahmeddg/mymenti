# 🚀 Guide de Démarrage - MyMenti

Un guide complet pour installer, configurer et lancer le projet MyMenti localement.

---

## 📋 Table des Matières

1. [Prérequis](#-prérequis)
2. [Installation Locale](#-installation-locale)
3. [Configuration Firebase](#-configuration-firebase)
4. [Lancer l'Application](#-lancer-lapplication)
5. [Architecture et Fichiers Importants](#-architecture-et-fichiers-importants)
6. [Commandes Utiles](#-commandes-utiles)
7. [Dépannage](#-dépannage)
8. [Ressources Utiles](#-ressources-utiles)

---

## 🔧 Prérequis

### Système d'exploitation
- **Windows 10+**, **macOS 10.14+**, ou **Linux** (Ubuntu 18.04+)

### Outils Obligatoires

| Outil | Version | Lien de téléchargement |
|-------|---------|------------------------|
| Flutter SDK | 3.2.4+ | [flutter.dev](https://flutter.dev/docs/get-started/install) |
| Dart SDK | 3.2.4+ | (Inclus avec Flutter) |
| Git | Latest | [git-scm.com](https://git-scm.com) |
| Éditeur | VS Code / Android Studio | [VS Code](https://code.visualstudio.com) ou [Android Studio](https://developer.android.com/studio) |

### Outils Recommandés

```bash
# Firebase CLI
npm install -g firebase-tools

# FlutterFire CLI (pour configurer Firebase)
dart pub global activate flutterfire_cli

```

### Compte Firebase Gratuit
Créez un compte à [firebase.google.com](https://firebase.google.com)

---

## 📦 Installation Locale

### Étape 1: Cloner le Projet

```bash
# Via HTTPS
git clone https://github.com/votre-username/mymenti.git
cd mymenti

# Ou via SSH
git clone git@github.com:votre-username/mymenti.git
cd mymenti
```

### Étape 2: Vérifier Flutter

```bash
# Vérifier l'installation
flutter --version

# Lancer le doctor pour vérifier les dépendances
flutter doctor

# Résultat attendu:
# ✓ Flutter (Channel stable, 3.2.4+)
# ✓ Dart (Dart SDK 3.2.4+)
# ✓ Android toolchain - develop for Android devices
# ✓ iOS toolchain - develop for iOS devices
# ✓ Chrome - develop for the web
```

### Étape 3: Installer les Dépendances

```bash
# Télécharger et installer toutes les dépendances pubspec.yaml
flutter pub get

# Mettre à jour les dépendances (optionnel)
flutter pub upgrade
```

### Étape 4: Vérifier l'Installation

```bash
# Lister les devices disponibles
flutter devices

# Exemple de résultat:
# chrome           • Chrome           • web    • chrome
# Android device   • emulator         • android• emulator-5554
# iPhone (web)     • iPhone (web)     • web    • ipv4
```

---

## 🔥 Configuration Firebase

### Étape 1: Créer un Projet Firebase

1. Allez sur [console.firebase.google.com](https://console.firebase.google.com)
2. Cliquez sur **"Créer un nouveau projet"**
3. Nommez le projet: `mymenti-dev` (pour le développement)
4. Sélectionnez votre région
5. Acceptez les termes et créez le projet

### Étape 2: Activer les Services Firebase

#### Authentication
```
1. Dans la Console Firebase: Authentication > Fournisseurs
2. Activez "Email/Mot de passe"
   - Cliquez sur "Email/Mot de passe"
   - Activez "Activer la connexion par e-mail/mot de passe"
   - Sauvegardez
3. Activez "Anonyme"
   - Sélectionnez le fournisseur "Anonyme"
   - Activez-le
   - Sauvegardez
```

#### Cloud Firestore
```
1. Dans la Console Firebase: Firestore Database > Créer une base de données
2. Mode de sécurité: Sélectionnez "Mode test" pour développement
3. Région: Sélectionnez la plus proche (ex: Europe - Belgium)
4. Créez la base de données
5. Allez à "Règles" et remplacez par le contenu de firestore.rules
```

### Étape 3: Configurer FlutterFire

```bash
# À la racine du projet
flutterfire configure

# Le CLI vous demandera:
# 1. Quelle plateforme: Sélectionnez Android, iOS, Web, macOS, Windows, Linux
# 2. Quel projet Firebase: Sélectionnez votre projet (ex: mymenti-dev)

# Cela génère lib/firebase_options.dart automatiquement
```

### Étape 4: Vérifier la Configuration

```bash
# Vérifiez que firebase_options.dart a été créé
ls lib/firebase_options.dart
# Sur Windows: dir lib\firebase_options.dart

# Le fichier devrait contenir:
# - DefaultFirebaseOptions.currentPlatform
# - Configuration pour Web, Android, iOS, etc.
```

### Étape 5: Variables d'Environnement (Optionnel)

Créez un fichier `.env` à la racine du projet:

```env
# .env
FIREBASE_PROJECT_ID=mymenti-dev
FIREBASE_API_KEY=your_api_key_here
ENVIRONMENT=development
```

> **Note**: Si vous utilisez `.env`, assurez-vous qu'il est dans `.gitignore`

---

## 🎮 Lancer l'Application

### Via Terminal

#### Web (Navigateur)
```bash
# Lancer sur Chrome
flutter run -d chrome

# Lancer sur un navigateur spécifique
flutter run -d "Windows (web)"  # Windows
flutter run -d "macOS (web)"    # macOS
flutter run -d "Linux (web)"    # Linux
```

#### Android (Émulateur ou Device)
```bash
# Vérifie qu'un device Android est connecté/en cours d'exécution
flutter devices

# Lancer l'app
flutter run

# Ou spécifier le device
flutter run -d emulator-5554

# Pour release (plus rapide)
flutter run --release
```

#### iOS (macOS seulement)
```bash
# Vérifie que Xcode est installé
flutter run -d "iPhone 14 Pro"

# Ou lancer dans le simulateur par défaut
flutter run
```