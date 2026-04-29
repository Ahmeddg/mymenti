import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mymenti/models/res.dart';
import '../../models/session.dart';
import '../../services/firestore_service.dart';
import '../../widgets/vibrant_elements.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter/services.dart';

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
    final firestoreService = Get.find<FirestoreService>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return StreamBuilder<Session?>(
      stream: firestoreService.streamSession(widget.sessionId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return const Scaffold(
            body: Center(child: Text('Session not found')),
          );
        }

        final session = snapshot.data!;
        final currentSlide = session.currentSlideIndex < session.slides.length
            ? session.slides[session.currentSlideIndex]
            : null;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Live Presentation',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
            ),
            backgroundColor: const Color(0xFF003D7A),
            foregroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => _endSession(firestoreService),
            ),
          ),
          body: VibrantBackground(
            seed: 5,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 1100;

                return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1380),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 4,
                                child: _buildSideColumn(
                                  session,
                                  firestoreService,
                                  isDark,
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                flex: 7,
                                child: _buildMainPanel(
                                  session,
                                  currentSlide,
                                  firestoreService,
                                  isDark,
                                ),
                              ),
                            ],
                          )
                        : SingleChildScrollView(
                            child: Column(
                              children: [
                                _buildTopSummary(session, isDark),
                                const SizedBox(height: 20),
                                _buildMainPanel(
                                  session,
                                  currentSlide,
                                  firestoreService,
                                  isDark,
                                ),
                                const SizedBox(height: 20),
                                _buildLeaderboard(session.id, firestoreService, isDark),
                                const SizedBox(height: 20),
                                _buildControls(session, firestoreService, isDark),
                              ],
                            ),
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    },
  );
}

  Widget _buildSideColumn(
    Session session,
    FirestoreService firestoreService,
    bool isDark,
  ) {
    return Column(
      children: [
        _buildTopSummary(session, isDark),
        const SizedBox(height: 20),
        _buildLeaderboard(session.id, firestoreService, isDark),
        const SizedBox(height: 20),
        _buildControls(session, firestoreService, isDark),
      ],
    );
  }

  Widget _buildTopSummary(Session session, bool isDark) {
    final progress = session.slides.isEmpty
        ? 0.0
        : (session.currentSlideIndex + 1) / session.slides.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 20,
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
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : const Color(0xFF003D7A),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0072FF), Color(0xFF00C6FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'JOIN CODE',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        session.code,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 34,
                          letterSpacing: 4,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: session.code));
                          Get.snackbar(
                            'Copied',
                            'Session code copied to clipboard',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: Colors.white.withValues(alpha: 0.9),
                            colorText: Colors.blue.shade900,
                            margin: const EdgeInsets.all(12),
                          );
                        },
                        icon: const Icon(Icons.copy, color: Colors.white, size: 20),
                        tooltip: 'Copy Code',
                      ),
                      const VerticalDivider(color: Colors.white24, width: 1),
                      IconButton(
                        onPressed: () => _showQRCodeDialog(session.code),
                        icon: const Icon(Icons.qr_code, color: Colors.white, size: 20),
                        tooltip: 'Show QR Code',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _buildStatTile(
                  'Status',
                  session.status.toUpperCase(),
                  Icons.play_circle_outline,
                  isDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatTile(
                  'Slides',
                  '${session.slides.length}',
                  Icons.stacked_bar_chart_outlined,
                  isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          LinearProgressIndicator(
            value: session.slides.isEmpty ? 0 : progress,
            minHeight: 10,
            borderRadius: BorderRadius.circular(12),
            backgroundColor:
                isDark ? Colors.white.withValues(alpha: 0.08) : Colors.blue.shade50,
            valueColor: const AlwaysStoppedAnimation(Color(0xFF0072FF)),
          ),
          const SizedBox(height: 10),
          Text(
            session.slides.isEmpty
                ? 'Add slides to begin'
                : 'Slide ${session.currentSlideIndex + 1} of ${session.slides.length}',
            style: TextStyle(
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatTile(
    String label,
    String value,
    IconData icon,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF5F8FC),
        borderRadius: BorderRadius.circular(18),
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

  Widget _buildMainPanel(
    Session session,
    dynamic currentSlide,
    FirestoreService firestoreService,
    bool isDark,
  ) {
    if (session.status == 'waiting') {
      return _buildAudienceGathering(session, firestoreService, isDark);
    }

    if (currentSlide == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey.shade900 : Colors.white,
          borderRadius: BorderRadius.circular(28),
        ),
        child: const Center(
          child: Text('Please add slides to your presentation'),
        ),
      );
    }

    return StreamBuilder<List<Res>>(
      stream: firestoreService.streamResponses(widget.sessionId, currentSlide.id),
      builder: (context, responseSnapshot) {
        final responses = responseSnapshot.data ?? [];

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey.shade900 : Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTypeTag(currentSlide.type),
                  const Spacer(),
                  _buildResponseCount(responses.length, isDark),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                currentSlide.question,
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : const Color(0xFF003D7A),
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 420,
                child: _buildResultsBody(currentSlide, responses, isDark),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildResponseCount(int count, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF5F8FC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        '$count responses',
        style: TextStyle(
          fontWeight: FontWeight.w800,
          color: isDark ? Colors.white : const Color(0xFF1F2937),
        ),
      ),
    );
  }

  Widget _buildLeaderboard(
    String sessionId,
    FirestoreService firestoreService,
    bool isDark,
  ) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: firestoreService.streamLeaderboard(sessionId),
      builder: (context, snapshot) {
        final leaderboard = snapshot.data ?? [];

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey.shade900 : Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Leaderboard',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : const Color(0xFF003D7A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Fast answers earn more points.',
                style: TextStyle(
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 16),
              if (leaderboard.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.04)
                        : const Color(0xFFF5F8FC),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    'Scores will appear as soon as participants start answering.',
                    style: TextStyle(
                      color: isDark ? Colors.grey.shade300 : Colors.grey.shade600,
                    ),
                  ),
                )
              else
                ...leaderboard.take(8).toList().asMap().entries.map((entry) {
                  final index = entry.key;
                  final player = entry.value;
                  return Padding(
                    padding: EdgeInsets.only(bottom: index == leaderboard.take(8).length - 1 ? 0 : 10),
                    child: _buildLeaderboardRow(
                      rank: index + 1,
                      name: player['name'] ?? 'Guest',
                      score: player['score'] ?? 0,
                      lastScore: player['lastScore'] ?? 0,
                      totalResponses: player['totalResponses'] ?? 0,
                      isDark: isDark,
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLeaderboardRow({
    required int rank,
    required String name,
    required int score,
    required int lastScore,
    required int totalResponses,
    required bool isDark,
  }) {
    final badgeColor = rank == 1
        ? const Color(0xFFF59E0B)
        : rank == 2
            ? const Color(0xFF94A3B8)
            : rank == 3
                ? const Color(0xFFB45309)
                : const Color(0xFF0072FF);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF5F8FC),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
                style: TextStyle(
                  color: badgeColor,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$totalResponses responses | last +$lastScore',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$score',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : const Color(0xFF003D7A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsBody(dynamic slide, List<Res> responses, bool isDark) {
    switch (slide.type) {
      case 'poll':
      case 'quiz':
        final options = List<String>.from(slide.options ?? []);
        return ListView.separated(
          itemCount: options.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final option = options[index];
            final votes = responses.where((response) => response.answer == option).length;
            final totalVotes = responses.length;
            return _buildOptionPreview(
              option,
              index,
              isDark,
              votes,
              totalVotes,
              isCorrect: slide.type == 'quiz' && option == slide.correctAnswer,
            );
          },
        );
      case 'open':
        return _buildOpenResponses(responses, isDark);
      case 'wordcloud':
        return _buildWordCloudResponses(responses, isDark);
      default:
        return const Center(child: Text('Unsupported slide type'));
    }
  }

  Widget _buildOpenResponses(List<Res> responses, bool isDark) {
    if (responses.isEmpty) {
      return _buildEmptyState(
        'Open responses will appear here as the audience answers.',
        Icons.chat_bubble_outline,
        isDark,
      );
    }

    return ListView.separated(
      itemCount: responses.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final response = responses[index];
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF5F8FC),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                response.userName,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: isDark ? Colors.white : const Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${response.answer}',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.45,
                  color: isDark ? Colors.grey.shade200 : const Color(0xFF374151),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWordCloudResponses(List<Res> responses, bool isDark) {
    if (responses.isEmpty) {
      return _buildEmptyState(
        'The word cloud will build as people submit their words.',
        Icons.cloud_outlined,
        isDark,
      );
    }

    final counts = <String, int>{};
    for (final response in responses) {
      final raw = '${response.answer}'.trim();
      if (raw.isEmpty) {
        continue;
      }
      final normalized = raw.toLowerCase();
      counts[normalized] = (counts[normalized] ?? 0) + 1;
    }

    final entries = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final maxCount = entries.isEmpty ? 1 : entries.first.value;

    return SingleChildScrollView(
      child: Wrap(
        spacing: 14,
        runSpacing: 14,
        children: entries.map((entry) {
          final emphasis = entry.value / maxCount;
          final fontSize = 16 + (emphasis * 18);
          return Container(
            padding: EdgeInsets.symmetric(
              horizontal: 14 + (emphasis * 8),
              vertical: 10 + (emphasis * 4),
            ),
            decoration: BoxDecoration(
              color: Color.lerp(
                const Color(0xFFFFEDD5),
                const Color(0xFFFF8A00).withValues(alpha: 0.22),
                emphasis,
              ),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '${entry.key}  ${entry.value}',
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF9A3412),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState(String message, IconData icon, bool isDark) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF5F8FC),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 46, color: const Color(0xFF0072FF)),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isDark ? Colors.grey.shade300 : Colors.grey.shade600,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls(
    Session session,
    FirestoreService firestoreService,
    bool isDark,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: session.status == 'waiting'
            ? GradientButton(
                onPressed: () async {
                  try {
                    await firestoreService.updateSessionStatus(session.id, 'active');
                  } catch (e) {
                    if (mounted) {
                      Get.snackbar(
                        'Error',
                        'Error starting session: $e',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: Colors.red.withValues(alpha: 0.1),
                      );
                    }
                  }
                },
                text: 'START PRESENTATION',
              )
            : Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: BorderedGradientButton(
                      onPressed: session.currentSlideIndex > 0
                          ? () => _previousSlide(firestoreService, session)
                          : null,
                      text: 'BACK',
                    ),
                  ),
                  const SizedBox(width: 10),
                  _buildLeaderboardToggle(session, firestoreService, isDark),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: GradientButton(
                      onPressed: session.currentSlideIndex < session.slides.length - 1
                          ? () => _nextSlide(firestoreService, session)
                          : () => _endSession(firestoreService),
                      text: session.currentSlideIndex < session.slides.length - 1
                          ? 'NEXT'
                          : 'FINISH',
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildLeaderboardToggle(Session session, FirestoreService service, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: session.showLeaderboard 
            ? const Color(0xFFFACC15).withValues(alpha: 0.2)
            : (isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: session.showLeaderboard ? const Color(0xFFFACC15) : Colors.transparent,
          width: 2,
        ),
      ),
      child: IconButton(
        icon: Icon(
          Icons.emoji_events_rounded,
          color: session.showLeaderboard ? const Color(0xFFCA8A04) : Colors.grey,
        ),
        onPressed: () => service.updateLeaderboardVisibility(session.id, !session.showLeaderboard),
        tooltip: 'Show Leaderboard to Audience',
      ),
    );
  }

  void _showQRCodeDialog(String code) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Container(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Scan to Join',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Colors.blue.shade900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Point your camera at this code to participate',
                style: TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: QrImageView(
                  data: 'https://mymenti.app/join/$code',
                  version: QrVersions.auto,
                  size: 240.0,
                  foregroundColor: Colors.blue.shade900,
                ),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  code,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 6,
                    color: Colors.blue.shade800,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () => Get.back(),
                child: const Text(
                  'CLOSE',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeTag(String type) {
    Color color;
    switch (type.toLowerCase()) {
      case 'poll':
        color = Colors.blue;
        break;
      case 'quiz':
        color = Colors.green;
        break;
      case 'wordcloud':
        color = Colors.orange;
        break;
      case 'open':
        color = Colors.purple;
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        type.toUpperCase(),
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w900,
          fontSize: 12,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildOptionPreview(
    String text,
    int index,
    bool isDark,
    int votes,
    int totalVotes, {
    bool isCorrect = false,
  }) {
    final percentage = totalVotes > 0 ? votes / totalVotes : 0.0;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800 : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isCorrect
              ? Colors.green.withValues(alpha: 0.35)
              : (isDark ? Colors.grey.shade700 : Colors.grey.shade200),
          width: 1.5,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percentage,
              child: Container(
                color: isCorrect
                    ? Colors.green.withValues(alpha: 0.15)
                    : (isDark
                        ? Colors.blue.withValues(alpha: 0.3)
                        : Colors.blue.withValues(alpha: 0.15)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0072FF).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      String.fromCharCode(65 + index),
                      style: const TextStyle(
                        color: Color(0xFF0072FF),
                        fontWeight: FontWeight.w900,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : const Color(0xFF1F2937),
                    ),
                  ),
                ),
                if (isCorrect)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Icon(Icons.verified_rounded, color: Colors.green.shade600),
                  ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$votes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                    Text(
                      '${(percentage * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _previousSlide(FirestoreService service, Session session) async {
    if (session.currentSlideIndex > 0) {
      await service.navigateToSlide(widget.sessionId, session.currentSlideIndex - 1);
    }
  }

  Future<void> _nextSlide(FirestoreService service, Session session) async {
    if (session.currentSlideIndex < session.slides.length - 1) {
      await service.navigateToSlide(widget.sessionId, session.currentSlideIndex + 1);
    }
  }

  Future<void> _endSession(FirestoreService service) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text(
          'End Live Session?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'All participants will be disconnected. You can view the final results in your dashboard.',
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text(
              'CANCEL',
              style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
            ),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text(
              'END SESSION',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      try {
        await service.updateSessionStatus(widget.sessionId, 'ended');
        if (mounted) {
          Get.offNamed('/leaderboard', arguments: {'sessionId': widget.sessionId});
        }
      } catch (e) {
        if (mounted) {
          Get.snackbar(
            'Error',
            'Error ending session: $e',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red.withValues(alpha: 0.1),
          );
        }
      }
    }
  }

  Widget _buildAudienceGathering(
    Session session,
    FirestoreService firestoreService,
    bool isDark,
  ) {
    return StreamBuilder<List<String>>(
      stream: firestoreService.streamParticipants(session.id),
      builder: (context, snapshot) {
        final participants = snapshot.data ?? [];
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey.shade900 : Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: isDark ? Colors.blue.withValues(alpha: 0.1) : Colors.blue.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.people_alt_outlined,
                  size: 80,
                  color: Color(0xFF0072FF),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'Waiting for audience to join...',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : const Color(0xFF003D7A),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '${participants.length} participant${participants.length == 1 ? '' : 's'} connected',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0072FF),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 260,
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: participants
                        .map((name) => _buildParticipantBadge(name, isDark))
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildParticipantBadge(String name, bool isDark) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey.shade800 : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: const Color(0xFF0072FF).withValues(alpha: 0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF0072FF).withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.person, size: 16, color: Color(0xFF0072FF)),
            const SizedBox(width: 8),
            Text(
              name,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF1F2937),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

