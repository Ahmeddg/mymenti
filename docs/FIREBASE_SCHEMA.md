# 🔥 Firebase Schema - MyMenti

## Database Structure

```
Firestore Database
├── users/              # Presenters
├── sessions/           # Presentations
│   ├── participants/   # Audience members
│   └── responses/      # Responses
└── leaderboards/       # Real-time rankings
```

## Collection: `users`

| Field | Type | Description |
|-------|------|-------------|
| `uid` | `string` | Firebase Auth ID (PK) |
| `email` | `string` | Email address |
| `displayName` | `string` | Display name |
| `photoUrl` | `string` | Profile photo URL (optional) |
| `createdAt` | `timestamp` | Account creation date |
| `lastLoginAt` | `timestamp` | Last login |
| `sessionsCreated` | `integer` | Total sessions created |
| `totalParticipants` | `integer` | Total participants across sessions |


## Collection: `sessions`

| Field | Type | Description |
|-------|------|-------------|
| `id` | `string` | Session ID (UUID) |
| `code` | `string` | 6-digit access code (unique) |
| `title` | `string` | Presentation title |
| `description` | `string` | Session description |
| `createdBy` | `string` | Presenter UID (FK → users) |
| `createdAt` | `timestamp` | Creation date |
| `status` | `enum` | `waiting`, `active`, `ended` |
| `currentSlideIndex` | `integer` | Current slide index (0-based) |
| `currentSlideStartedAt` | `timestamp` | Current slide start time |
| `showLeaderboard` | `boolean` | Leaderboard visibility |
| `showScores` | `boolean` | Score visibility |
| `slides` | `array[Slide]` | Array of slide objects |
| `participantCount` | `integer` | Current participant count |
| `maxDuration` | `integer` | Max duration in minutes (optional) |

**Slide Object:**
| Field | Type | Description |
|-------|------|-------------|
| `id` | `string` | Slide ID |
| `type` | `enum` | `poll`, `wordcloud`, `quiz`, `open` |
| `question` | `string` | Question text |
| `options` | `array[string]` | Answer options |
| `correctAnswer` | `string` | Correct answer (for quiz) |
| `timeLimit` | `integer` | Time limit in seconds |
| `order` | `integer` | Slide position |


## Collection: `sessions/{sessionId}/participants`

| Field | Type | Description |
|-------|------|-------------|
| `id` | `string` | Participant ID |
| `sessionId` | `string` | Session reference (FK) |
| `name` | `string` | Participant name |
| `joinedAt` | `timestamp` | Join date/time |
| `lastActivityAt` | `timestamp` | Last activity |
| `totalScore` | `integer` | Cumulative score |
| `answeredQuestions` | `integer` | Questions answered |
| `isConnected` | `boolean` | Currently connected |



## Collection: `sessions/{sessionId}/responses`

| Field | Type | Description |
|-------|------|-------------|
| `id` | `string` | Response ID |
| `sessionId` | `string` | Session reference (FK) |
| `slideId` | `string` | Slide reference (FK) |
| `userId` | `string` | Participant ID |
| `userName` | `string` | Participant name (denormalized) |
| `answer` | `any` | Answer (string, number, or array) |
| `timestamp` | `timestamp` | Submission time |
| `responseTime` | `integer` | Response time in seconds |
| `isCorrect` | `boolean` | Is correct (for quiz) |
| `scoreAwarded` | `integer` | Points awarded |


## Collection: `leaderboards`

| Field | Type | Description |
|-------|------|-------------|
| `sessionId` | `string` | Session reference |
| `ranking` | `array[RankEntry]` | Ranked participants |
| `updatedAt` | `timestamp` | Last update |

**RankEntry Object:**
| Field | Type | Description |
|-------|------|-------------|
| `rank` | `integer` | Position (1-based) |
| `participantId` | `string` | Participant ID |
| `name` | `string` | Participant name |
| `totalScore` | `integer` | Total score |
| `answeredCount` | `integer` | Responses count |
| `correctCount` | `integer` | Correct responses |



---

## Security Rules

```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Sessions: Public read, authenticated create, owner update/delete
    match /sessions/{sessionId} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth.uid == resource.data.createdBy;
      
      // Subcollections: Public read/write
      match /participants/{participantId} {
        allow read, write: if true;
      }
      match /responses/{responseId} {
        allow read, write: if true;
      }
    }
    
    // Users: Self only
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
    
    // Leaderboards: Public read, Cloud Functions only
    match /leaderboards/{sessionId} {
      allow read: if true;
      allow write: if false;
    }
  }
}
```

---

## Key Queries

```dart
// Get presenter's sessions
FirebaseFirestore.instance
    .collection('sessions')
    .where('createdBy', isEqualTo: userId)
    .orderBy('createdAt', descending: true)
    .get();

// Find session by code
FirebaseFirestore.instance
    .collection('sessions')
    .where('code', isEqualTo: '123456')
    .limit(1)
    .get();

// Real-time leaderboard
FirebaseFirestore.instance
    .collection('leaderboards')
    .doc(sessionId)
    .snapshots();

// Connected participants count
FirebaseFirestore.instance
    .collection('sessions')
    .doc(sessionId)
    .collection('participants')
    .where('isConnected', isEqualTo: true)
    .snapshots();
```

---
