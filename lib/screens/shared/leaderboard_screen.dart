import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../widgets/vibrant_elements.dart';
import '../../models/session.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>;
    final String sessionId = args['sessionId'] as String;
    
    final firestoreService = Get.find<FirestoreService>();
    final authService = Get.find<AuthService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final currentUserUid = authService.currentUser?.uid;

    return Scaffold(
      body: StreamBuilder<Session?>(
        stream: firestoreService.streamSession(sessionId),
        builder: (context, sessionSnapshot) {
          if (sessionSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final session = sessionSnapshot.data;
          if (session == null) {
            return const Center(child: Text('Session not found'));
          }

          return StreamBuilder<List<Map<String, dynamic>>>(
            stream: firestoreService.streamLeaderboard(sessionId),
            builder: (context, leaderboardSnapshot) {
              if (leaderboardSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final leaderboard = leaderboardSnapshot.data ?? [];
              
              return VibrantBackground(
                seed: 9,
                child: SafeArea(
                  child: LeaderboardContent(
                    session: session,
                    leaderboard: leaderboard,
                    currentUserUid: currentUserUid,
                    isDark: isDark,
                    onBackup: () => Get.offAllNamed('/'),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }


}

class LeaderboardContent extends StatefulWidget {
  final Session session;
  final List<Map<String, dynamic>> leaderboard;
  final String? currentUserUid;
  final bool isDark;
  final VoidCallback? onBackup;

  const LeaderboardContent({
    super.key,
    required this.session,
    required this.leaderboard,
    required this.currentUserUid,
    required this.isDark,
    this.onBackup,
  });

  @override
  State<LeaderboardContent> createState() => _LeaderboardContentState();
}

class _LeaderboardContentState extends State<LeaderboardContent> with SingleTickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _itemKeys = {};
  late AnimationController _animController;

  @override
  void dispose() {
    _scrollController.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animController.forward();

    if (widget.currentUserUid != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToMe());
    }
  }

  void _scrollToMe() {
    if (widget.currentUserUid == null) return;
    final key = _itemKeys[widget.currentUserUid];
    if (key != null && key.currentContext != null) {
      Scrollable.ensureVisible(
        key.currentContext!,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    }
  }

  Widget _buildAvatar(String name, {double size = 40}) {
    final seed = name.replaceAll(' ', '+');
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.network(
          'https://api.dicebear.com/7.x/avataaars/png?seed=$seed&backgroundColor=b6e3f4,c0aede,d1d4f9',
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Center(
              child: SizedBox(
                width: size * 0.5,
                height: size * 0.5,
                child: const CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) => Center(
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: size * 0.4,
                color: Colors.blue,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            children: [
              _buildHeader(widget.session, widget.isDark),
              const SizedBox(height: 48),
              if (widget.leaderboard.isNotEmpty) ...[
                _buildPodium(widget.leaderboard, widget.isDark),
                const SizedBox(height: 60),
                _buildFinalStandings(widget.leaderboard, widget.currentUserUid, widget.isDark),
              ] else
                _buildEmptyState(widget.isDark),
              const SizedBox(height: 60),
              if (widget.onBackup != null)
                FadeTransition(
                  opacity: CurvedAnimation(parent: _animController, curve: const Interval(0.8, 1.0, curve: Curves.easeIn)),
                  child: GradientButton(
                    text: 'BACK TO HOME',
                    onPressed: widget.onBackup!,
                  ),
                ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Session session, bool isDark) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFACC15).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFFFACC15).withValues(alpha: 0.3), width: 1.5),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.emoji_events_rounded, color: Color(0xFFCA8A04), size: 20),
              SizedBox(width: 8),
              Text(
                'LIVE LEADERBOARD',
                style: TextStyle(
                  color: Color(0xFFCA8A04),
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          session.title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 42,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : const Color(0xFF003D7A),
            height: 1.1,
          ),
        ),
      ],
    );
  }

  Widget _buildPodium(List<Map<String, dynamic>> leaderboard, bool isDark) {
    final first = leaderboard.isNotEmpty ? leaderboard[0] : null;
    final second = leaderboard.length > 1 ? leaderboard[1] : null;
    final third = leaderboard.length > 2 ? leaderboard[2] : null;

    return Container(
      height: 480,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2nd Place
          if (second != null)
            Expanded(
              child: FadeTransition(
                opacity: CurvedAnimation(parent: _animController, curve: const Interval(0.2, 0.5)),
                child: _buildPodiumSpot(
                  name: second['name'] ?? 'Guest',
                  score: second['score'] ?? 0,
                  rank: 2,
                  height: 180,
                  color: const Color(0xFF94A3B8),
                  isDark: isDark,
                ),
              ),
            ),
          const SizedBox(width: 12),
          // 1st Place
          if (first != null)
            Expanded(
              child: FadeTransition(
                opacity: CurvedAnimation(parent: _animController, curve: const Interval(0.0, 0.4)),
                child: _buildPodiumSpot(
                  name: first['name'] ?? 'Guest',
                  score: first['score'] ?? 0,
                  rank: 1,
                  height: 260,
                  color: const Color(0xFFFACC15),
                  isDark: isDark,
                  isWinner: true,
                ),
              ),
            ),
          const SizedBox(width: 12),
          // 3rd Place
          if (third != null)
            Expanded(
              child: FadeTransition(
                opacity: CurvedAnimation(parent: _animController, curve: const Interval(0.3, 0.6)),
                child: _buildPodiumSpot(
                  name: third['name'] ?? 'Guest',
                  score: third['score'] ?? 0,
                  rank: 3,
                  height: 140,
                  color: const Color(0xFFB45309),
                  isDark: isDark,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPodiumSpot({
    required String name,
    required int score,
    required int rank,
    required double height,
    required Color color,
    required bool isDark,
    bool isWinner = false,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (isWinner)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(seconds: 1),
            curve: Curves.elasticOut,
            builder: (context, value, child) {
              return Transform.scale(scale: value, child: child);
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFACC15).withValues(alpha: 0.5),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.workspace_premium_rounded, size: 54, color: Color(0xFFFACC15)),
              ],
            ),
          )
        else
          Icon(
            rank == 2 ? Icons.military_tech : Icons.military_tech_outlined,
            size: 40,
            color: color,
          ),
        const SizedBox(height: 12),
        _buildAvatar(name, size: isWinner ? 80 : 60),
        const SizedBox(height: 12),
        Text(
          name,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: isWinner ? 20 : 16,
            fontWeight: FontWeight.w900,
            color: isDark ? Colors.white : const Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color, color.withValues(alpha: 0.7)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.4),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
              child: Container(
                color: Colors.white.withValues(alpha: 0.1),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '#$rank',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 32,
                        shadows: [Shadow(color: Colors.black26, offset: Offset(0, 2), blurRadius: 4)],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$score pts',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFinalStandings(List<Map<String, dynamic>> leaderboard, String? currentUserUid, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'RANKINGS',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
                letterSpacing: 1.5,
              ),
            ),
            Text(
              '${leaderboard.length} PARTICIPANTS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: leaderboard.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final player = leaderboard[index];
            final String id = player['id'] as String;
            final isMe = id == currentUserUid;
            
            _itemKeys.putIfAbsent(id, () => GlobalKey());
            
            final entryDelay = (index * 0.05).clamp(0.0, 0.4);
            
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: _animController,
                curve: Interval(0.4 + entryDelay, 0.7 + entryDelay, curve: Curves.easeIn),
              ),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.2),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: _animController,
                  curve: Interval(0.4 + entryDelay, 0.7 + entryDelay, curve: Curves.easeOutBack),
                )),
                child: _buildStandingRow(index + 1, player, isMe, isDark, _itemKeys[id]!),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStandingRow(int rank, Map<String, dynamic> player, bool isMe, bool isDark, GlobalKey key) {
    final name = player['name'] ?? 'Guest';
    final score = player['score'] ?? 0;
    
    return Container(
      key: key,
      decoration: BoxDecoration(
        color: isMe 
            ? const Color(0xFF0072FF).withValues(alpha: 0.1)
            : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white.withValues(alpha: 0.7)),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isMe 
              ? const Color(0xFF0072FF).withValues(alpha: 0.5)
              : (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.transparent),
          width: 2,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _getRankColor(rank).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      '$rank',
                      style: TextStyle(
                        color: _getRankColor(rank),
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                _buildAvatar(name, size: 44),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: isMe ? FontWeight.w900 : FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF1F2937),
                    ),
                  ),
                ),
                if (isMe)
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.8, end: 1.2),
                    duration: const Duration(seconds: 1),
                    curve: Curves.easeInOut,
                    builder: (context, value, child) {
                      return Transform.scale(scale: value, child: child);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF0072FF), Color(0xFF00C6FF)]),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [BoxShadow(color: const Color(0xFF0072FF).withValues(alpha: 0.3), blurRadius: 8)],
                      ),
                      child: const Text(
                        'YOU',
                        style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                      ),
                    ),
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$score',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: isDark ? const Color(0xFF00C6FF) : const Color(0xFF0072FF),
                      ),
                    ),
                    Text(
                      'PTS',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white30 : Colors.black26,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getRankColor(int rank) {
    if (rank == 1) return const Color(0xFFCA8A04);
    if (rank == 2) return const Color(0xFF64748B);
    if (rank == 3) return const Color(0xFF92400E);
    return const Color(0xFF0072FF);
  }

  Widget _buildEmptyState(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(60),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1), width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.people_alt_rounded, size: 80, color: isDark ? Colors.white24 : Colors.black12),
              ),
              const SizedBox(height: 32),
              Text(
                'Waiting for participants...',
                style: TextStyle(
                  color: isDark ? Colors.white70 : Colors.black54,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Scores will appear here once the first answer is submitted!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isDark ? Colors.white38 : Colors.black38,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

