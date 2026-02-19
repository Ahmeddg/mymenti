import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../services/firestore_service.dart';

class AddQuestionScreen extends StatefulWidget {
  final String sessionId;

  const AddQuestionScreen({super.key, required this.sessionId});

  @override
  State<AddQuestionScreen> createState() => _AddQuestionScreenState();
}

class _AddQuestionScreenState extends State<AddQuestionScreen> {
  final _questionController = TextEditingController();
  final _optionControllers = <TextEditingController>[];
  final _uuid = const Uuid();

  String _selectedType = 'poll'; // poll, quiz, wordcloud, open
  String? _correctAnswer;
  bool _isLoading = false;

  @override
  void dispose() {
    _questionController.dispose();
    for (var controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Initialize with 2 option fields for polls
    _addOptionField();
    _addOptionField();
  }

  void _addOptionField() {
    setState(() {
      _optionControllers.add(TextEditingController());
    });
  }

  void _removeOptionField(int index) {
    setState(() {
      _optionControllers[index].dispose();
      _optionControllers.removeAt(index);
    });
  }

  Future<void> _saveSlide() async {
    if (_questionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a question')),
      );
      return;
    }

    if (_selectedType != 'wordcloud' && _selectedType != 'open') {
      final options = _optionControllers
          .map((c) => c.text.trim())
          .where((o) => o.isNotEmpty)
          .toList();

      if (options.length < 2) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please add at least 2 options')),
        );
        return;
      }

      if (_selectedType == 'quiz' && _correctAnswer == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select the correct answer')),
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final firestoreService = context.read<FirestoreService>();
      
      final slide = {
        'id': _uuid.v4(),
        'type': _selectedType,
        'question': _questionController.text.trim(),
        'options': _selectedType != 'wordcloud' && _selectedType != 'open'
            ? _optionControllers
                .map((c) => c.text.trim())
                .where((o) => o.isNotEmpty)
                .toList()
            : null,
        'correctAnswer': _selectedType == 'quiz' ? _correctAnswer : null,
      };

      await firestoreService.addSlide(widget.sessionId, slide);

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving slide: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Question')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question Type Selector
            Text(
              'Question Type',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const <ButtonSegment<String>>[
                ButtonSegment<String>(
                  value: 'poll',
                  label: Text('Poll'),
                ),
                ButtonSegment<String>(
                  value: 'quiz',
                  label: Text('Quiz'),
                ),
                ButtonSegment<String>(
                  value: 'wordcloud',
                  label: Text('Word Cloud'),
                ),
                ButtonSegment<String>(
                  value: 'open',
                  label: Text('Open Text'),
                ),
              ],
              selected: <String>{_selectedType},
              onSelectionChanged: (Set<String> newSelection) {
                setState(() {
                  _selectedType = newSelection.first;
                  _correctAnswer = null;
                  if (_optionControllers.isEmpty &&
                      _selectedType != 'wordcloud' &&
                      _selectedType != 'open') {
                    _addOptionField();
                    _addOptionField();
                  }
                });
              },
            ),
            const SizedBox(height: 32),

            // Question Text
            Text(
              'Question',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _questionController,
              decoration: const InputDecoration(
                labelText: 'Enter your question',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            // Options (for poll and quiz)
            if (_selectedType == 'poll' || _selectedType == 'quiz')
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Options',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._optionControllers.asMap().entries.map((entry) {
                    int index = entry.key;
                    TextEditingController controller = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: controller,
                              decoration: InputDecoration(
                                labelText: 'Option ${index + 1}',
                                border: const OutlineInputBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (_selectedType == 'quiz')
                            Radio<String>(
                              value: controller.text,
                              groupValue: _correctAnswer,
                              onChanged: (value) {
                                setState(() => _correctAnswer = value);
                              },
                            ),
                          const SizedBox(width: 8),
                          if (_optionControllers.length > 2)
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _removeOptionField(index),
                            )
                          else
                            SizedBox(width: _optionControllers.length > 2 ? 40 : 0),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _addOptionField,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Option'),
                  ),
                  const SizedBox(height: 32),
                ],
              ),

            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveSlide,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : const Text('Save Question'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
