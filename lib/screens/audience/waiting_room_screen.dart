import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/firestore_service.dart';
import '../../models/session.dart';

class WaitingRoomScreen extends StatelessWidget {
  final String sessionId;
  final String userName;

  const WaitingRoomScreen({
    super.key,
    required this.sessionId,
    required this.userName,
  });

  @override
  Widget build(BuildContext context) {
    final firestoreService = context.read<FirestoreService>();

    return StreamBuilder<Session?>(
      stream: firestoreService.streamSession(sessionId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Waiting Room')),
            body: const Center(child: Text('Session not found')),
          );
        }

        final session = snapshot.data!;

        // If session is active, navigate to slide viewer
        if (session.status == 'active') {
          Future.microtask(() {
            Navigator.pushReplacementNamed(
              context,
              '/slide-viewer',
              arguments: {
                'sessionId': sessionId,
                'userName': userName,
              },
            );
          });
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Waiting Room')),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.hourglass_empty,
                  size: 80,
                  color: Colors.blue.shade300,
                ),
                const SizedBox(height: 24),
                Text(
                  'Hello, $userName!',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text(
                  session.title,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 32),
                const CircularProgressIndicator(),
                const SizedBox(height: 24),
                Text(
                  'Waiting for presenter to start...',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
