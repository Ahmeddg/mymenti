# Modèle de Données Firebase Firestore - MyMenti

Ce document détaille la structure de la base de données Cloud Firestore utilisée par l'application MyMenti.

## Vue d'ensemble (Diagramme)

Checkout  digram.png

## Collections

### 1. `sessions` (Collection parente)
Cette collection contient toutes les sessions de présentation créées par les présentateurs.

| Champ | Type | Description |
| :--- | :--- | :--- |
| `code` | String | Un code unique de 6 chiffres permettant aux participants de rejoindre. |
| `createdBy` | String | L'UID Firebase Auth du créateur de la session. |
| `createdAt` | Timestamp | Date et heure de création (FieldValue.serverTimestamp()). |
| `status` | String | État de la session : `waiting`, `active`, ou `ended`. |
| `currentSlideIndex` | Number | L'index de la slide actuellement affichée. |
| `currentSlideStartedAt` | Timestamp | Moment où la slide actuelle a commencé (utilisé pour le calcul des scores). |
| `title` | String | Le titre de la présentation. |
| `showLeaderboard` | Boolean | Indique si le classement doit être affiché à l'audience. |
| `slides` | Array<Map> | Liste des slides. Chaque slide est un objet (voir structure Slide ci-dessous). |

#### Structure d'un objet `Slide` (dans l'array `slides`)
| Champ | Type | Description |
| :--- | :--- | :--- |
| `id` | String | ID unique de la slide. |
| `type` | String | Type de slide : `poll`, `wordcloud`, `quiz`, `open`. |
| `question` | String | La question posée. |
| `options` | Array<String> | (Optionnel) Liste des choix pour les polls ou quiz. |
| `correctAnswer` | String | (Optionnel) La bonne réponse pour les quiz. |

---

### 2. `sessions/{sessionId}/participants` (Sous-collection)
Stocke les informations sur les utilisateurs ayant rejoint une session spécifique.

| Champ | Type | Description |
| :--- | :--- | :--- |
| `name` | String | Le pseudonyme choisi par le participant. |
| `joinedAt` | Timestamp | Date et heure d'arrivée dans la session. |
| `score` | Number | Score total accumulé pendant la session. |
| `totalResponses` | Number | Nombre total de questions répondues. |
| `lastScore` | Number | Score obtenu lors de la dernière réponse. |
| `lastAnsweredAt` | Timestamp | Moment de la dernière réponse envoyée. |

---

### 3. `sessions/{sessionId}/responses` (Sous-collection)
Stocke chaque réponse individuelle envoyée par les participants.

| Champ | Type | Description |
| :--- | :--- | :--- |
| `slideId` | String | L'ID de la slide à laquelle cette réponse appartient. |
| `userId` | String | L'UID du participant. |
| `userName` | String | Le nom du participant au moment de la réponse. |
| `answer` | Dynamic | La réponse fournie (String, ou Array de String). |
| `timestamp` | Timestamp | Moment de l'envoi de la réponse. |
| `isCorrect` | Boolean | (Optionnel) Pour les quiz, indique si la réponse était juste. |
| `scoreAwarded` | Number | Le nombre de points attribués pour cette réponse. |

## Règles de Sécurité Firestore 
Les règles de sécurité actuelles (`firestore.rules`) doivent permettre :
1. **Sessions** : Lecture par tous, création/modification par le propriétaire.
2. **Participants** : Lecture par le propriétaire de la session, création/modification par l'utilisateur connecté.
3. **Responses** : Lecture par le propriétaire de la session, création par l'utilisateur connecté.
