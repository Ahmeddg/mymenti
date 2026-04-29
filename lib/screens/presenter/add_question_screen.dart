import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../services/firestore_service.dart';
import '../../widgets/vibrant_elements.dart';

class AddQuestionScreen extends StatelessWidget {
  final String sessionId;
  final int? slideIndex;
  final dynamic slide;

  const AddQuestionScreen({
    super.key,
    required this.sessionId,
    this.slideIndex,
    this.slide,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          slideIndex != null ? 'Edit Question' : 'Add Question',
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF003D7A),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Get.back(),
        ),
      ),
      body: AddQuestionForm(
        sessionId: sessionId,
        slideIndex: slideIndex,
        slide: slide,
        onSave: () => Get.back(),
      ),
    );
  }
}

class AddQuestionForm extends StatefulWidget {
  final String sessionId;
  final int? slideIndex;
  final dynamic slide;
  final VoidCallback onSave;

  const AddQuestionForm({
    super.key,
    required this.sessionId,
    this.slideIndex,
    this.slide,
    required this.onSave,
  });

  @override
  State<AddQuestionForm> createState() => _AddQuestionFormState();
}

class _AddQuestionFormState extends State<AddQuestionForm> {
  final _questionController = TextEditingController();
  final _optionControllers = <TextEditingController>[];
  final _uuid = const Uuid();

  String _selectedType = 'poll';
  String? _correctAnswer;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    if (widget.slide == null) {
      _addOptionField();
      _addOptionField();
      return;
    }

    _questionController.text = widget.slide.question ?? '';
    _selectedType = widget.slide.type ?? 'poll';
    _correctAnswer = widget.slide.correctAnswer;

    if (widget.slide.options != null) {
      for (final option in widget.slide.options) {
        _optionControllers.add(TextEditingController(text: option));
      }
    } else if (_usesOptions(_selectedType)) {
      _addOptionField();
      _addOptionField();
    }
  }

  @override
  void dispose() {
    _questionController.dispose();
    for (final controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  bool _usesOptions(String type) => type == 'poll' || type == 'quiz';

  void _addOptionField() {
    setState(() {
      _optionControllers.add(TextEditingController());
    });
  }

  void _removeOptionField(int index) {
    setState(() {
      _optionControllers[index].dispose();
      _optionControllers.removeAt(index);
      final currentAnswers = _availableQuizAnswers;
      if (!currentAnswers.contains(_correctAnswer)) {
        _correctAnswer = null;
      }
    });
  }

  List<String> get _availableQuizAnswers => _optionControllers
      .map((controller) => controller.text.trim())
      .where((option) => option.isNotEmpty)
      .toList();

  Future<void> _saveSlide() async {
    final question = _questionController.text.trim();
    if (question.isEmpty) {
      Get.snackbar(
        'Validation',
        'Please enter a question',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (_usesOptions(_selectedType)) {
      final options = _availableQuizAnswers;
      if (options.length < 2) {
        Get.snackbar(
          'Validation',
          'Please add at least 2 options',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }

      if (_selectedType == 'quiz' && _correctAnswer == null) {
        Get.snackbar(
          'Validation',
          'Please choose the correct answer',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final firestoreService = Get.find<FirestoreService>();
      final slide = {
        'id': widget.slide?.id ?? _uuid.v4(),
        'type': _selectedType,
        'question': question,
        'options': _usesOptions(_selectedType) ? _availableQuizAnswers : null,
        'correctAnswer': _selectedType == 'quiz' ? _correctAnswer : null,
      };

      if (widget.slideIndex != null) {
        await firestoreService.updateSlide(
          widget.sessionId,
          widget.slideIndex!,
          slide,
        );
      } else {
        await firestoreService.addSlide(widget.sessionId, slide);
      }

      widget.onSave();
    } catch (e) {
      if (mounted) {
        Get.snackbar(
          'Error',
          'Error saving slide: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withValues(alpha: 0.1),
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
    final isEditing = widget.slideIndex != null;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = MediaQuery.of(context).size.width >= 1080;
    final horizontalPadding = isWide ? 28.0 : 16.0;
    final verticalPadding = isWide ? 28.0 : 20.0;

    return VibrantBackground(
      seed: 10,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1600),
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: verticalPadding,
            ),
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                          flex: 4,
                          child: _buildBuilderIntro(isDark, isEditing, isWide)),
                      const SizedBox(width: 32),
                      Expanded(
                          flex: 7,
                          child: _buildEditorCard(isDark, isEditing, isWide)),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBuilderIntro(isDark, isEditing, isWide),
                      const SizedBox(height: 24),
                      _buildEditorCard(isDark, isEditing, isWide),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildBuilderIntro(bool isDark, bool isEditing, bool isWide) {
    final padding = isWide ? 32.0 : 24.0;
    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isWide ? 16 : 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0077D4).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(isWide ? 20 : 16),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: isWide ? 32 : 24,
                  color: const Color(0xFF0077D4),
                ),
              ),
              if (!isWide) ...[
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    isEditing ? 'Refine' : 'Add New',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: isDark ? Colors.white : const Color(0xFF091E42),
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (isWide) ...[
            const SizedBox(height: 24),
            Text(
              isEditing ? 'Refine this slide' : 'Add something new',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                height: 1.1,
                color: isDark ? Colors.white : const Color(0xFF091E42),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'Keep your audience engaged with live interactions.',
            style: TextStyle(
              fontSize: isWide ? 16 : 14,
              height: 1.5,
              color: isDark ? Colors.grey.shade400 : const Color(0xFF44546F),
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildEditorCard(bool isDark, bool isEditing, bool isWide) {
    final availableAnswers = _availableQuizAnswers;
    final padding = isWide ? 32.0 : 24.0;

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Response Type', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          _buildTypeSelector(isDark),
          const SizedBox(height: 16),
          _buildSelectedTypeDescription(isDark),
          const SizedBox(height: 32),
          _buildInputField('Question', 'Type your message or question here...', _questionController, isDark, maxLines: 3),
          if (_usesOptions(_selectedType)) ...[
            const SizedBox(height: 32),
            _buildOptionsSection(isDark),
          ],
          if (_selectedType == 'quiz' && availableAnswers.isNotEmpty) ...[
            const SizedBox(height: 32),
            _buildAnswerKeySection(availableAnswers, isDark),
          ],
          const SizedBox(height: 48),
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : GradientButton(
                  onPressed: _saveSlide,
                  text: isEditing ? 'UPDATE SLIDE' : 'ADD TO PRESENTATION',
                ),
        ],
      ),
    );
  }

  Widget _buildSelectedTypeDescription(bool isDark) {
    String title = '';
    String subtitle = '';
    Color color = Colors.grey;
    IconData icon = Icons.help_outline;

    switch (_selectedType) {
      case 'poll':
        title = 'Poll';
        subtitle = 'Best for quick opinions and real-time voting.';
        color = const Color(0xFF0072FF);
        icon = Icons.poll_rounded;
        break;
      case 'quiz':
        title = 'Quiz';
        subtitle = 'Gamify your session with a competitive leaderboard.';
        color = const Color(0xFF10B981);
        icon = Icons.quiz_rounded;
        break;
      case 'open':
        title = 'Open';
        subtitle = 'Collect detailed thoughts and free-text responses.';
        color = const Color(0xFF8B5CF6);
        icon = Icons.forum_rounded;
        break;
      case 'wordcloud':
        title = 'Cloud';
        subtitle = 'Beautifully visualize common words from responses.';
        color = const Color(0xFFF59E0B);
        icon = Icons.cloud_rounded;
        break;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.w800, color: isDark ? Colors.white : const Color(0xFF091E42))),
                Text(subtitle, style: TextStyle(fontSize: 13, color: isDark ? Colors.grey : Colors.grey.shade600, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeSelector(bool isDark) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _buildTypeButton('Poll', 'poll', const Color(0xFF0072FF), Icons.poll_rounded, isDark),
        _buildTypeButton('Quiz', 'quiz', const Color(0xFF10B981), Icons.quiz_rounded, isDark),
        _buildTypeButton('Open', 'open', const Color(0xFF8B5CF6), Icons.forum_rounded, isDark),
        _buildTypeButton('Cloud', 'wordcloud', const Color(0xFFF59E0B), Icons.cloud_rounded, isDark),
      ],
    );
  }

  Widget _buildTypeButton(String label, String type, Color color, IconData icon, bool isDark) {
    final isSelected = _selectedType == type;

    return GestureDetector(
      onTap: () => setState(() {
        _selectedType = type;
        if (_usesOptions(type) && _optionControllers.length < 2) {
          _addOptionField();
          _addOptionField();
        }
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color : (isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF4F5F7)),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: isSelected ? Colors.white : color),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : (isDark ? Colors.white : const Color(0xFF091E42)),
                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, String hint, TextEditingController controller, bool isDark, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: isDark ? Colors.white : const Color(0xFF1F2937)),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: isDark ? Colors.black.withValues(alpha: 0.2) : const Color(0xFFF4F5F7),
            contentPadding: const EdgeInsets.all(20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionsSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 8,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text('Multiple Choice Options', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            TextButton.icon(
              onPressed: _addOptionField,
              icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
              label: const Text('Add another', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._optionControllers.asMap().entries.map((entry) {
          final index = entry.key;
          final controller = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      prefixIcon: Container(
                        width: 40,
                        alignment: Alignment.center,
                        child: Text(String.fromCharCode(65 + index), style: TextStyle(fontWeight: FontWeight.w900, color: isDark ? Colors.grey : Colors.grey.shade600)),
                      ),
                      hintText: 'Option ${index + 1}',
                      filled: true,
                      fillColor: isDark ? Colors.black.withValues(alpha: 0.2) : const Color(0xFFF4F5F7),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                ),
                if (_optionControllers.length > 2) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => _removeOptionField(index),
                    icon: const Icon(Icons.remove_circle_outline_rounded, color: Colors.grey),
                  ),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildAnswerKeySection(List<String> availableAnswers, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Mark the Correct Answer', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: availableAnswers.map((answer) {
            final isSelected = _correctAnswer == answer;
            return FilterChip(
              selected: isSelected,
              label: Text(answer),
              onSelected: (_) => setState(() => _correctAnswer = answer),
              backgroundColor: isDark ? Colors.white.withValues(alpha: 0.05) : const Color(0xFFF4F5F7),
              selectedColor: const Color(0xFF10B981).withValues(alpha: 0.15),
              selectedShadowColor: Colors.transparent,
              checkmarkColor: const Color(0xFF10B981),
              side: BorderSide(color: isSelected ? const Color(0xFF10B981) : Colors.transparent, width: 2),
              labelStyle: TextStyle(
                fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
                color: isSelected ? const Color(0xFF065F46) : (isDark ? Colors.white : const Color(0xFF44546F)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            );
          }).toList(),
        ),
      ],
    );
  }
}

