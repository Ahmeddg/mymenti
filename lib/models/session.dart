import 'package:cloud_firestore/cloud_firestore.dart';
import 'slide.dart';

class Session {
  final String id;
  final String code;
  final String createdBy;
  final DateTime createdAt;
  final String status; // 'waiting', 'active', 'ended'
  final int currentSlideIndex;
  final String title;
  final List<Slide> slides;

  Session({
    required this.id,
    required this.code,
    required this.createdBy,
    required this.createdAt,
    required this.status,
    required this.currentSlideIndex,
    required this.title,
    required this.slides,
  });

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'createdBy': createdBy,
      'createdAt': createdAt,
      'status': status,
      'currentSlideIndex': currentSlideIndex,
      'title': title,
      'slides': slides.map((slide) => slide.toMap()).toList(),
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
      title: map['title'] ?? '',
      slides: slidesList,
    );
  }

  Session copyWith({
    String? id,
    String? code,
    String? createdBy,
    DateTime? createdAt,
    String? status,
    int? currentSlideIndex,
    String? title,
    List<Slide>? slides,
  }) {
    return Session(
      id: id ?? this.id,
      code: code ?? this.code,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      currentSlideIndex: currentSlideIndex ?? this.currentSlideIndex,
      title: title ?? this.title,
      slides: slides ?? this.slides,
    );
  }
}
