# 🎉 MyMenti - Application de Présentation Interactive

MyMenti est une plateforme interactive inspirée de Mentimeter, permettant de créer des présentations en temps réel où l'audience peut répondre à des sondages, des quiz et poser des questions en direct.

## 🚀 Fonctionnalités Principales

### 📊 Côté Présentateur
- ✅ Création et gestion de sessions en temps réel
- ✅ Création de différents types de slides (Sondage, Nuage de mots, Quiz, Question ouverte)
- ✅ Navigation dynamique entre les slides
- ✅ Affichage des résultats en temps réel avec graphiques
- ✅ Classement dynamique (Leaderboard) des participants
- ✅ Contrôle complet de la session (pause, reprise, fin)

### 👥 Côté Audience
- ✅ Accès facile via code à 6 chiffres (sans inscription requise)
- ✅ Interface interactive pour répondre aux questions
- ✅ Système de scoring en temps réel basé sur la rapidité et la justesse
- ✅ Visibility du classement live
- ✅ Support du QR code pour rejoindre rapidement

## 🛠️ Stack Technique

| Domaine | Technologie |
|---------|------------|
| **Frontend** | [Flutter](https://flutter.dev/) (Web & Mobile - iOS/Android) |
| **Backend/BDD** | [Firebase Firestore](https://firebase.google.com/docs/firestore) |
| **Authentification** | [Firebase Auth](https://firebase.google.com/docs/auth) |
| **Gestion d'état** | [GetX](https://pub.dev/packages/get) |
| **UI Charts** | [FL Chart](https://pub.dev/packages/fl_chart) |

## 📂 Architecture du Projet

```
lib/
├── controllers/         # Logique métier et gestion d'état (GetX)
├── models/              # Modèles de données (Session, Slide, Res, User)
├── screens/             # Écrans UI
│   ├── presenter/       # Écrans du présentateur
│   ├── audience/        # Écrans de l'audience
│   ├── auth/            # Authentification
│   └── shared/          # Écrans partagés (Leaderboard)
├── services/            # Services de communication Firebase
│   ├── auth_service.dart
│   ├── firestore_service.dart
│   └── results_service.dart
├── utils/               # Utilitaires et thèmes
│   └── app_theme.dart
└── widgets/             # Composants UI réutilisables

android/                # Configuration Android
ios/                    # Configuration iOS
web/                    # Configuration Web
```

## 🔥 Configuration Firebase (ÉTAPE CRUCIALE)

L'application nécessite Firebase pour fonctionner. Suivez ces étapes :

### 1️⃣ Créer un Projet Firebase
1. Accédez à la [Console Firebase](https://console.firebase.google.com/)
2. Créez un nouveau projet (ex: "mymenti")
3. Sélectionnez votre région

### 2️⃣ Activer les Services Firebase
- **Authentication** :
  - Allez dans **Authentication > Fournisseurs de connexion**
  - Activez "Email/Mot de passe"
  - Activez "Anonyme" (pour permettre à l'audience de rejoindre sans compte)
  
- **Cloud Firestore** :
  - Allez dans **Firestore Database**
  - Créez une base de données
  - Mode de démarrage: **Mode test** (pour développement) ou **Mode production** (avec règles de sécurité)
  - Région: Sélectionnez la plus proche de vous

### 3️⃣ Configurer FlutterFire
```bash
# Installez les CLIs si ce n'est pas fait
npm install -g firebase-tools
dart pub global activate flutterfire_cli

# À la racine du projet, exécutez:
flutterfire configure

# Sélectionnez votre projet Firebase
# L'outil génère lib/firebase_options.dart automatiquement
```

### 4️⃣ Appliquer les Règles de Sécurité Firestore
Accédez à **Firestore > Règles** et remplacez le contenu par le fichier `firestore.rules`

---

## 🚀 Démarrage Rapide

### Prérequis
- [Flutter SDK](https://flutter.dev/docs/get-started/install) (v3.2.4+)
- [Dart SDK](https://dart.dev/get-dart)
- Un éditeur (VS Code, Android Studio, ou IntelliJ)
- Un compte Firebase

### Installation

```bash
# 1. Clonez le projet
git clone <votre-repo-url>
cd mymenti

# 2. Installez les dépendances
flutter pub get

# 3. Configurez Firebase (voir section ci-dessus)
flutterfire configure

# 4. Lancez l'application
flutter run

# Pour le web:
flutter run -d chrome

# Pour iOS:
flutter run -d ios

# Pour Android:
flutter run -d android
```

## 📚 Documentation Complète

### 📖 Guides Disponibles:

| Guide | Description | Pour qui | Durée |
|-------|-----------|---------|-------|
| **[GETTING_STARTED.md](./docs/GETTING_STARTED.md)** | Installation, configuration Firebase, lancer l'app | Développeurs débutants | 45 min |
| **[ARCHITECTURE.md](./docs/ARCHITECTURE.md)** | Structure du projet, navigation du code, patterns | Développeurs intermédiaires | 60 min |
| **[FIREBASE_SCHEMA.md](./docs/FIREBASE_SCHEMA.md)** | Modèle de données complet, collections, règles | Tous les développeurs | 90 min |
| **[docs/README.md](./docs/README.md)** | Index complet de la documentation | Tous | 5 min |

### 🚀 Démarrer Rapidement:
1. **[GETTING_STARTED.md](./docs/GETTING_STARTED.md)** - Installation (45 min)
2. **[ARCHITECTURE.md](./docs/ARCHITECTURE.md)** - Comprendre le code (60 min)
3. Explorez `lib/` - Voir les patterns en action

---

## ✅ Checklist de Configuration

Avant de commencer, vérifiez que:

- [ ] Flutter SDK 3.2.4+ installé (`flutter --version`)
- [ ] Projet cloné et `flutter pub get` exécuté
- [ ] Compte Firebase créé
- [ ] `flutterfire configure` exécuté
- [ ] Firestore Database créée
- [ ] Authentication (Email + Anonyme) activée
- [ ] Firestore Rules appliquées (copier depuis `firestore.rules`)
- [ ] Aucune erreur dans `flutter analyze`
- [ ] Application lance avec `flutter run`

✅ **Tous les points cochés?** → Vous êtes prêt à développer! 🎉

---

## 🛠️ Développement Rapide

### Commandes Essentielles:
```bash
# Lancer l'application
flutter run -d chrome          # Web
flutter run                    # Android/iOS

# Vérifier le code
flutter analyze
dart format lib/

# Nettoyer et relancer
flutter clean && flutter pub get && flutter run
```

### Structure Clé:
- **Services**: `lib/services/` - Logique Firestore et Auth
- **Modèles**: `lib/models/` - Session, Slide, Response
- **Écrans**: `lib/screens/` - UI organiser par rôle
- **Controllers**: `lib/controllers/` - État GetX

### Créer une Feature:
1. Ajouter le modèle si nécessaire
2. Ajouter les méthodes Firestore
3. Créer l'écran UI
4. Ajouter la route dans `main.dart`

Voir [ARCHITECTURE.md](./docs/ARCHITECTURE.md#-checklist-pour-ajouter-une-nouvelle-feature) pour la checklist complète.

---

## 🔥 Firebase Simplifié

### Collections Principales:
```
/sessions                     # Présentations
  ├── /participants         # Audience participants
  └── /responses            # Réponses aux questions

/leaderboards                # Classements en temps réel

/users                       # Présentateurs authentifiés
```

Voir [FIREBASE_SCHEMA.md](./docs/FIREBASE_SCHEMA.md) pour la documentation complète.

---

## 🆘 Problème?

- **Installation**: Voir [Dépannage](./docs/GETTING_STARTED.md#-dépannage)
- **Architecture**: Voir [Navigation](./docs/ARCHITECTURE.md#-comment-naviguer-dans-le-code)
- **Firebase**: Voir [FIREBASE_SCHEMA.md](./docs/FIREBASE_SCHEMA.md)
- **Documentation**: Voir [Index Complet](./docs/README.md)
   - Cela générera automatiquement le fichier `lib/firebase_options.dart` nécessaire à l'initialisation.

### Lancer l'application
```bash
flutter run
```

## 📖 Documentation Complémentaire

- [Modèle de Données Firestore](docs/firebase_model.md)
- [Règles de Sécurité](firestore.rules)

---
Développé avec ❤️ pour des présentations plus dynamiques.
