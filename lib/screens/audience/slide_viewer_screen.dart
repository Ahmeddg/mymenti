import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/firestore_service.dart';
import '../../models/session.dart';
import '../../widgets/poll_question.dart';
import '../../widgets/wordcloud_question.dart';
import '../../widgets/quiz_question.dart';
import '../../widgets/open_question.dart';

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
  bool _hasResponded = false;

  @override
  Widget build(BuildContext context) {
    final firestoreService = context.read<FirestoreService>();

    return WillPopScope(
      onWillPop: () async {
        // Ask for confirmation before going back
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Leave Session?'),
            content: const Text('Are you sure you want to leave?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Leave'),
              ),
            ],
          ),
        );
        return confirmed ?? false;
      },
      child: StreamBuilder<Session?>(
        stream: firestoreService.streamSession(widget.sessionId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return Scaffold(
              appBar: AppBar(title: const Text('Slide Viewer')),
              body: const Center(child: Text('Session not found')),
            );
          }

          final session = snapshot.data!;

          // If session ended, show ended screen
          if (session.status == 'ended') {
            return Scaffold(
              appBar: AppBar(title: const Text('Session Ended')),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 80,
                      color: Colors.green.shade300,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Session Ended',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: () => Navigator.pushReplacementNamed(
                        context,
                        '/join-session',
                      ),
                      child: const Text('Join Another Session'),
                    ),
                  ],
                ),
              ),
            );
          }

          final currentSlide =
              session.currentSlideIndex < session.slides.length
                  ? session.slides[session.currentSlideIndex]
                  : null;

          if (currentSlide == null) {
            return Scaffold(
              appBar: AppBar(title: const Text('Slide Viewer')),
              body: const Center(child: Text('No slides available')),
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: Text(
                'Slide ${session.currentSlideIndex + 1}/${session.slides.length}',
              ),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  _buildQuestionWidget(
                    currentSlide.type,
                    currentSlide,
                    session,
                    firestoreService,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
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
      case 'wordcloud':
        return WordcloudQuestion(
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
      default:
        return const Center(child: Text('Unknown question type'));
    }
  }

  String? currentUserId() {
    final firestoreService = context.read<FirestoreService>();
    return firestoreService.currentUserId;
  }
}
