import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/services/weekly_digest_provider.dart';
import 'package:lifeos/core/services/weekly_digest_service.dart';

// ─── WEEKLY DIGEST CARD ──────────────────────────────────────────────────────

class WeeklyDigestCard extends ConsumerStatefulWidget {
  const WeeklyDigestCard({super.key});

  @override
  ConsumerState<WeeklyDigestCard> createState() => _WeeklyDigestCardState();
}

class _WeeklyDigestCardState extends ConsumerState<WeeklyDigestCard>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late final AnimationController _controller;
  late final Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _expanded = !_expanded;
      if (_expanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final digestAsync = ref.watch(weeklyDigestProvider);

    return digestAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (digest) {
        if (digest.overallScore == 0 && digest.highlights.isEmpty) {
          return const SizedBox.shrink();
        }
        return _buildCard(context, digest);
      },
    );
  }

  Widget _buildCard(BuildContext context, WeeklyDigest digest) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: GestureDetector(
            onTap: _toggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.1),
                  width: 1,
                ),
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.12),
                    Colors.white.withValues(alpha: 0.06),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 24,
                    spreadRadius: -4,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ─── HEADER ──────────────────────────────────────────
                  _buildHeader(digest),
                  const SizedBox(height: 16),

                  // ─── COMPACT: Score + Summary ────────────────────────
                  _buildScoreRow(digest),
                  const SizedBox(height: 12),
                  Text(
                    digest.aiSummary,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 13,
                      height: 1.5,
                    ),
                    maxLines: _expanded ? 10 : 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // ─── EXPANDED CONTENT ────────────────────────────────
                  SizeTransition(
                    sizeFactor: _expandAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        const Divider(color: Colors.white10),
                        const SizedBox(height: 16),

                        // Highlights
                        if (digest.highlights.isNotEmpty) ...[
                          Text(
                            'ONE CIKANLAR',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...digest.highlights
                              .map((h) => _buildHighlightRow(h)),
                          const SizedBox(height: 16),
                        ],

                        // Correlations
                        if (digest.topCorrelations.isNotEmpty) ...[
                          Text(
                            'ILISKILER',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...digest.topCorrelations
                              .map((c) => _buildCorrelationRow(c)),
                        ],

                        // Streak
                        if (digest.streakDays > 0) ...[
                          const SizedBox(height: 16),
                          _buildStreakRow(digest.streakDays),
                        ],
                      ],
                    ),
                  ),

                  // ─── EXPAND INDICATOR ────────────────────────────────
                  const SizedBox(height: 8),
                  Center(
                    child: AnimatedRotation(
                      turns: _expanded ? 0.5 : 0,
                      duration: const Duration(milliseconds: 300),
                      child: Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.white.withValues(alpha: 0.3),
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── SUB-WIDGETS ──────────────────────────────────────────────────────────

  Widget _buildHeader(WeeklyDigest digest) {
    final dateRange =
        '${_formatDate(digest.weekStart)} - ${_formatDate(digest.weekEnd)}';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(
              Icons.auto_awesome,
              color: Colors.amberAccent.withValues(alpha: 0.8),
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(
              'HAFTALIK OZET',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
        Text(
          dateRange,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.35),
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildScoreRow(WeeklyDigest digest) {
    final trendIcon = digest.trendDirection == 'up'
        ? Icons.trending_up
        : digest.trendDirection == 'down'
            ? Icons.trending_down
            : Icons.trending_flat;
    final trendColor = digest.trendDirection == 'up'
        ? const Color(0xFF4AF2A1)
        : digest.trendDirection == 'down'
            ? const Color(0xFFFF5252)
            : Colors.white54;
    final trendText = digest.scoreTrend >= 0
        ? '+${digest.scoreTrend.toStringAsFixed(1)}'
        : digest.scoreTrend.toStringAsFixed(1);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          digest.overallScore.toStringAsFixed(0),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 40,
            fontWeight: FontWeight.w200,
            height: 1,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(width: 4),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            '/100',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.4),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: trendColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: trendColor.withValues(alpha: 0.3),
              width: 0.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(trendIcon, color: trendColor, size: 14),
              const SizedBox(width: 4),
              Text(
                trendText,
                style: TextStyle(
                  color: trendColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHighlightRow(DigestHighlight highlight) {
    final (Color color, IconData icon) = switch (highlight.type) {
      HighlightType.improvement => (const Color(0xFF4AF2A1), Icons.arrow_upward),
      HighlightType.decline => (const Color(0xFFFF5252), Icons.arrow_downward),
      HighlightType.achievement => (const Color(0xFFFFD700), Icons.emoji_events),
      HighlightType.warning => (const Color(0xFFFF9800), Icons.warning_amber),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 14),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  highlight.title,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  highlight.description,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorrelationRow(String correlation) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.only(top: 5),
            decoration: BoxDecoration(
              color: Colors.cyanAccent.withValues(alpha: 0.6),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              correlation,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.6),
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakRow(int days) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amberAccent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.amberAccent.withValues(alpha: 0.15),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.local_fire_department,
            color: Colors.amberAccent.withValues(alpha: 0.8),
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            '$days gun ust uste aktif',
            style: TextStyle(
              color: Colors.amberAccent.withValues(alpha: 0.8),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ─── FORMAT HELPERS ───────────────────────────────────────────────────────

  static String _formatDate(DateTime date) {
    const months = [
      'Oca', 'Sub', 'Mar', 'Nis', 'May', 'Haz',
      'Tem', 'Agu', 'Eyl', 'Eki', 'Kas', 'Ara',
    ];
    return '${date.day} ${months[date.month - 1]}';
  }
}
