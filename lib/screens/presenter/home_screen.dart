import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/theme_controller.dart';
import '../../models/session.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../widgets/vibrant_elements.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Key _listKey = UniqueKey();

  void _refreshList() {
    setState(() {
      _listKey = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authService = Get.find<AuthService>();
    final firestoreService = Get.find<FirestoreService>();
    final isPresenter = !authService.isAnonymous();
    final userId = authService.currentUser?.uid;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWide = MediaQuery.of(context).size.width >= 980;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MyMenti',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF003D7A),
        elevation: 0,
        actions: [
          Obx(() {
            final themeController = Get.find<ThemeController>();
            return IconButton(
              icon: Icon(
                themeController.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                color: Colors.white,
              ),
              onPressed: themeController.toggleTheme,
            );
          }),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async => authService.signOut(),
          ),
        ],
      ),
      body: VibrantBackground(
        seed: 2,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    _buildHeaderSection(isWide, isPresenter, isDark),
                    const SizedBox(height: 48),
                    if (isWide)
                      _buildWideLayout(isPresenter, userId, firestoreService, isDark)
                    else
                      _buildNarrowLayout(isPresenter, userId, firestoreService, isDark),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection(bool isWide, bool isPresenter, bool isDark) {
    if (isWide) {
      return Row(
        children: [
          Expanded(
            child: Image.asset(
              'assets/images/presenter_illustration.png',
              height: 280,
            ),
          ),
          const SizedBox(width: 48),
          Expanded(
            child: _buildHeroCopy(isPresenter, isDark, alignLeft: true),
          ),
        ],
      );
    }
    return Column(
      children: [
        Image.asset(
          'assets/images/presenter_illustration.png',
          height: 220,
        ),
        const SizedBox(height: 12),
        _buildHeroCopy(isPresenter, isDark),
      ],
    );
  }

  Widget _buildWideLayout(
    bool isPresenter,
    String? userId,
    FirestoreService firestoreService,
    bool isDark,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: isPresenter
              ? HoverableActionCard(
                  isDark: isDark,
                  title: 'Create a New Session',
                  description:
                      'Start a free interactive presentation with polls, quizzes, open text, and word clouds.',
                  icon: Icons.add_circle_outline,
                  onPressed: () => Get.toNamed('/create-session'),
                )
              : HoverableActionCard(
                  isDark: isDark,
                  title: 'Join a Session',
                  description:
                      'Enter the session code to participate live from any device.',
                  icon: Icons.how_to_vote,
                  color: Colors.green,
                  onPressed: () => Get.toNamed('/join-session'),
                ),
        ),
        if (isPresenter) ...[
          const SizedBox(width: 32),
          Expanded(
            flex: 7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader('Your Recent Sessions', isDark),
                const SizedBox(height: 16),
                Container(
                  constraints: const BoxConstraints(maxHeight: 500),
                  child: _buildSessionList(userId, firestoreService, isDark),
                ),
                const SizedBox(height: 20),
                const Center(
                  child: Text(
                    'Tip: share the join code after you start your session.',
                    style: TextStyle(color: Color(0xFF0077D4), fontSize: 13, fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNarrowLayout(
    bool isPresenter,
    String? userId,
    FirestoreService firestoreService,
    bool isDark,
  ) {
    return Column(
      children: [
        if (isPresenter) ...[
          HoverableActionCard(
            isDark: isDark,
            title: 'Create a New Session',
            description:
                'Start a free interactive presentation with polls, quizzes, and more.',
            icon: Icons.add_circle_outline,
            onPressed: () => Get.toNamed('/create-session'),
          ),
          const SizedBox(height: 48),
          _buildSectionHeader('Your Recent Sessions', isDark),
          const SizedBox(height: 16),
          _buildSessionList(userId, firestoreService, isDark),
        ] else
          HoverableActionCard(
            isDark: isDark,
            title: 'Join a Session',
            description:
                'Enter the session code to participate live.',
            icon: Icons.how_to_vote,
            color: Colors.green,
            onPressed: () => Get.toNamed('/join-session'),
          ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w900,
        color: isDark ? Colors.white : const Color(0xFF1F2937),
        letterSpacing: -0.5,
      ),
    );
  }

  Widget _buildHeroCopy(bool isPresenter, bool isDark, {bool alignLeft = false}) {
    return Column(
      crossAxisAlignment:
          alignLeft ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text(
          isPresenter ? 'Welcome back, Presenter' : 'Welcome to MyMenti',
          textAlign: alignLeft ? TextAlign.left : TextAlign.center,
          style: TextStyle(
            fontSize: alignLeft ? 38 : 28,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.blue.shade200 : const Color(0xFF003D7A),
            height: 1.1,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          isPresenter
              ? 'Ready to engage your audience with stunning interactive slides? Start now for free.'
              : 'Join a session to vote, answer, and contribute live on any device.',
          textAlign: alignLeft ? TextAlign.left : TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            height: 1.6,
            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildSessionList(
    String? userId,
    FirestoreService firestoreService,
    bool isDark,
  ) {
    return FutureBuilder<List<Session>>(
      key: _listKey,
      future: userId != null
          ? firestoreService.getUserSessions(userId)
          : Future.value([]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final sessions = snapshot.data ?? [];
        if (sessions.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey.shade900 : Colors.grey.shade50,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200),
            ),
            child: const Center(
              child: Text(
                'No sessions found. Create your first one to get started!',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const BouncingScrollPhysics(),
          itemCount: sessions.length,
          itemBuilder: (context, index) {
            final session = sessions[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade800 : Colors.white.withValues(alpha: 0.88),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                title: Text(
                  session.title,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                subtitle: Text(
                  '${session.slides.length} slides | Code: ${session.code}',
                  style: TextStyle(color: isDark ? Colors.grey.shade400 : Colors.grey.shade600),
                ),
                trailing: PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 20),
                  onSelected: (value) {
                    if (value == 'edit_slides') {
                      Get.toNamed('/edit-slides', arguments: session.id);
                    } else if (value == 'rename') {
                      _showRenameSessionDialog(session);
                    } else if (value == 'delete') {
                      _showDeleteSessionConfirmation(session);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit_slides',
                      child: Row(
                        children: [
                          Icon(Icons.layers_outlined, size: 18, color: Colors.indigo),
                          SizedBox(width: 10),
                          Text('Edit Slides'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'rename',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18, color: Colors.blue),
                          SizedBox(width: 10),
                          Text('Rename'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, size: 18, color: Colors.red),
                          SizedBox(width: 10),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
                onTap: () async {
                  await firestoreService.resetSession(session.id);
                  Get.toNamed('/presenter-dashboard', arguments: session.id);
                },
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showRenameSessionDialog(Session session) async {
    final controller = TextEditingController(text: session.title);
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Rename Session', style: TextStyle(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Session Title',
            hintText: 'Enter new title',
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
        await firestoreService.updateSessionTitle(session.id, controller.text.trim());
        _refreshList();
        Get.snackbar('Success', 'Session renamed successfully');
      } catch (e) {
        Get.snackbar('Error', 'Failed to rename session: $e', backgroundColor: Colors.red.withValues(alpha: 0.1));
      }
    }
  }

  Future<void> _showDeleteSessionConfirmation(Session session) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Session?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Are you sure you want to delete "${session.title}"? This will permanently remove all slides and results.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('CANCEL', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('DELETE', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final firestoreService = Get.find<FirestoreService>();
        await firestoreService.deleteSession(session.id);
        _refreshList();
        Get.snackbar('Deleted', 'Session has been removed');
      } catch (e) {
        Get.snackbar('Error', 'Failed to delete session: $e', backgroundColor: Colors.red.withValues(alpha: 0.1));
      }
    }
  }
}

class HoverableActionCard extends StatefulWidget {
  final bool isDark;
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onPressed;
  final Color color;

  const HoverableActionCard({
    super.key,
    required this.isDark,
    required this.title,
    required this.description,
    required this.icon,
    required this.onPressed,
    this.color = Colors.blue,
  });

  @override
  State<HoverableActionCard> createState() => _HoverableActionCardState();
}

class _HoverableActionCardState extends State<HoverableActionCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          decoration: BoxDecoration(
            color: widget.isDark ? Colors.grey.shade800 : Colors.white.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: _isHovered 
                  ? widget.color.withValues(alpha: 0.5) 
                  : (widget.isDark ? Colors.white.withValues(alpha: 0.05) : Colors.transparent),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: _isHovered ? 0.15 : 0.05),
                offset: const Offset(0, 15),
                blurRadius: 30,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: widget.color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(widget.icon, size: 54, color: widget.color.withValues(alpha: 0.8)),
                ),
                const SizedBox(height: 24),
                Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.description,
                  style: TextStyle(
                    fontSize: 15,
                    color: widget.isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                GradientButton(
                  onPressed: widget.onPressed, 
                  text: widget.title.toUpperCase(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

