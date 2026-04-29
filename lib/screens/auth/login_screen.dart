import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/auth_service.dart';
import '../../widgets/vibrant_elements.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _isLoginMode = true;
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    return emailRegex.hasMatch(email);
  }

  void _validateForm() {
    setState(() {
      _emailError = null;
      _passwordError = null;
      _confirmPasswordError = null;

      if (_emailController.text.isEmpty) {
        _emailError = 'Email is required';
      } else if (!_isValidEmail(_emailController.text.trim())) {
        _emailError = 'Please enter a valid email';
      }

      if (_passwordController.text.isEmpty) {
        _passwordError = 'Password is required';
      } else if (_passwordController.text.length < 6) {
        _passwordError = 'Password must be at least 6 characters';
      }

      if (!_isLoginMode) {
        if (_confirmPasswordController.text.isEmpty) {
          _confirmPasswordError = 'Please confirm your password';
        } else if (_passwordController.text !=
            _confirmPasswordController.text) {
          _confirmPasswordError = 'Passwords do not match';
        }
      }
    });
  }

  Future<void> _handleAuth() async {
    _validateForm();

    if (_emailError != null ||
        _passwordError != null ||
        _confirmPasswordError != null) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authService = Get.find<AuthService>();
      if (_isLoginMode) {
        await authService.signInPresenter(
          _emailController.text.trim(),
          _passwordController.text,
        );
      } else {
        await authService.signUpPresenter(
          _emailController.text.trim(),
          _passwordController.text,
        );
      }
    } catch (e) {
      if (mounted) {
        Get.snackbar('Error', 'Error: $e',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.withValues(alpha: 0.1));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleAnonymous() async {
    await Get.toNamed('/join-session');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      body: VibrantBackground(
        seed: 1,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: isWide
                      ? _buildWebLayout(isDark)
                      : _buildMobileLayout(isDark),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildWebLayout(bool isDark) {
    return Row(
      children: [
        // Content Side
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.all(64.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIllustration(height: 350),
                const SizedBox(height: 40),
                Text(
                  _isLoginMode ? 'Welcome Back!' : 'Start Your Journey',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    color:
                        isDark ? Colors.blue.shade200 : const Color(0xFF003D7A),
                    letterSpacing: -1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  _isLoginMode
                      ? 'Sign in to access your presentations and engage with your audience in real-time.'
                      : 'Create an account to build beautiful interactive slides, polls, and quizzes.',
                  style: TextStyle(
                    fontSize: 18,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    height: 1.6,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Form Side
        Expanded(
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: _buildLoginFormCard(isDark),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(bool isDark) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        children: [
          _buildIllustration(height: 160),
          const SizedBox(height: 32),
          Text(
            _isLoginMode ? 'Welcome Back!' : 'Create Account',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.blue.shade200 : const Color(0xFF003D7A),
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _isLoginMode
                ? 'Sign in to start creating amazing presentations'
                : 'Join us to engage with your audience like never before',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(height: 40),
          _buildLoginFormCard(isDark),
        ],
      ),
    );
  }

  Widget _buildIllustration({required double height}) {
    return Container(
      height: height,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/presenter_illustration.png'),
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  Widget _buildLoginFormCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.grey.shade900.withValues(alpha: 0.8)
            : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            offset: const Offset(0, 15),
            blurRadius: 35,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildInputField(
            controller: _emailController,
            hint: 'Email Address',
            icon: Icons.email_outlined,
            isDark: isDark,
            error: _emailError,
          ),
          const SizedBox(height: 20),
          _buildInputField(
            controller: _passwordController,
            hint: 'Password',
            icon: Icons.lock_outline,
            obscureText: !_isPasswordVisible,
            isDark: isDark,
            isPasswordField: true,
            error: _passwordError,
            onToggleVisibility: () {
              setState(() => _isPasswordVisible = !_isPasswordVisible);
            },
          ),
          if (!_isLoginMode) ...[
            const SizedBox(height: 20),
            _buildInputField(
              controller: _confirmPasswordController,
              hint: 'Confirm Password',
              icon: Icons.lock_outline,
              obscureText: !_isConfirmPasswordVisible,
              isDark: isDark,
              isPasswordField: true,
              error: _confirmPasswordError,
              onToggleVisibility: () {
                setState(() =>
                    _isConfirmPasswordVisible = !_isConfirmPasswordVisible);
              },
            ),
          ],
          const SizedBox(height: 40),
          if (_isLoading)
            const CircularProgressIndicator()
          else ...[
            GradientButton(
              text: _isLoginMode ? 'LOGIN' : 'SIGN UP',
              onPressed: _handleAuth,
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                _emailController.clear();
                _passwordController.clear();
                _confirmPasswordController.clear();
                _isPasswordVisible = false;
                _isConfirmPasswordVisible = false;
                setState(() => _isLoginMode = !_isLoginMode);
              },
              child: Text(
                _isLoginMode
                    ? "Don't have an account? Sign Up"
                    : 'Already have an account? Login',
                style: const TextStyle(
                    color: Color(0xFF0072FF), fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                    child: Divider(color: Colors.grey.withValues(alpha: 0.3))),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('OR',
                      style: TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                          fontSize: 12)),
                ),
                Expanded(
                    child: Divider(color: Colors.grey.withValues(alpha: 0.3))),
              ],
            ),
            const SizedBox(height: 24),
            BorderedGradientButton(
              text: 'JOIN AS AUDIENCE',
              onPressed: _handleAnonymous,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    required bool isDark,
    bool isPasswordField = false,
    String? error,
    VoidCallback? onToggleVisibility,
  }) {
    final hasError = error != null && error.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: isDark
                ? Colors.grey.shade800.withValues(alpha: 0.5)
                : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: hasError
                  ? Colors.red.withValues(alpha: 0.6)
                  : isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.transparent,
              width: hasError ? 1.5 : 1,
            ),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            style: const TextStyle(fontSize: 16),
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(icon, color: const Color(0xFF0072FF), size: 22),
              suffixIcon: isPasswordField
                  ? IconButton(
                      icon: Icon(
                        obscureText ? Icons.visibility_off : Icons.visibility,
                        color: const Color(0xFF0072FF),
                        size: 22,
                      ),
                      onPressed: onToggleVisibility,
                    )
                  : null,
              hintStyle: TextStyle(
                  color: isDark ? Colors.grey.shade500 : Colors.grey.shade400),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 18),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              error,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
