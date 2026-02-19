import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/firestore_service.dart';
import '../../models/session.dart';

class PresenterDashboardScreen extends StatefulWidget {
  final String sessionId;

  const PresenterDashboardScreen({super.key, required this.sessionId});

  @override
  State<PresenterDashboardScreen> createState() =>
      _PresenterDashboardScreenState();
}

class _PresenterDashboardScreenState extends State<PresenterDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final firestoreService = context.read<FirestoreService>();

    return StreamBuilder<Session?>(
      stream: firestoreService.streamSession(widget.sessionId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Presenter Dashboard')),
            body: const Center(child: Text('Session not found')),
          );
        }

        final session = snapshot.data!;
        final currentSlide = session.currentSlideIndex < session.slides.length
            ? session.slides[session.currentSlideIndex]
            : null;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Presenter Dashboard'),
            elevation: 0,
          ),
          body: Column(
            children: [
              // Session Code Display
              Container(
                color: Colors.blue.shade50,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text(
                      'Session Code',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      session.code,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Current Question
              if (currentSlide != null)
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Question (${session.currentSlideIndex + 1}/${session.slides.length})',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  currentSlide.question,
                                  style:
                                      Theme.of(context).textTheme.headlineSmall,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Type: ${currentSlide.type}',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                if (currentSlide.options != null) ...[
                                  const SizedBox(height: 16),
                                  Text(
                                    'Options:',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 8),
                                  ...currentSlide.options!.map((option) => Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: Text('• $option'),
                                  )),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Navigation Buttons
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey.shade300)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: session.currentSlideIndex > 0
                                ? () => _previousSlide(firestoreService, session)
                                : null,
                            icon: const Icon(Icons.arrow_back),
                            label: const Text('Previous'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: session.currentSlideIndex <
                                    session.slides.length - 1
                                ? () => _nextSlide(firestoreService, session)
                                : null,
                            icon: const Icon(Icons.arrow_forward),
                            label: const Text('Next'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _endSession(firestoreService),
                        icon: const Icon(Icons.stop),
                        label: const Text('End Session'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _previousSlide(
      FirestoreService service, Session session) async {
    if (session.currentSlideIndex > 0) {
      await service.navigateToSlide(
          widget.sessionId, session.currentSlideIndex - 1);
    }
  }

  Future<void> _nextSlide(FirestoreService service, Session session) async {
    if (session.currentSlideIndex < session.slides.length - 1) {
      await service.navigateToSlide(
          widget.sessionId, session.currentSlideIndex + 1);
    }
  }

  Future<void> _endSession(FirestoreService service) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End Session?'),
        content: const Text('The audience will no longer be able to respond.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('End', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      try {
        await service.updateSessionStatus(widget.sessionId, 'ended');
        if (mounted) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error ending session: $e')),
          );
        }
      }
    }
  }
}
