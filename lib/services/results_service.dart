import 'package:cloud_firestore/cloud_firestore.dart';

class ResultsService {
  /// Aggregate poll results into a map of option -> count
  Map<String, int> aggregatePollResults(List<QueryDocumentSnapshot> responses) {
    final Map<String, int> results = {};

    for (final response in responses) {
      final String answer = response['answer'];
      results[answer] = (results[answer] ?? 0) + 1;
    }

    return results;
  }

  /// Aggregate word cloud results into a list of words
  List<String> aggregateWordCloudResults(List<QueryDocumentSnapshot> responses) {
    return responses
        .map((r) => r['answer'] as String)
        .where((word) => word.isNotEmpty)
        .toList();
  }

  /// Aggregate quiz results into correct/incorrect counts
  Map<String, int> aggregateQuizResults(List<QueryDocumentSnapshot> responses) {
    int correct = 0;
    int incorrect = 0;

    for (var response in responses) {
      if (response['isCorrect'] == true) {
        correct++;
      } else {
        incorrect++;
      }
    }

    return {'correct': correct, 'incorrect': incorrect};
  }

  /// Get most common answer
  String? getMostCommonAnswer(Map<String, int> results) {
    if (results.isEmpty) return null;
    return results.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }

  /// Calculate percentage for a specific answer
  double getPercentage(String answer, Map<String, int> results) {
    final int total = results.values.fold(0, (prev, val) => prev + val);
    if (total == 0) return 0;
    return ((results[answer] ?? 0) / total * 100);
  }
}
