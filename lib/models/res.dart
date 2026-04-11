import 'package:cloud_firestore/cloud_firestore.dart';

class Res {
  final String id;
  final String slideId;
  final String userId;
  final String userName;
  final dynamic answer;
  final DateTime timestamp;
  final bool? isCorrect;
  final int scoreAwarded;

  Res({
    required this.id,
    required this.slideId,
    required this.userId,
    required this.userName,
    required this.answer,
    required this.timestamp,
    this.isCorrect,
    this.scoreAwarded = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'slideId': slideId,
      'userId': userId,
      'userName': userName,
      'answer': answer,
      'timestamp': timestamp,
      'isCorrect': isCorrect,
      'scoreAwarded': scoreAwarded,
    };
  }

  factory Res.fromMap(String id, Map<String, dynamic> map) {
    return Res(
      id: id,
      slideId: map['slideId'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? 'Anonymous',
      answer: map['answer'],
      timestamp: map['timestamp'] is Timestamp
          ? (map['timestamp'] as Timestamp).toDate()
          : DateTime.now(),
      isCorrect: map['isCorrect'],
      scoreAwarded: map['scoreAwarded'] ?? 0,
    );
  }

  Res copyWith({
    String? id,
    String? slideId,
    String? userId,
    String? userName,
    dynamic answer,
    DateTime? timestamp,
    bool? isCorrect,
    int? scoreAwarded,
  }) {
    return Res(
      id: id ?? this.id,
      slideId: slideId ?? this.slideId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      answer: answer ?? this.answer,
      timestamp: timestamp ?? this.timestamp,
      isCorrect: isCorrect ?? this.isCorrect,
      scoreAwarded: scoreAwarded ?? this.scoreAwarded,
    );
  }
}
