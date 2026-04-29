# 🧭 Guide d'Architecture et Navigation - MyMenti

Guide rapide pour comprendre l'architecture du projet et naviguer efficacement dans le code.

---

## 📊 Diagramme d'Architecture

```
┌─────────────────────────────────────────────────────┐
│                    MyMenti App (Flutter)            │
├─────────────────────────────────────────────────────┤
│                                                     │
│  ┌──────────────────────────────────────────────┐  │
│  │            Écrans / Widgets UI               │  │
│  │  ┌─────────────┐  ┌──────────────────────┐  │  │
│  │  │ Présentateur│  │ Audience             │  │  │
│  │  │ - Home      │  │ - Join Session       │  │  │
│  │  │ - Create    │  │ - Waiting Room       │  │  │
│  │  │ - Edit      │  │ - Slide Viewer       │  │  │
│  │  │ - Dashboard │  │ - Leaderboard        │  │  │
│  │  └─────────────┘  └──────────────────────┘  │  │
│  └──────────────────────────────────────────────┘  │
│              ↓ État Management (GetX)              │
│  ┌──────────────────────────────────────────────┐  │
│  │            Controllers / States              │  │
│  │  - AuthController   (GetxController)        │  │
│  │  - SessionController                        │  │
│  │  - ThemeController                          │  │
│  └──────────────────────────────────────────────┘  │
│              ↓ Logique Métier                      │
│  ┌──────────────────────────────────────────────┐  │
│  │              Services Layer                  │  │
│  │  ┌─────────────────────────────────────────┐ │  │
│  │  │ AuthService      │ FirestoreService    │ │  │
│  │  │ - login()        │ - getSession()      │ │  │
│  │  │ - logout()       │ - saveResponse()    │ │  │
│  │  │ - register()     │ - getParticipants() │ │  │
│  │  └─────────────────────────────────────────┘ │  │
│  │  ┌─────────────────────────────────────────┐ │  │
│  │  │ ResultsService                          │ │  │
│  │  │ - calculateScore()                      │ │  │
│  │  │ - updateLeaderboard()                   │ │  │
│  │  └─────────────────────────────────────────┘ │  │
│  └──────────────────────────────────────────────┘  │
│                      ↓ Models                      │
│  ┌──────────────────────────────────────────────┐  │
│  │          Data Models (Serialization)        │  │
│  │  - Session   (toMap/fromMap)               │  │
│  │  - Slide     (toMap/fromMap)               │  │
│  │  - Response  (toMap/fromMap)               │  │
│  │  - User      (toMap/fromMap)               │  │
│  └──────────────────────────────────────────────┘  │
│                      ↓                             │
│  ┌──────────────────────────────────────────────┐  │
│  │       Firebase (Firestore + Auth)           │  │
│  │  - Cloud Firestore Database                 │  │
│  │  - Firebase Authentication                  │  │
│  └──────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────┘
```

---

## 📁 Structure Détaillée des Dossiers

### `lib/main.dart` - Point d'Entrée
```dart
// Initialisation de Firebase
// Setup des services globaux (GetX)
// Configuration du thème
// Navigation routing
```

---

### `lib/models/` - Modèles de Données

#### `session.dart`
```dart
class Session {
  String id;           // UUID unique
  String code;         // Code 6 chiffres pour rejoindre
  String title;        // Titre de la présentation
  List<Slide> slides;  // Tous les slides
  // ... autres champs
  
  // Méthodes importantes:
  toMap()              // → Firestore
  fromMap()            // ← Firestore
  copyWith()           // Immutabilité
}
```


#### `slide.dart`
```dart
class Slide {
  String id;           // UUID unique
  String type;         // 'poll', 'wordcloud', 'quiz', 'open'
  String question;     // Question posée
  List<String>? options;       // Pour poll/quiz
  String? correctAnswer;       // Pour quiz
}
```

#### `res.dart` (Response)
```dart
class Res {
  String slideId;      // Référence au slide
  String userId;       // Participant qui a répondu
  dynamic answer;      // La réponse (String, int, List, etc)
  bool? isCorrect;     // Si c'est la bonne réponse
  int scoreAwarded;    // Points attribués
}
```

#### Structure par Rôle:

```
screens/
├── auth/
│   ├── login_screen.dart          # Connexion/Inscription
│   └── splash_screen.dart         # Écran de démarrage (optionnel)
│
├── presenter/
│   ├── home_screen.dart           # Accueil - Liste des sessions
│   ├── create_session_screen.dart # Créer une nouvelle session
│   ├── edit_slides_screen.dart    # Modifier les slides
│   ├── add_question_screen.dart   # Ajouter une question
│   └── presenter_dashboard_screen.dart  # Dashboard en direct
│
├── audience/
│   ├── join_session_screen.dart   # Rejoindre via code/QR
│   ├── waiting_room_screen.dart   # Salle d'attente
│   ├── slide_viewer_screen.dart   # Affichage des questions
│   └── results_screen.dart        # Affichage des résultats
│
└── shared/
    └── leaderboard_screen.dart    # Classement (partagé)
```



