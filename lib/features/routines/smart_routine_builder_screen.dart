import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/ai_routine_suggester.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/routines/new` — Smart Routine Builder.
///
/// Single-screen flow for creating a custom routine without a template.
/// Sequence (top → bottom, one scroll):
///   1. Name (text)
///   2. Module (chip row — health / life / education / finance)
///   3. Frequency type (segmented — daily | weekly_specific_days)
///   4. Specific days (weekday chips — only when "weekly_specific_days")
///   5. Frequency description (free text, auto-suggested from type)
///   6. Critical toggle (gün boyu must-do)
///   7. Streak type (Gentler / Strict)
///   8. Save → [RoutineRepository.createCustom] → pop back
///
/// Follows the Daylio-fast / Habitify-rich pattern from the competitor
/// research: every decision is on one screen, no multi-step wizard.
class SmartRoutineBuilderScreen extends ConsumerStatefulWidget {
  const SmartRoutineBuilderScreen({super.key});

  @override
  ConsumerState<SmartRoutineBuilderScreen> createState() =>
      _SmartRoutineBuilderScreenState();
}

class _SmartRoutineBuilderScreenState
    extends ConsumerState<SmartRoutineBuilderScreen> {
  final _nameController = TextEditingController();
  final _frequencyController = TextEditingController(text: 'Her gün');
  String _moduleType = 'life';
  String _frequencyType = 'daily';
  final Set<int> _specificDays = <int>{}; // Mon=1 .. Sun=7
  bool _critical = false;
  bool _kindStreak = true; // flexible by default
  bool _saving = false;

  static const _modules = [
    ('life', 'Yaşam', Icons.spa_outlined),
    ('health', 'Sağlık', Icons.favorite_outline),
    ('education', 'Eğitim', Icons.menu_book_outlined),
    ('finance', 'Finans', Icons.savings_outlined),
  ];

  static const _weekdays = [
    (1, 'Pzt'),
    (2, 'Sal'),
    (3, 'Çar'),
    (4, 'Per'),
    (5, 'Cum'),
    (6, 'Cmt'),
    (7, 'Paz'),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _frequencyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Rutinin bir adı olmalı'),
      ));
      return;
    }
    if (_frequencyType == 'weekly_specific_days' && _specificDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('En az bir gün seç'),
      ));
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(routineRepositoryProvider).createCustom(
            name: name,
            moduleType: _moduleType,
            frequency: _frequencyController.text.trim().isEmpty
                ? (_frequencyType == 'daily' ? 'Her gün' : 'Haftada belirli günler')
                : _frequencyController.text.trim(),
            frequencyType: _frequencyType,
            specificDays: _specificDays.toList()..sort(),
            critical: _critical,
            streakType: _kindStreak ? 'flexible' : 'strict',
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('✓ "$name" rutini oluşturuldu'),
      ));
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: LifeTokens.danger,
        content: Text('Kaydedilemedi: $e'),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: const LifeTopBar(leftLabel: 'Yeni Rutin'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
        children: [
          Text('Sıfırdan rutin',
              style: LifeType.h1(context).copyWith(fontSize: 26)),
          const SizedBox(height: 6),
          Text(
            'Bir şablon yerine kendi yapındakini ekle. Her şey tek ekranda.',
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space5),

          // 1. Name
          _SectionLabel('Adı'),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration(context, 'örn. Sabah 10 dk meditasyon'),
            style: LifeType.body(context),
            autofocus: true,
            onChanged: (_) => setState(() {}), // refresh AI suggestion
          ),
          // AI mentor suggestion (live, rule-based — Gemini swap in faz 1.4.1)
          Builder(builder: (ctx) {
            final suggestion = ref
                .read(aiRoutineSuggesterProvider)
                .suggest(
                  name: _nameController.text,
                  moduleType: _moduleType,
                  frequencyType: _frequencyType,
                );
            if (suggestion == null) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _SuggestionCard(suggestion: suggestion),
            );
          }),
          const SizedBox(height: LifeTokens.space5),

          // 2. Module
          _SectionLabel('Hangi alan?'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _modules.map((m) {
              final selected = m.$1 == _moduleType;
              return _Chip(
                label: m.$2,
                icon: m.$3,
                selected: selected,
                onTap: () => setState(() => _moduleType = m.$1),
              );
            }).toList(),
          ),
          const SizedBox(height: LifeTokens.space5),

          // 3. Frequency type
          _SectionLabel('Sıklık'),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: _SegmentBtn(
                label: 'Her gün',
                selected: _frequencyType == 'daily',
                onTap: () {
                  setState(() {
                    _frequencyType = 'daily';
                    _specificDays.clear();
                    if (_frequencyController.text.trim() == 'Haftada belirli günler') {
                      _frequencyController.text = 'Her gün';
                    }
                  });
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SegmentBtn(
                label: 'Belirli günler',
                selected: _frequencyType == 'weekly_specific_days',
                onTap: () {
                  setState(() {
                    _frequencyType = 'weekly_specific_days';
                    if (_frequencyController.text.trim() == 'Her gün') {
                      _frequencyController.text = 'Haftada belirli günler';
                    }
                  });
                },
              ),
            ),
          ]),
          if (_frequencyType == 'weekly_specific_days') ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _weekdays.map((d) {
                final selected = _specificDays.contains(d.$1);
                return _DayChip(
                  label: d.$2,
                  selected: selected,
                  onTap: () => setState(() {
                    if (selected) {
                      _specificDays.remove(d.$1);
                    } else {
                      _specificDays.add(d.$1);
                    }
                  }),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: LifeTokens.space5),

          // 4. Frequency description (free text)
          _SectionLabel('Açıklama (opsiyonel)'),
          const SizedBox(height: 8),
          TextField(
            controller: _frequencyController,
            decoration:
                _inputDecoration(context, 'örn. Her gün uyanır uyanmaz'),
            style: LifeType.body(context),
          ),
          const SizedBox(height: LifeTokens.space5),

          // 5. Critical toggle
          _SwitchRow(
            label: 'Kritik rutin',
            sub: 'Bu rutini atlamak güne "yarıda" puanı verir',
            value: _critical,
            onChanged: (v) => setState(() => _critical = v),
          ),

          // 6. Streak type
          _SwitchRow(
            label: 'Nazik streak',
            sub: 'Açık: 1 atlama serbest. Kapalı: sıkı, tek miss streak sıfırlar.',
            value: _kindStreak,
            onChanged: (v) => setState(() => _kindStreak = v),
          ),

          const SizedBox(height: LifeTokens.space5),

          // 7. Save
          ElevatedButton(
            onPressed: _saving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: LifeTokens.accent,
              foregroundColor: LifeTokens.bgPrimary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: _saving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  )
                : Text(
                    'Rutini Kaydet',
                    style: LifeType.body(context).copyWith(
                      color: LifeTokens.bgPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          Text(
            'Bildirim ve tracker bağlantısı sonraki güncellemede gelecek.',
            style: LifeType.caption(context).copyWith(
                color: LifeTokens.inkSecondary, fontStyle: FontStyle.italic),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(BuildContext ctx, String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: LifeType.body(ctx).copyWith(color: LifeTokens.inkSecondary),
      filled: true,
      fillColor: LifeTokens.accentSoft.withValues(alpha: 0.35),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}

// ─── Local widgets ────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: LifeType.caption(context).copyWith(
        letterSpacing: 1.2,
        fontWeight: FontWeight.w600,
        fontSize: 11,
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _Chip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? LifeTokens.accent : LifeTokens.accentSoft.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 16,
                color: selected ? LifeTokens.bgPrimary : LifeTokens.inkPrimary),
            const SizedBox(width: 6),
            Text(
              label,
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color:
                    selected ? LifeTokens.bgPrimary : LifeTokens.inkPrimary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _SegmentBtn({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? LifeTokens.accent : LifeTokens.accentSoft.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: LifeType.body(context).copyWith(
            color: selected ? LifeTokens.bgPrimary : LifeTokens.inkPrimary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _DayChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: selected
              ? LifeTokens.accent
              : LifeTokens.accentSoft.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(22),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: LifeType.caption(context).copyWith(
            color: selected ? LifeTokens.bgPrimary : LifeTokens.inkPrimary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  final RoutineSuggestion suggestion;
  const _SuggestionCard({required this.suggestion});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: LifeTokens.accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
            color: LifeTokens.accent.withValues(alpha: 0.35), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.auto_awesome,
              color: LifeTokens.accent.withValues(alpha: 0.9), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  suggestion.headline,
                  style: LifeType.body(context).copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: LifeTokens.accent,
                  ),
                ),
                if (suggestion.rationale != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    suggestion.rationale!,
                    style: LifeType.caption(context).copyWith(fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final String label;
  final String sub;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SwitchRow({
    required this.label,
    required this.sub,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: LifeType.body(context).copyWith(
                      fontWeight: FontWeight.w500,
                      fontSize: 15,
                    )),
                const SizedBox(height: 2),
                Text(sub,
                    style: LifeType.caption(context)
                        .copyWith(color: LifeTokens.inkSecondary)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: LifeTokens.accent,
          ),
        ],
      ),
    );
  }
}
