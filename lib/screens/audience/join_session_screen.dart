import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../widgets/vibrant_elements.dart';
import '../../widgets/qr_scanner_overlay.dart';

class JoinSessionScreen extends StatefulWidget {
  const JoinSessionScreen({super.key});

  @override
  State<JoinSessionScreen> createState() => _JoinSessionScreenState();
}

class _JoinSessionScreenState extends State<JoinSessionScreen> {
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _joinSession() async {
    final code = _codeController.text.trim();
    final name = _nameController.text.trim();

    if (code.length != 6 || name.isEmpty) {
      Get.snackbar('Validation', 'Please enter a 6-digit code and your name',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final firestoreService = Get.find<FirestoreService>();
      final authService = Get.find<AuthService>();
      final session = await firestoreService.getSessionByCode(code);

      if (session != null && mounted) {
        // Ensure user is signed in (anonymously) before joining
        if (authService.currentUser == null) {
          await authService.signInAnonymous();
        }

        final userId = authService.currentUser?.uid;
        if (userId == null) {
          throw Exception('Could not authenticate user');
        }

        await firestoreService.joinSession(
          session.id,
          name,
          userId,
        );
        if (mounted) {
          await Get.offNamed(
            '/waiting-room',
            arguments: {
              'sessionId': session.id,
              'userName': name,
            },
          );
        }
      } else if (mounted) {
        Get.snackbar('Error', 'Session not found',
            snackPosition: SnackPosition.BOTTOM);
      }
      if (mounted) {
        Get.snackbar('Error', 'Error joining session',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.withValues(alpha: 0.1));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _showScanner() async {
    final result = await Get.to<String>(() => const QRScannerOverlay());
    if (result != null && mounted) {
      _codeController.text = result;
      Get.snackbar(
        'Code Scanned',
        'Session code $result detected!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.white,
        colorText: Colors.blue.shade900,
        margin: const EdgeInsets.all(16),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = MediaQuery.of(context).size.width >= 900;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Join Presentation',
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
        seed: 6,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: isWide
                    ? Row(
                        children: [
                          Expanded(child: _buildIntroPanel(isDark)),
                          const SizedBox(width: 24),
                          Expanded(child: _buildFormCard(isDark)),
                        ],
                      )
                    : Column(
                        children: [
                          _buildIntroPanel(isDark),
                          const SizedBox(height: 20),
                          _buildFormCard(isDark),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIntroPanel(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            offset: const Offset(0, 10),
            blurRadius: 20,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.how_to_vote_outlined,
              size: 40,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Join instantly',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : const Color(0xFF003D7A),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Use the presenter code and your display name to take part in polls, quizzes, open questions, and word clouds.',
            style: TextStyle(
              fontSize: 16,
              height: 1.5,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard(bool isDark) {
    return Container(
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
            Text(
              'Participant Login',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.blue.shade200 : const Color(0xFF003D7A),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Enter the 6-digit code to join the session.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 32),
            _buildInputField(
              controller: _nameController,
              hint: 'Your Screen Name',
              icon: Icons.person_outline,
              isDark: isDark,
            ),
            const SizedBox(height: 16),
            _buildInputField(
              controller: _codeController,
              hint: '6-Digit Code',
              icon: Icons.lock_open_outlined,
              isNumber: true,
              isDark: isDark,
            ),
            const SizedBox(height: 32),
            _isLoading
                ? const CircularProgressIndicator()
                : Column(
                    children: [
                      GradientButton(
                        onPressed: _joinSession,
                        text: 'JOIN SESSION',
                      ),
                      if (!kIsWeb) ...[
                        const SizedBox(height: 16),
                        const Row(
                          children: [
                            Expanded(child: Divider()),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16),
                              child: Text('OR', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                            ),
                            Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: 16),
                        BorderedGradientButton(
                          onPressed: _showScanner,
                          text: 'SCAN TO JOIN',
                        ),
                      ],
                    ],
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isNumber = false,
    required bool isDark,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800 : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: const Color(0xFF0072FF).withValues(alpha: 0.2), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            offset: const Offset(0, 4),
            blurRadius: 8,
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        maxLength: isNumber ? 6 : null,
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFF0072FF)),
          hintStyle: const TextStyle(color: Colors.grey),
          border: InputBorder.none,
          counterText: '',
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}

