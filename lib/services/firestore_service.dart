import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../models/res.dart';
import '../models/session.dart';
import '../models/slide.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  String? get currentUserId => FirebaseAuth.instance.currentUser?.uid;

  String _generateCode() {
    return (100000 + Random().nextInt(900000)).toString();
  }

  Future<String?> createSession(String userId, String title) async {
    try {
      final sessionId = _uuid.v4();
      final code = _generateCode();

      await _db.collection('sessions').doc(sessionId).set({
        'code': code,
        'createdBy': userId,
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'waiting',
        'currentSlideIndex': 0,
        'currentSlideStartedAt': null,
        'title': title,
        'slides': [],
      });

      return sessionId;
    } catch (e) {
      print('Error creating session: $e');
      rethrow;
    }
  }

  Future<Session?> getSessionById(String sessionId) async {
    try {
      final doc = await _db.collection('sessions').doc(sessionId).get();
      if (doc.exists) {
        return Session.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error getting session: $e');
      rethrow;
    }
  }

  Future<Session?> getSessionByCode(String code) async {
    try {
      final snapshot = await _db
          .collection('sessions')
          .where('code', isEqualTo: code)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        return Session.fromMap(doc.id, doc.data());
      }
      return null;
    } catch (e) {
      print('Error getting session by code: $e');
      rethrow;
    }
  }

  Future<void> joinSession(String sessionId, String userName, String userId) async {
    try {
      await _db
          .collection('sessions')
          .doc(sessionId)
          .collection('participants')
          .doc(userId)
          .set({
        'name': userName,
        'joinedAt': FieldValue.serverTimestamp(),
        'score': 0,
        'totalResponses': 0,
        'lastScore': 0,
        'lastAnsweredAt': null,
      }, SetOptions(merge: true));
    } catch (e) {
      print('Error joining session: $e');
    }
  }

  Stream<List<String>> streamParticipants(String sessionId) {
    return _db
        .collection('sessions')
        .doc(sessionId)
        .collection('participants')
        .snapshots()
        .map((snapshot) {
      final docs = [...snapshot.docs];
      docs.sort((a, b) {
        final aJoined = a.data()['joinedAt'] as Timestamp?;
        final bJoined = b.data()['joinedAt'] as Timestamp?;
        final aMillis = aJoined?.millisecondsSinceEpoch ?? 0;
        final bMillis = bJoined?.millisecondsSinceEpoch ?? 0;
        return bMillis.compareTo(aMillis);
      });
      return docs.map((doc) => doc.data()['name'] as String).toList();
    });
  }

  Stream<List<Map<String, dynamic>>> streamLeaderboard(String sessionId) {
    return _db
        .collection('sessions')
        .doc(sessionId)
        .collection('participants')
        .snapshots()
        .map((snapshot) {
      final leaderboard = snapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data(),
              })
          .toList();

      leaderboard.sort((a, b) {
        final scoreCompare = ((b['score'] ?? 0) as int).compareTo((a['score'] ?? 0) as int);
        if (scoreCompare != 0) {
          return scoreCompare;
        }

        final aAnswered = a['lastAnsweredAt'] as Timestamp?;
        final bAnswered = b['lastAnsweredAt'] as Timestamp?;
        final aMillis = aAnswered?.millisecondsSinceEpoch ?? 0;
        final bMillis = bAnswered?.millisecondsSinceEpoch ?? 0;
        return aMillis.compareTo(bMillis);
      });

      return leaderboard;
    });
  }

  Future<void> addSlide(String sessionId, Map<String, dynamic> slide) async {
    try {
      await _db.collection('sessions').doc(sessionId).update({
        'slides': FieldValue.arrayUnion([slide])
      });
    } catch (e) {
      print('Error adding slide: $e');
      rethrow;
    }
  }

  Future<void> updateSlide(
    String sessionId,
    int slideIndex,
    Map<String, dynamic> updatedSlide,
  ) async {
    try {
      final session = await getSessionById(sessionId);
      if (session != null) {
        final slides = session.slides;
        if (slideIndex >= 0 && slideIndex < slides.length) {
          slides[slideIndex] = Slide.fromMap(updatedSlide);
          await _db.collection('sessions').doc(sessionId).update({
            'slides': slides.map((s) => s.toMap()).toList(),
          });
        }
      }
    } catch (e) {
      print('Error updating slide: $e');
      rethrow;
    }
  }

  Future<void> deleteSlide(String sessionId, int slideIndex) async {
    try {
      final session = await getSessionById(sessionId);
      if (session != null) {
        final slides = session.slides;
        if (slideIndex >= 0 && slideIndex < slides.length) {
          slides.removeAt(slideIndex);
          await _db.collection('sessions').doc(sessionId).update({
            'slides': slides.map((s) => s.toMap()).toList(),
          });
        }
      }
    } catch (e) {
      print('Error deleting slide: $e');
      rethrow;
    }
  }

  Future<void> updateLeaderboardVisibility(String sessionId, bool visible) async {
    await _db.collection('sessions').doc(sessionId).update({
      'showLeaderboard': visible,
    });
  }

  Future<void> updateSessionStatus(String sessionId, String status) async {
    try {
      await _db.collection('sessions').doc(sessionId).update({
        'status': status,
        'currentSlideIndex': 0,
        'currentSlideStartedAt': status == 'active' ? FieldValue.serverTimestamp() : null,
      });
    } catch (e) {
      print('Error updating session status: $e');
      rethrow;
    }
  }

  Future<void> resetSession(String sessionId) async {
    try {
      final responsesSnapshot =
          await _db.collection('sessions').doc(sessionId).collection('responses').get();
      for (final doc in responsesSnapshot.docs) {
        await doc.reference.delete();
      }

      final participantsSnapshot =
          await _db.collection('sessions').doc(sessionId).collection('participants').get();
      for (final doc in participantsSnapshot.docs) {
        await doc.reference.delete();
      }

      await _db.collection('sessions').doc(sessionId).update({
        'status': 'waiting',
        'currentSlideIndex': 0,
        'currentSlideStartedAt': null,
      });
    } catch (e) {
      print('Error resetting session: $e');
      rethrow;
    }
  }

  Future<void> navigateToSlide(String sessionId, int slideIndex) async {
    try {
      await _db.collection('sessions').doc(sessionId).update({
        'currentSlideIndex': slideIndex,
        'currentSlideStartedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error navigating to slide: $e');
      rethrow;
    }
  }

  int _calculateScore({
    required DateTime? slideStartedAt,
    required String slideType,
    required bool? isCorrect,
  }) {
    if (slideType == 'quiz' && isCorrect == false) {
      return 0;
    }

    if (slideStartedAt == null) {
      return slideType == 'quiz' ? 600 : 250;
    }

    final elapsedMs = DateTime.now().difference(slideStartedAt).inMilliseconds.clamp(0, 60000);

    if (slideType == 'quiz') {
      const maxScore = 1000;
      const minScore = 200;
      final score = maxScore - ((elapsedMs / 1000) * 35).round();
      return score.clamp(minScore, maxScore);
    }

    const maxScore = 500;
    const minScore = 100;
    final score = maxScore - ((elapsedMs / 1000) * 18).round();
    return score.clamp(minScore, maxScore);
  }

  Future<int> submitResponse({
    required String sessionId,
    required String slideId,
    required String userId,
    required String userName,
    required dynamic answer,
    required String slideType,
    bool? isCorrect,
  }) async {
    try {
      final sessionDoc = await _db.collection('sessions').doc(sessionId).get();
      final sessionData = sessionDoc.data();
      final currentSlideStartedAt = sessionData?['currentSlideStartedAt'];
      final slideStartedAt = currentSlideStartedAt is Timestamp
          ? currentSlideStartedAt.toDate()
          : null;

      final scoreAwarded = _calculateScore(
        slideStartedAt: slideStartedAt,
        slideType: slideType,
        isCorrect: isCorrect,
      );

      await _db.collection('sessions').doc(sessionId).collection('responses').add({
        'slideId': slideId,
        'userId': userId,
        'userName': userName,
        'answer': answer,
        'timestamp': FieldValue.serverTimestamp(),
        'isCorrect': isCorrect,
        'scoreAwarded': scoreAwarded,
      });

      final participantRef =
          _db.collection('sessions').doc(sessionId).collection('participants').doc(userId);

      await participantRef.set({
        'name': userName,
        'score': FieldValue.increment(scoreAwarded),
        'totalResponses': FieldValue.increment(1),
        'lastScore': scoreAwarded,
        'lastAnsweredAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return scoreAwarded;
    } catch (e) {
      print('Error submitting response: $e');
      rethrow;
    }
  }

  Future<bool> hasResponded(String sessionId, String slideId, String userId) async {
    try {
      final snapshot = await _db
          .collection('sessions')
          .doc(sessionId)
          .collection('responses')
          .where('slideId', isEqualTo: slideId)
          .where('userId', isEqualTo: userId)
          .limit(1)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error checking response: $e');
      return false;
    }
  }

  Stream<Session?> streamSession(String sessionId) {
    return _db.collection('sessions').doc(sessionId).snapshots().map((doc) {
      if (doc.exists) {
        return Session.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }
      return null;
    });
  }

  Stream<List<Res>> streamResponses(String sessionId, String slideId) {
    return _db
        .collection('sessions')
        .doc(sessionId)
        .collection('responses')
        .where('slideId', isEqualTo: slideId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => Res.fromMap(doc.id, doc.data())).toList();
    });
  }

  Future<List<Session>> getUserSessions(String userId) async {
    try {
      final snapshot = await _db
          .collection('sessions')
          .where('createdBy', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(3)
          .get();

      return snapshot.docs
          .map((doc) => Session.fromMap(doc.id, doc.data()))
          .toList();
    } catch (e) {
      print('Error getting user sessions: $e');
      rethrow;
    }
  }

  Future<void> updateSessionTitle(String sessionId, String newTitle) async {
    try {
      await _db.collection('sessions').doc(sessionId).update({'title': newTitle});
    } catch (e) {
      print('Error updating session title: $e');
      rethrow;
    }
  }

  Future<void> deleteSession(String sessionId) async {
    try {
      final responsesSnapshot =
          await _db.collection('sessions').doc(sessionId).collection('responses').get();

      for (final doc in responsesSnapshot.docs) {
        await doc.reference.delete();
      }

      final participantsSnapshot =
          await _db.collection('sessions').doc(sessionId).collection('participants').get();

      for (final doc in participantsSnapshot.docs) {
        await doc.reference.delete();
      }

      await _db.collection('sessions').doc(sessionId).delete();
    } catch (e) {
      print('Error deleting session: $e');
      rethrow;
    }
  }

  Future<void> updateSlidesOrder(String sessionId, List<Slide> slides) async {
    await _db.collection('sessions').doc(sessionId).update({
      'slides': slides.map((s) => s.toMap()).toList(),
    });
  }
}
