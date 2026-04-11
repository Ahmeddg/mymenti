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

class _LeaderboardContentState extends State<LeaderboardContent> {
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _itemKeys = {};

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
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
                GradientButton(
                  text: 'BACK TO HOME',
                  onPressed: widget.onBackup!,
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
            color: const Color(0xFFFACC15).withOpacity(0.15),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: const Color(0xFFFACC15).withOpacity(0.3), width: 1.5),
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
      height: 340,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // 2nd Place
          if (second != null)
            Expanded(
              child: _buildPodiumSpot(
                name: second['name'] ?? 'Guest',
                score: second['score'] ?? 0,
                rank: 2,
                height: 160,
                color: const Color(0xFF94A3B8),
                isDark: isDark,
              ),
            ),
          const SizedBox(width: 12),
          // 1st Place
          if (first != null)
            Expanded(
              child: _buildPodiumSpot(
                name: first['name'] ?? 'Guest',
                score: first['score'] ?? 0,
                rank: 1,
                height: 220,
                color: const Color(0xFFFACC15),
                isDark: isDark,
                isWinner: true,
              ),
            ),
          const SizedBox(width: 12),
          // 3rd Place
          if (third != null)
            Expanded(
              child: _buildPodiumSpot(
                name: third['name'] ?? 'Guest',
                score: third['score'] ?? 0,
                rank: 3,
                height: 120,
                color: const Color(0xFFB45309),
                isDark: isDark,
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
            child: const Icon(Icons.workspace_premium_rounded, size: 48, color: Color(0xFFFACC15)),
          ),
        const SizedBox(height: 8),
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
              colors: [color, color.withOpacity(0.7)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '#$rank',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 32,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$score pts',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFinalStandings(List<Map<String, dynamic>> leaderboard, String? currentUserUid, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
            
            return _buildStandingRow(index + 1, player, isMe, isDark, _itemKeys[id]!);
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
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isMe 
            ? const Color(0xFF0072FF).withOpacity(0.12)
            : (isDark ? Colors.grey.shade900.withOpacity(0.6) : Colors.white),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isMe 
              ? const Color(0xFF0072FF).withOpacity(0.4)
              : (isDark ? Colors.white.withOpacity(0.05) : Colors.transparent),
          width: 2,
        ),
        boxShadow: [
          if (!isMe)
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: _getRankColor(rank).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
                style: TextStyle(
                  color: _getRankColor(rank),
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
            ),
          ),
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
            Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF0072FF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'YOU',
                style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          Text(
            '$score pts',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: isDark ? const Color(0xFF00C6FF) : const Color(0xFF0072FF),
            ),
          ),
        ],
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
      padding: const EdgeInsets.all(48),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        children: [
          Icon(Icons.people_outline, size: 64, color: isDark ? Colors.grey.shade700 : Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'No participants joined this session.',
            style: TextStyle(
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
