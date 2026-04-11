import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/firestore_service.dart';
import 'animated_button.dart';
import 'animated_card.dart';

class QuizQuestion extends StatefulWidget {
  final String sessionId;
  final dynamic slide;
  final String userName;
  final String userId;

  const QuizQuestion({
    super.key,
    required this.sessionId,
    required this.slide,
    required this.userName,
    required this.userId,
  });

  @override
  State<QuizQuestion> createState() => _QuizQuestionState();
}

class _QuizQuestionState extends State<QuizQuestion> {
  String? _selectedOption;
  bool _hasSubmitted = false;
  bool? _isCorrect;
  int? _scoreAwarded;

  @override
  void initState() {
    super.initState();
    _checkIfResponded();
  }

  Future<void> _checkIfResponded() async {
      final firestoreService = Get.find<FirestoreService>();
    final hasResponded = await firestoreService.hasResponded(
      widget.sessionId,
      widget.slide['id'],
      widget.userId,
    );
    if (mounted) {
      setState(() => _hasSubmitted = hasResponded);
    }
  }

  Future<void> _submitAnswer(String answer) async {
    if (_hasSubmitted) return;

    final correctAnswer = widget.slide['correctAnswer'] ?? '';
    final isCorrect = answer == correctAnswer;

    try {
      final firestoreService = Get.find<FirestoreService>();
      final scoreAwarded = await firestoreService.submitResponse(
        sessionId: widget.sessionId,
        slideId: widget.slide['id'],
        userId: widget.userId,
        userName: widget.userName,
        answer: answer,
        slideType: widget.slide['type'] ?? 'quiz',
        isCorrect: isCorrect,
      );

      if (mounted) {
        setState(() {
          _selectedOption = answer;
          _isCorrect = isCorrect;
          _hasSubmitted = true;
          _scoreAwarded = scoreAwarded;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error submitting answer: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> options =
        List<String>.from(widget.slide['options'] ?? []);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.slide['question'],
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 32),
        if (!_hasSubmitted)
          ...options.map((option) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            child: SizedBox(
              width: double.infinity,
              child: AnimatedButton(
                label: option,
                isEnabled: !_hasSubmitted,
                isSelected: _selectedOption == option,
                onPressed: () => _submitAnswer(option),
                backgroundColor: Colors.blue.shade100,
                selectedColor: Colors.blue.shade600,
              ),
            ),
          ))
        else
          AnimatedCard(
            backgroundColor: _isCorrect! ? Colors.green.shade50 : Colors.red.shade50,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      _isCorrect!
                          ? Icons.check_circle
                          : Icons.cancel,
                      color: _isCorrect!
                          ? Colors.green.shade400
                          : Colors.red.shade400,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _isCorrect! ? 'Correct!' : 'Incorrect',
                      style: TextStyle(
                        color: _isCorrect!
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Your answer: $_selectedOption',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Correct answer: ${widget.slide['correctAnswer']}',
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 8),
                Text(
                  _isCorrect == true
                      ? '+$_scoreAwarded points for a fast correct answer'
                      : '0 points for this question',
                  style: TextStyle(
                    color: _isCorrect == true
                        ? Colors.green.shade800
                        : Colors.red.shade700,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
