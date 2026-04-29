import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/firestore_service.dart';
import '../../models/session.dart';
import '../../widgets/poll_question.dart';
import '../../widgets/quiz_question.dart';
import '../../widgets/open_question.dart';
import '../../widgets/wordcloud_question.dart';
import '../../widgets/vibrant_elements.dart';
import '../shared/leaderboard_screen.dart';

class SlideViewerScreen extends StatefulWidget {
  final String sessionId;
  final String userName;

  const SlideViewerScreen({
    super.key,
    required this.sessionId,
    required this.userName,
  });

  @override
  State<SlideViewerScreen> createState() => _SlideViewerScreenState();
}

class _SlideViewerScreenState extends State<SlideViewerScreen> {
  @override
  Widget build(BuildContext context) {
    final firestoreService = Get.find<FirestoreService>();

    return PopScope(
      canPop: false, // block default back action
      onPopInvoked: (didPop) {
        if (didPop) return;
        _showLeaveDialog();
      },
      child: StreamBuilder<Session?>(
        stream: firestoreService.streamSession(widget.sessionId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: VibrantBackground(
                seed: 8,
                child: Center(child: CircularProgressIndicator()),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const Scaffold(
              body: VibrantBackground(
                seed: 8,
                child: Center(child: Text('Session not found')),
              ),
            );
          }

          final session = snapshot.data!;
          final isDark = Theme.of(context).brightness == Brightness.dark;

          if (session.showLeaderboard) {
            return Scaffold(
              body: VibrantBackground(
                seed: 8,
                child: SafeArea(
                  child: StreamBuilder<List<Map<String, dynamic>>>(
                    stream: firestoreService.streamLeaderboard(widget.sessionId),
                    builder: (context, lbSnapshot) {
                      if (lbSnapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return LeaderboardContent(
                        session: session,
                        leaderboard: lbSnapshot.data ?? [],
                        currentUserUid: firestoreService.currentUserId,
                        isDark: isDark,
                      );
                    },
                  ),
                ),
              ),
            );
          }

          if (session.status == 'ended') {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Get.offNamed('/leaderboard', arguments: {
                'sessionId': widget.sessionId,
                'userName': widget.userName,
              });
            });
            return const Scaffold(
              body: VibrantBackground(
                seed: 8,
                child: Center(child: CircularProgressIndicator()),
              ),
            );
          }

          final currentSlide = session.currentSlideIndex < session.slides.length
              ? session.slides[session.currentSlideIndex]
              : null;

          if (currentSlide == null) {
            return const Scaffold(
              body: VibrantBackground(
                seed: 8,
                child: Center(child: Text('Waiting for slides...')),
              ),
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: Text(
                'Slide ${session.currentSlideIndex + 1} of ${session.slides.length}',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.white),
              ),
              backgroundColor: const Color(0xFF003D7A),
              foregroundColor: Colors.white,
              elevation: 0,
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.exit_to_app),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
              ],
            ),
            body: VibrantBackground(
              seed: 8,
              child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 900;
                final mainCard = Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.grey.shade800
                        : Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 20,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(24),
                  child: _buildQuestionWidget(
                    currentSlide.type,
                    currentSlide,
                    session,
                    firestoreService,
                  ),
                );

                final sidePanel = Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey.shade900 : Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        session.title,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : const Color(0xFF003D7A),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildMetaRow(
                        'Your name',
                        widget.userName,
                        Icons.person_outline,
                        isDark,
                      ),
                      const SizedBox(height: 12),
                      _buildMetaRow(
                        'Question type',
                        currentSlide.type.toUpperCase(),
                        Icons.stacked_bar_chart_outlined,
                        isDark,
                      ),
                      const SizedBox(height: 12),
                      _buildMetaRow(
                        'Slide progress',
                        '${session.currentSlideIndex + 1} / ${session.slides.length}',
                        Icons.slideshow_outlined,
                        isDark,
                      ),
                      const SizedBox(height: 24),
                      LinearProgressIndicator(
                        value: session.slides.isEmpty
                            ? 0
                            : (session.currentSlideIndex + 1) / session.slides.length,
                        minHeight: 10,
                        borderRadius: BorderRadius.circular(10),
                        backgroundColor: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : Colors.blue.shade50,
                        valueColor: const AlwaysStoppedAnimation(Color(0xFF0072FF)),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Stay on this screen while the presenter moves through the deck.',
                        style: TextStyle(
                          color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                );

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1260),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 7, child: mainCard),
                                const SizedBox(width: 24),
                                Expanded(flex: 4, child: sidePanel),
                              ],
                            )
                          : Column(
                              children: [
                                sidePanel,
                                const SizedBox(height: 20),
                                mainCard,
                                const SizedBox(height: 24),
                                Text(
                                  'Wait for the presenter to switch slides',
                                  style: TextStyle(
                                    color: Colors.grey.shade500,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    ),
  );
}

  Future<void> _showLeaveDialog() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Presentation?',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text(
            'Are you sure you want to disconnect? Your current responses will be saved.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL',
                style:
                    TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('LEAVE',
                style:
                    TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  Widget _buildQuestionWidget(
    String type,
    dynamic slide,
    Session session,
    FirestoreService firestoreService,
  ) {
    final userId = firestoreService.currentUserId ?? 'anonymous';
    final slideMap = slide.toMap();

    switch (type) {
      case 'poll':
        return PollQuestion(
          sessionId: widget.sessionId,
          slide: slideMap,
          userName: widget.userName,
          userId: userId,
        );
      case 'quiz':
        return QuizQuestion(
          sessionId: widget.sessionId,
          slide: slideMap,
          userName: widget.userName,
          userId: userId,
        );
      case 'open':
        return OpenQuestion(
          sessionId: widget.sessionId,
          slide: slideMap,
          userName: widget.userName,
          userId: userId,
        );
      case 'wordcloud':
        return WordCloudQuestion(
          sessionId: widget.sessionId,
          slide: slideMap,
          userName: widget.userName,
          userId: userId,
        );
      default:
        return const Center(child: Text('Unknown question type'));
    }
  }

  Widget _buildMetaRow(
    String label,
    String value,
    IconData icon,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF5F8FC),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF0072FF)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : const Color(0xFF1F2937),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}

