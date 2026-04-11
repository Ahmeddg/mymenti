import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/firestore_service.dart';

class OpenQuestion extends StatefulWidget {
  final String sessionId;
  final dynamic slide;
  final String userName;
  final String userId;

  const OpenQuestion({
    super.key,
    required this.sessionId,
    required this.slide,
    required this.userName,
    required this.userId,
  });

  @override
  State<OpenQuestion> createState() => _OpenQuestionState();
}

class _OpenQuestionState extends State<OpenQuestion> {
  final _answerController = TextEditingController();
  bool _hasSubmitted = false;
  String? _submittedAnswer;
  int? _scoreAwarded;

  @override
  void dispose() {
    _answerController.dispose();
    super.dispose();
  }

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

  Future<void> _submitAnswer() async {
    if (_answerController.text.trim().isEmpty || _hasSubmitted) return;

    try {
      final firestoreService = Get.find<FirestoreService>();
      final scoreAwarded = await firestoreService.submitResponse(
        sessionId: widget.sessionId,
        slideId: widget.slide['id'],
        userId: widget.userId,
        userName: widget.userName,
        answer: _answerController.text.trim(),
        slideType: widget.slide['type'] ?? 'open',
      );

      if (mounted) {
        setState(() {
          _submittedAnswer = _answerController.text.trim();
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.slide['question'],
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 32),
        if (!_hasSubmitted)
          Column(
            children: [
              TextField(
                controller: _answerController,
                decoration: InputDecoration(
                  labelText: 'Your answer',
                  hintText: 'Type your response here',
                  border: const OutlineInputBorder(),
                  suffixIcon: const Icon(Icons.edit),
                ),
                maxLines: 4,
                minLines: 3,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitAnswer,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Submit Answer'),
                ),
              ),
            ],
          )
        else
          Card(
            color: Colors.green.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green.shade400,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Answer submitted',
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _submittedAnswer ?? '',
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  if (_scoreAwarded != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      '+$_scoreAwarded points for answering quickly',
                      style: TextStyle(
                        color: Colors.green.shade800,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
