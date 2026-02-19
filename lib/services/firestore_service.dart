import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import 'dart:math';
import '../models/session.dart';
import '../models/slide.dart';
import '../models/response.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  // Get current user ID
  String? get currentUserId {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  // Generate random 6-digit code
  String _generateCode() {
    return (100000 + Random().nextInt(900000)).toString();
  }

  // Create session
  Future<String?> createSession(String userId, String title) async {
    try {
      String sessionId = _uuid.v4();
      String code = _generateCode();

      await _db.collection('sessions').doc(sessionId).set({
        'code': code,
        'createdBy': userId,
        'createdAt': FieldValue.serverTimestamp(),
        'status': 'waiting',
        'currentSlideIndex': 0,
        'title': title,
        'slides': [],
      });

      return sessionId;
    } catch (e) {
      print('Error creating session: $e');
      rethrow;
    }
  }

  // Get session by ID
  Future<Session?> getSessionById(String sessionId) async {
    try {
      DocumentSnapshot doc =
          await _db.collection('sessions').doc(sessionId).get();

      if (doc.exists) {
        return Session.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error getting session: $e');
      rethrow;
    }
  }

  // Get session by code
  Future<Session?> getSessionByCode(String code) async {
    try {
      QuerySnapshot snapshot = await _db
          .collection('sessions')
          .where('code', isEqualTo: code)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        DocumentSnapshot doc = snapshot.docs.first;
        return Session.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error getting session by code: $e');
      rethrow;
    }
  }

  // Add slide to session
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

  // Update slide in session
  Future<void> updateSlide(String sessionId, int slideIndex, Map<String, dynamic> updatedSlide) async {
    try {
      Session? session = await getSessionById(sessionId);
      if (session != null) {
        List<Slide> slides = session.slides;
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

  // Delete slide from session
  Future<void> deleteSlide(String sessionId, int slideIndex) async {
    try {
      Session? session = await getSessionById(sessionId);
      if (session != null) {
        List<Slide> slides = session.slides;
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

  // Update session status
  Future<void> updateSessionStatus(String sessionId, String status) async {
    try {
      await _db.collection('sessions').doc(sessionId).update({
        'status': status
      });
    } catch (e) {
      print('Error updating session status: $e');
      rethrow;
    }
  }

  // Navigate to slide
  Future<void> navigateToSlide(String sessionId, int slideIndex) async {
    try {
      await _db.collection('sessions').doc(sessionId).update({
        'currentSlideIndex': slideIndex
      });
    } catch (e) {
      print('Error navigating to slide: $e');
      rethrow;
    }
  }

  // Submit response
  Future<void> submitResponse({
    required String sessionId,
    required String slideId,
    required String userId,
    required String userName,
    required dynamic answer,
    bool? isCorrect,
  }) async {
    try {
      await _db
          .collection('sessions')
          .doc(sessionId)
          .collection('responses')
          .add({
        'slideId': slideId,
        'userId': userId,
        'userName': userName,
        'answer': answer,
        'timestamp': FieldValue.serverTimestamp(),
        'isCorrect': isCorrect,
      });
    } catch (e) {
      print('Error submitting response: $e');
      rethrow;
    }
  }

  // Check if user already responded to slide
  Future<bool> hasResponded(
      String sessionId, String slideId, String userId) async {
    try {
      QuerySnapshot snapshot = await _db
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

  // Stream session
  Stream<Session?> streamSession(String sessionId) {
    return _db.collection('sessions').doc(sessionId).snapshots().map((doc) {
      if (doc.exists) {
        return Session.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }
      return null;
    });
  }

  // Stream responses for a slide
  Stream<List<Response>> streamResponses(String sessionId, String slideId) {
    return _db
        .collection('sessions')
        .doc(sessionId)
        .collection('responses')
        .where('slideId', isEqualTo: slideId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Response.fromMap(doc.id, doc.data()))
          .toList();
    });
  }

  // Get all sessions created by user
  Future<List<Session>> getUserSessions(String userId) async {
    try {
      QuerySnapshot snapshot = await _db
          .collection('sessions')
          .where('createdBy', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => Session.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting user sessions: $e');
      rethrow;
    }
  }

  // Delete session
  Future<void> deleteSession(String sessionId) async {
    try {
      // Delete all responses first
      QuerySnapshot responsesSnapshot = await _db
          .collection('sessions')
          .doc(sessionId)
          .collection('responses')
          .get();

      for (DocumentSnapshot doc in responsesSnapshot.docs) {
        await doc.reference.delete();
      }

      // Delete session
      await _db.collection('sessions').doc(sessionId).delete();
    } catch (e) {
      print('Error deleting session: $e');
      rethrow;
    }
  }
}
