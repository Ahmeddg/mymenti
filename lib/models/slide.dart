class Slide {
  final String id;
  final String type; // 'poll', 'wordcloud', 'quiz', 'open'
  final String question;
  final List<String>? options;
  final String? correctAnswer;

  Slide({
    required this.id,
    required this.type,
    required this.question,
    this.options,
    this.correctAnswer,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'question': question,
      'options': options,
      'correctAnswer': correctAnswer,
    };
  }

  factory Slide.fromMap(Map<String, dynamic> map) {
    return Slide(
      id: map['id'] ?? '',
      type: map['type'] ?? 'poll',
      question: map['question'] ?? '',
      options: map['options'] != null ? List<String>.from(map['options']) : null,
      correctAnswer: map['correctAnswer'],
    );
  }

  Slide copyWith({
    String? id,
    String? type,
    String? question,
    List<String>? options,
    String? correctAnswer,
  }) {
    return Slide(
      id: id ?? this.id,
      type: type ?? this.type,
      question: question ?? this.question,
      options: options ?? this.options,
      correctAnswer: correctAnswer ?? this.correctAnswer,
    );
  }
}
