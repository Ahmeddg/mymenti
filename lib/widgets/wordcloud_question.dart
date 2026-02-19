import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';

class WordcloudQuestion extends StatefulWidget {
  final String sessionId;
  final dynamic slide;
  final String userName;
  final String userId;

  const WordcloudQuestion({
    super.key,
    required this.sessionId,
    required this.slide,
    required this.userName,
    required this.userId,
  });

  @override
  State<WordcloudQuestion> createState() => _WordcloudQuestionState();
}

class _WordcloudQuestionState extends State<WordcloudQuestion> {
  final _answerController = TextEditingController();
  bool _hasSubmitted = false;
  String? _submittedWord;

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
    final firestoreService = context.read<FirestoreService>();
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
      final firestoreService = context.read<FirestoreService>();
      await firestoreService.submitResponse(
        sessionId: widget.sessionId,
        slideId: widget.slide['id'],
        userId: widget.userId,
        userName: widget.userName,
        answer: _answerController.text.trim(),
      );

      if (mounted) {
        setState(() {
          _submittedWord = _answerController.text.trim();
          _hasSubmitted = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error submitting word: $e')),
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
                  labelText: 'Your word',
                  hintText: 'Enter one word',
                  border: const OutlineInputBorder(),
                  suffixIcon: const Icon(Icons.edit),
                ),
                maxLines: 1,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitAnswer,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Submit Word'),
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
                        'Word submitted',
                        style: TextStyle(
                          color: Colors.green.shade700,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Chip(
                    label: Text(_submittedWord ?? ''),
                    backgroundColor: Colors.blue.shade100,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
