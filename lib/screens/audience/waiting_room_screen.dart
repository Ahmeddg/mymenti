import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/firestore_service.dart';
import '../../models/session.dart';
import '../../widgets/vibrant_elements.dart';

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
    final firestoreService = Get.find<FirestoreService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return StreamBuilder<Session?>(
      stream: firestoreService.streamSession(sessionId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: VibrantBackground(
              seed: 7,
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return const Scaffold(
            body: VibrantBackground(
              seed: 7,
              child: Center(child: Text('Session not found')),
            ),
          );
        }

        final session = snapshot.data!;

        // If session is active, navigate to slide viewer
        if (session.status == 'active') {
          Future.microtask(() {
            Get.offNamed(
              '/slide-viewer',
              arguments: {
                'sessionId': sessionId,
                'userName': userName,
              },
            );
          });
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Waiting Room',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.white)),
            backgroundColor: const Color(0xFF003D7A),
            foregroundColor: Colors.white,
            elevation: 0,
            automaticallyImplyLeading: false,
          ),
          body: VibrantBackground(
            seed: 7,
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: isDark ? Colors.grey.shade800 : Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                offset: const Offset(0, 10),
                                blurRadius: 20,
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0072FF)
                                        .withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.hourglass_empty_outlined,
                                    size: 60,
                                    color: Color(0xFF0072FF),
                                  ),
                                ),
                                const SizedBox(height: 32),
                                Text(
                                  'Hi, $userName!',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    color: isDark ? Colors.blue.shade200 : const Color(0xFF003D7A),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  session.title,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                                  ),
                                ),
                                const SizedBox(height: 48),
                                const CircularProgressIndicator(
                                  strokeWidth: 5,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Color(0xFF0072FF)),
                                ),
                                const SizedBox(height: 32),
                                const Text(
                                  'Hang tight!',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0072FF),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Waiting for the presenter to start the presentation...',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade500,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        TextButton(
                          onPressed: () => Get.back(),
                          child: const Text(
                            "Leave Room",
                            style: TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

