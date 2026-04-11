import 'package:cloud_firestore/cloud_firestore.dart';
import 'slide.dart';

class Session {
  final String id;
  final String code;
  final String createdBy;
  final DateTime createdAt;
  final String status; // 'waiting', 'active', 'ended'
  final int currentSlideIndex;
  final DateTime? currentSlideStartedAt;
  final String title;
  final List<Slide> slides;
  final bool showLeaderboard;

  Session({
    required this.id,
    required this.code,
    required this.createdBy,
    required this.createdAt,
    required this.status,
    required this.currentSlideIndex,
    this.currentSlideStartedAt,
    required this.title,
    required this.slides,
    this.showLeaderboard = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'createdBy': createdBy,
      'createdAt': createdAt,
      'status': status,
      'currentSlideIndex': currentSlideIndex,
      'currentSlideStartedAt': currentSlideStartedAt,
      'title': title,
      'slides': slides.map((slide) => slide.toMap()).toList(),
      'showLeaderboard': showLeaderboard,
    };
  }

  factory Session.fromMap(String id, Map<String, dynamic> map) {
    List<Slide> slidesList = [];
    if (map['slides'] != null) {
      slidesList = (map['slides'] as List)
          .map((slideMap) => Slide.fromMap(slideMap as Map<String, dynamic>))
          .toList();
    }

    return Session(
      id: id,
      code: map['code'] ?? '',
      createdBy: map['createdBy'] ?? '',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      status: map['status'] ?? 'waiting',
      currentSlideIndex: map['currentSlideIndex'] ?? 0,
      currentSlideStartedAt: map['currentSlideStartedAt'] is Timestamp
          ? (map['currentSlideStartedAt'] as Timestamp).toDate()
          : null,
      title: map['title'] ?? '',
      slides: slidesList,
      showLeaderboard: map['showLeaderboard'] ?? false,
    );
  }

  Session copyWith({
    String? id,
    String? code,
    String? createdBy,
    DateTime? createdAt,
    String? status,
    int? currentSlideIndex,
    DateTime? currentSlideStartedAt,
    String? title,
    List<Slide>? slides,
    bool? showLeaderboard,
  }) {
    return Session(
      id: id ?? this.id,
      code: code ?? this.code,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      currentSlideIndex: currentSlideIndex ?? this.currentSlideIndex,
      currentSlideStartedAt: currentSlideStartedAt ?? this.currentSlideStartedAt,
      title: title ?? this.title,
      slides: slides ?? this.slides,
      showLeaderboard: showLeaderboard ?? this.showLeaderboard,
    );
  }
}
