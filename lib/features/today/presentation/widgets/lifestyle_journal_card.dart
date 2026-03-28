import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/today/data/repositories/lifestyle_repository.dart';
import 'package:lifeos/features/today/domain/models/lifestyle_factor_model.dart';
import 'package:lifeos/features/today/presentation/screens/lifestyle_journal_screen.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// Compact lifestyle journal card for the Today screen.
/// Shows quick icons summarising today's lifestyle factors.
/// Taps through to the full LifestyleJournalScreen.
class LifestyleJournalCard extends ConsumerWidget {
  const LifestyleJournalCard({super.key});

  static const _repo = LifestyleRepository();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = _repo.getToday();

    return GlassCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
            builder: (_) => const LifestyleJournalScreen()),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Row(
            children: [
              Icon(Icons.auto_stories_outlined,
                  color: GlassTheme.accentOrange, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Lifestyle Journal',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.white38, size: 20),
            ],
          ),

          const SizedBox(height: 12),

          if (today != null)
            _buildFactorSummary(today)
          else
            const Text(
              'Tap to log today\'s lifestyle factors',
              style: TextStyle(color: Colors.white38, fontSize: 13),
            ),
        ],
      ),
    );
  }

  Widget _buildFactorSummary(LifestyleFactor f) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        _factorChip('\u{2615}', 'x${f.caffeineCups}', f.caffeineCups > 0),
        _factorChip(
            '\u{1F377}',
            'x${f.alcoholUnits.toStringAsFixed(0)}',
            f.alcoholUnits > 0),
        _factorChip('\u{1F4F1}', _fmtMin(f.screenTimeMinutes),
            f.screenTimeMinutes > 0),
        _factorChip(
            '\u{1F333}', _fmtMin(f.outdoorMinutes), f.outdoorMinutes > 0),
        _factorChip('\u{1F465}', 'x${f.socialInteractions}',
            f.socialInteractions > 0),
        _factorChip(_stressEmoji(f.stressLevel), '${f.stressLevel}/10', true),
      ],
    );
  }

  Widget _factorChip(String emoji, String text, bool active) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: active
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: active ? Colors.white70 : Colors.white30,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _fmtMin(int minutes) {
    if (minutes < 60) return '${minutes}m';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    return m > 0 ? '${h}h${m}m' : '${h}h';
  }

  String _stressEmoji(int level) {
    if (level <= 2) return '\u{1F60C}';
    if (level <= 4) return '\u{1F610}';
    if (level <= 6) return '\u{1F61F}';
    if (level <= 8) return '\u{1F623}';
    return '\u{1F525}';
  }
}
