import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/app/di/exports/lifecenter_models.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';

class LifeCenterScreen extends ConsumerStatefulWidget {
  const LifeCenterScreen({super.key});

  @override
  ConsumerState<LifeCenterScreen> createState() => _LifeCenterScreenState();
}

class _LifeCenterScreenState extends ConsumerState<LifeCenterScreen> {
  final _textController = TextEditingController();
  String? _selectedCategory;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(lifeCenterDateProvider);
    final alignment = ref.watch(alignmentScoreProvider(date));
    final entries = ref.watch(lifeCenterEntriesProvider(date));

    return GlassScreenScaffold(
      title: 'Life Center',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Alignment Score Overview ──────────────────────
            GlassSection(
              child: Column(
                children: [
                  const Text(
                    'DAILY ALIGNMENT',
                    style: TextStyle(
                      color: Color(0xFF8A887F),
                      fontSize: 10,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _AlignmentRing(score: alignment.score),
                  const SizedBox(height: 16),
                  // Score breakdown
                  _buildScoreRow('Education', alignment.educationScore,
                      Colors.orangeAccent),
                  _buildScoreRow(
                      'Health', alignment.healthScore, Colors.greenAccent),
                  _buildScoreRow(
                      'Finance', alignment.financeScore, Colors.blueAccent),
                  _buildScoreRow('Life Center', alignment.lifeCenterScore,
                      Colors.purpleAccent),
                  _buildScoreRow(
                      'Sleep', alignment.sleepScore, Color(0xFF6B8E5A)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.auto_awesome,
                            color: Colors.purpleAccent, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            alignment.suggestion,
                            style: const TextStyle(
                              color: Color(0xFF5C5A53),
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Log Entry Section ────────────────────────────
            GlassSection(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'What did you do today for your long-term goals?',
                    style: TextStyle(
                      color: Color(0xFF5C5A53),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _textController,
                    maxLines: 4,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText:
                          'e.g. Studied 2 hours for exam, sent 3 job applications...',
                      hintStyle: TextStyle(
                          color: Colors.white.withValues(alpha: 0.2),
                          fontSize: 13),
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: 0.05),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Category chips
                  const Text('Category',
                      style: TextStyle(
                          color: Color(0xFF8A887F),
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: LifeCenterCategories.all.map((cat) {
                      final selected = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected
                                ? Colors.purpleAccent.withValues(alpha: 0.15)
                                : Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: selected
                                  ? Colors.purpleAccent.withValues(alpha: 0.4)
                                  : Colors.white.withValues(alpha: 0.1),
                            ),
                          ),
                          child: Text(
                            LifeCenterCategories.label(cat),
                            style: TextStyle(
                              color: selected
                                  ? Colors.purpleAccent
                                  : Color(0xFF8A887F),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _addEntry,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add Entry'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.purpleAccent.withValues(alpha: 0.2),
                        foregroundColor: Colors.purpleAccent,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(
                            color: Colors.purpleAccent.withValues(alpha: 0.3)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ── Today's entries ──────────────────────────────
            if (entries.isNotEmpty) ...[
              Text(
                "TODAY'S ENTRIES (${entries.length})",
                style: const TextStyle(
                  color: Color(0xFF8A887F),
                  fontSize: 11,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              ...entries.map(_buildEntryRow),
            ] else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'No entries yet today. Reflect on your progress.',
                    style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                        fontSize: 13),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreRow(String label, double value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(label,
                style: const TextStyle(color: Color(0xFF8A887F), fontSize: 11)),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value.clamp(0.0, 1.0),
                backgroundColor: Colors.white.withValues(alpha: 0.06),
                valueColor:
                    AlwaysStoppedAnimation<Color>(color.withValues(alpha: 0.7)),
                minHeight: 6,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 32,
            child: Text(
              '${(value * 100).round()}%',
              textAlign: TextAlign.right,
              style: TextStyle(
                  color: color.withValues(alpha: 0.8),
                  fontSize: 10,
                  fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEntryRow(LifeCenterEntry entry) {
    final time =
        '${entry.createdAt.hour.toString().padLeft(2, '0')}:${entry.createdAt.minute.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GlassSection(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.check_circle_outline,
                color: Colors.purpleAccent.withValues(alpha: 0.6), size: 16),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(entry.text,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 13)),
                  if (entry.category != null)
                    Text(
                      LifeCenterCategories.label(entry.category!),
                      style: const TextStyle(
                          color: Colors.purpleAccent, fontSize: 10),
                    ),
                ],
              ),
            ),
            Text(time,
                style: const TextStyle(color: Colors.white30, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  void _addEntry() {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Write something about your progress'),
          backgroundColor: Colors.redAccent.withValues(alpha: 0.8),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final date = ref.read(lifeCenterDateProvider);
    final entry = LifeCenterEntry(
      date: date,
      text: text,
      category: _selectedCategory,
    );

    ref.read(lifeCenterEntriesProvider(date).notifier).addEntry(entry);

    _textController.clear();
    setState(() => _selectedCategory = null);
  }
}

// ─── Alignment Ring Widget ───────────────────────────────────────

class _AlignmentRing extends StatelessWidget {
  final int score;
  const _AlignmentRing({required this.score});

  @override
  Widget build(BuildContext context) {
    final fraction = (score / 100).clamp(0.0, 1.0);
    final color = _scoreColor(score);

    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: CircularProgressIndicator(
              value: fraction,
              strokeWidth: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$score',
                style: TextStyle(
                  color: color,
                  fontSize: 36,
                  fontWeight: FontWeight.w300,
                  height: 1,
                ),
              ),
              const Text(
                '/ 100',
                style: TextStyle(color: Colors.white30, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _scoreColor(int s) {
    if (s >= 80) return Colors.greenAccent;
    if (s >= 60) return Colors.blueAccent;
    if (s >= 40) return Colors.orangeAccent;
    return Colors.redAccent;
  }
}
