import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/firestore_service.dart';
import 'animated_card.dart';
import 'vibrant_elements.dart';

class WordCloudQuestion extends StatefulWidget {
  final String sessionId;
  final dynamic slide;
  final String userName;
  final String userId;

  const WordCloudQuestion({
    super.key,
    required this.sessionId,
    required this.slide,
    required this.userName,
    required this.userId,
  });

  @override
  State<WordCloudQuestion> createState() => _WordCloudQuestionState();
}

class _WordCloudQuestionState extends State<WordCloudQuestion> {
  final _answerController = TextEditingController();
  bool _hasSubmitted = false;
  String? _submittedAnswer;
  int? _scoreAwarded;

  @override
  void initState() {
    super.initState();
    _checkIfResponded();
  }

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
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

  Future<void> _submitAnswer() async {
    final answer = _answerController.text.trim();
    if (answer.isEmpty || _hasSubmitted) {
      return;
    }

    try {
      final firestoreService = Get.find<FirestoreService>();
      final scoreAwarded = await firestoreService.submitResponse(
        sessionId: widget.sessionId,
        slideId: widget.slide['id'],
        userId: widget.userId,
        userName: widget.userName,
        answer: answer,
        slideType: widget.slide['type'] ?? 'wordcloud',
      );

      if (mounted) {
        setState(() {
          _submittedAnswer = answer;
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.slide['question'],
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 12),
        Text(
          'Share one short word or phrase.',
          style: TextStyle(
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 28),
        if (!_hasSubmitted)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _answerController,
                maxLength: 28,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submitAnswer(),
                decoration: InputDecoration(
                  labelText: 'Your word',
                  hintText: 'Example: Innovation',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: const BorderSide(
                      color: Color(0xFFFF8A00),
                      width: 2,
                    ),
                  ),
                  suffixIcon: const Icon(Icons.cloud_outlined),
                ),
              ),
              const SizedBox(height: 16),
              GradientButton(
                onPressed: _submitAnswer,
                text: 'ADD TO CLOUD',
              ),
            ],
          )
        else
          AnimatedCard(
            backgroundColor: Colors.orange.shade50,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.cloud_done_outlined,
                        color: Colors.orange.shade700),
                    const SizedBox(width: 12),
                    Text(
                      'Added to the cloud',
                      style: TextStyle(
                        color: Colors.orange.shade800,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      label: Text(_submittedAnswer ?? ''),
                      backgroundColor: Colors.orange.shade100,
                    ),
                  ],
                ),
                if (_scoreAwarded != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    '+$_scoreAwarded points for speed',
                    style: TextStyle(
                      color: Colors.orange.shade900,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
