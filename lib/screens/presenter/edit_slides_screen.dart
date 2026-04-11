import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/firestore_service.dart';
import '../../models/session.dart';
import '../../models/slide.dart';
import '../../widgets/vibrant_elements.dart';
import 'add_question_screen.dart';

class EditSlidesScreen extends StatefulWidget {
  final String sessionId;

  const EditSlidesScreen({super.key, required this.sessionId});

  @override
  State<EditSlidesScreen> createState() => _EditSlidesScreenState();
}

class _EditSlidesScreenState extends State<EditSlidesScreen> {
  Session? session;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSession();
  }

  Future<void> _loadSession() async {
    try {
      final firestoreService = Get.find<FirestoreService>();
      final loadedSession =
          await firestoreService.getSessionById(widget.sessionId);

      if (mounted) {
        setState(() {
          session = loadedSession;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        Get.snackbar('Error', 'Error loading session: $e',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.withOpacity(0.1));
        setState(() => _isLoading = false);
      }
    }
  }

  void _addSlide() {
    _showAddEditSlideSheet();
  }

  Future<void> _onReorder(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) {
      newIndex -= 1;
    }
    
    final List<Slide> slides = List.from(session!.slides);
    final slide = slides.removeAt(oldIndex);
    slides.insert(newIndex, slide);

    setState(() {
      session = session!.copyWith(slides: slides);
    });

    try {
      final firestoreService = Get.find<FirestoreService>();
      await firestoreService.updateSlidesOrder(widget.sessionId, slides);
    } catch (e) {
      Get.snackbar('Error', 'Failed to save new order: $e');
      _loadSession(); // Revert on error
    }
  }

  Future<void> _startSession() async {
    if (session?.slides.isEmpty ?? true) {
      Get.snackbar('Action Needed', 'Please add at least one slide',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    try {
      final firestoreService = Get.find<FirestoreService>();
      await firestoreService.updateSessionStatus(widget.sessionId, 'active');

      Get.offNamed('/presenter-dashboard', arguments: widget.sessionId);
    } catch (e) {
      if (mounted) {
        Get.snackbar('Error', 'Error starting session: $e',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.withOpacity(0.1));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Slides')),
        body: const Center(child: Text('Session not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Presentation',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF003D7A),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => Get.back(),
        ),
      ),
      body: VibrantBackground(
        seed: 4,
        child: Stack(
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Column(
                  children: [
                    _buildHeader(isDark),
                    Expanded(
                      child: session!.slides.isEmpty
                          ? _buildEmptyState()
                          : ReorderableListView.builder(
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 140),
                              itemCount: session!.slides.length,
                              onReorder: _onReorder,
                              itemBuilder: (context, index) {
                                return _buildSlideTile(index, session!.slides[index], isDark);
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
            _buildFloatingFooter(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(28),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      session!.title,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                        color: isDark ? Colors.white : const Color(0xFF003D7A),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.edit_note_rounded, color: Color(0xFF0072FF), size: 28),
                      onPressed: _showRenameSessionDialog,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0072FF).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF0072FF).withOpacity(0.2)),
                  ),
                  child: Text(
                    'SESSION CODE: ${session!.code}',
                    style: const TextStyle(
                      color: Color(0xFF0072FF),
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: _loadSession,
            icon: CircleAvatar(
              backgroundColor: isDark ? Colors.grey.shade900 : Colors.white,
              child: const Icon(Icons.refresh_rounded, color: Color(0xFF0072FF)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlideTile(int index, Slide slide, bool isDark) {
    return Container(
      key: ValueKey(slide.id),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // Reorder Handle
            ReorderableDragStartListener(
              index: index,
              child: Container(
                width: 50,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withOpacity(0.03) : const Color(0xFFF1F5F9),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    bottomLeft: Radius.circular(24),
                  ),
                ),
                child: const Center(
                  child: Icon(Icons.drag_indicator_rounded, color: Colors.grey),
                ),
              ),
            ),
            
            // Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0072FF).withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(
                              color: Color(0xFF0072FF),
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        _buildTypeChip(slide.type),
                        const Spacer(),
                        _buildContentSummary(slide, isDark),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      slide.question,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Actions
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildActionButton(Icons.edit_rounded, Colors.blue, () => _editSlide(index)),
                  const SizedBox(height: 8),
                  _buildActionButton(Icons.delete_outline_rounded, Colors.redAccent, () => _deleteSlide(index)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, Color color, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
      ),
    );
  }

  Widget _buildContentSummary(Slide slide, bool isDark) {
    String text = '';
    if (slide.type == 'poll' || slide.type == 'quiz') {
      final options = (slide.options as List?)?.length ?? 0;
      text = '$options options';
    } else if (slide.type == 'open') {
      text = 'Open response';
    } else if (slide.type == 'wordcloud') {
      text = 'Word cloud';
    }

    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
      ),
    );
  }

  Widget _buildFloatingFooter(bool isDark) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: const EdgeInsets.all(24),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark 
                    ? Colors.white.withOpacity(0.05) 
                    : Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: isDark 
                    ? Colors.white.withOpacity(0.1) 
                    : Colors.white.withOpacity(0.2),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 30,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: BorderedGradientButton(
                      onPressed: _addSlide,
                      text: 'ADD SLIDE',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GradientButton(
                      onPressed: _startSession,
                      text: 'START',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Opacity(
            opacity: 0.5,
            child: Icon(Icons.layers_outlined, size: 100, color: Colors.grey.shade400),
          ),
          const SizedBox(height: 20),
          const Text(
            'Your presentation is empty',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add your first slide to get started',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeChip(String type) {
    Color color;
    IconData icon;
    switch (type.toLowerCase()) {
      case 'poll':
        color = const Color(0xFF0072FF);
        icon = Icons.poll_rounded;
        break;
      case 'quiz':
        color = const Color(0xFF10B981);
        icon = Icons.quiz_rounded;
        break;
      case 'wordcloud':
        color = const Color(0xFFF59E0B);
        icon = Icons.cloud_rounded;
        break;
      case 'open':
        color = const Color(0xFF8B5CF6);
        icon = Icons.chat_bubble_rounded;
        break;
      default:
        color = Colors.grey;
        icon = Icons.help_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            type.toUpperCase(),
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: 10,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  void _editSlide(int index) {
    _showAddEditSlideSheet(index: index, slide: session!.slides[index]);
  }

  void _showAddEditSlideSheet({int? index, Slide? slide}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width,
        minWidth: MediaQuery.of(context).size.width,
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, controller) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).canvasColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: AddQuestionForm(
                  sessionId: widget.sessionId,
                  slideIndex: index,
                  slide: slide,
                  onSave: () {
                    Get.back();
                    _loadSession();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showRenameSessionDialog() async {
    final controller = TextEditingController(text: session!.title);
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Rename Session', style: TextStyle(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'New Session Title',
            hintText: 'Enter title...',
          ),
          autofocus: true,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('CANCEL', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('SAVE', style: TextStyle(color: Color(0xFF0072FF), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true && controller.text.trim().isNotEmpty) {
      try {
        final firestoreService = Get.find<FirestoreService>();
        await firestoreService.updateSessionTitle(session!.id, controller.text.trim());
        await _loadSession();
        Get.snackbar('Success', 'Session renamed successfully');
      } catch (e) {
        Get.snackbar('Error', 'Failed to rename: $e', backgroundColor: Colors.red.withOpacity(0.1));
      }
    }
  }

  Future<void> _deleteSlide(int index) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Slide?',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text(
            'This action cannot be undone and you will lose all results for this slide.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('CANCEL',
                style:
                    TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('DELETE',
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      try {
        final firestoreService = Get.find<FirestoreService>();
        await firestoreService.deleteSlide(widget.sessionId, index);
        await _loadSession();
      } catch (e) {
        if (mounted) {
          Get.snackbar('Error', 'Error deleting slide: $e',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red.withOpacity(0.1));
        }
      }
    }
  }
}
