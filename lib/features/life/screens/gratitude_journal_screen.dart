import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/life/domain/services/reflection_prompt_service.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// Full-screen gratitude journal — daily prompt + 3 entries + reflection +
/// 7-day streak strip + scrollable history. Themed for both Night Pulse (dark)
/// and LUMINA (light).
class GratitudeJournalScreen extends ConsumerStatefulWidget {
  const GratitudeJournalScreen({super.key});

  @override
  ConsumerState<GratitudeJournalScreen> createState() =>
      _GratitudeJournalScreenState();
}

class _GratitudeJournalScreenState
    extends ConsumerState<GratitudeJournalScreen> {
  final List<TextEditingController> _items = List.generate(
    3,
    (_) => TextEditingController(),
  );
  final TextEditingController _reflection = TextEditingController();
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _hydrateToday();
  }

  void _hydrateToday() {
    final dateKey = DateTime.now().toIso8601String().split('T')[0];
    final notes = HiveService.readDailyNotes();
    final today = notes.firstWhere(
      (n) => n['dateKey'] == dateKey,
      orElse: () => <String, dynamic>{},
    );
    final List<dynamic>? items = today['gratitudeItems'] as List?;
    if (items != null) {
      for (var i = 0; i < items.length && i < 3; i++) {
        _items[i].text = items[i]?.toString() ?? '';
      }
    }
    final r = today['reflectionResponse'];
    if (r is String) {
      _reflection.text = r;
    }
  }

  @override
  void dispose() {
    for (final c in _items) {
      c.dispose();
    }
    _reflection.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final dateKey = DateTime.now().toIso8601String().split('T')[0];
    final values = _items.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();

    final existing = HiveService.readDailyNotes();
    final today = existing.firstWhere(
      (n) => n['dateKey'] == dateKey,
      orElse: () => <String, dynamic>{'dateKey': dateKey, 'note': ''},
    );

    today['gratitudeItems'] = values;
    today['reflectionResponse'] = _reflection.text.trim();
    today['reflectionDate'] = DateTime.now().toIso8601String();

    final noteText = [
      if (values.isNotEmpty) 'Grateful for: ${values.join(', ')}',
      if (_reflection.text.trim().isNotEmpty) _reflection.text.trim(),
    ].join('\n');

    await HiveService.writeDailyNoteRaw(
      dateKey: dateKey,
      note: noteText,
      updatedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
    );

    if (mounted) {
      setState(() => _saved = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Şükran kaydedildi ✓')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const promptService = ReflectionPromptService();
    final prompt = promptService.gratitudePrompt(DateTime.now());
    final history = _loadHistory();

    final bg = isDark ? GlassTheme.bgPrimary : GlassTheme.lightBg;
    final fg = isDark ? Colors.white : GlassTheme.lightOnSurface;
    final muted = isDark ? Colors.white60 : GlassTheme.lightOnSurfaceVariant;
    final accent =
        isDark ? GlassTheme.primary : GlassTheme.lightPrimary;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: fg),
          tooltip: 'Geri',
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Gratitude Journal',
          style: TextStyle(
            color: fg,
            fontWeight: FontWeight.w700,
            fontSize: 18,
            letterSpacing: 1.2,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Streak strip
            _StreakStrip(
              dates: history.map((h) => h.dateKey).toSet(),
              accent: accent,
              muted: muted,
            ),
            const SizedBox(height: 24),

            // Today prompt
            Text(
              'BUGÜNÜN PROMPTU',
              style: TextStyle(
                color: muted,
                fontSize: 11,
                letterSpacing: 2,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              prompt,
              style: TextStyle(
                color: fg,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 24),

            // 3 gratitude items
            for (var i = 0; i < 3; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _GratitudeField(
                  number: i + 1,
                  controller: _items[i],
                  isDark: isDark,
                  accent: accent,
                ),
              ),

            const SizedBox(height: 16),

            // Reflection
            Text(
              'REFLECTION',
              style: TextStyle(
                color: muted,
                fontSize: 11,
                letterSpacing: 2,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _reflection,
              maxLines: 4,
              style: TextStyle(color: fg, fontSize: 15),
              decoration: InputDecoration(
                hintText: 'Bugün hakkında düşüncelerin...',
                hintStyle: TextStyle(color: muted),
                filled: true,
                fillColor: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.white,
                contentPadding: const EdgeInsets.all(14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: isDark
                      ? BorderSide.none
                      : BorderSide(color: GlassTheme.lightOutlineVariant),
                ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: _save,
                icon: Icon(_saved ? Icons.check_circle : Icons.bookmark_add),
                label: Text(_saved ? 'KAYDEDİLDİ' : 'KAYDET'),
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: isDark ? Colors.black : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            // History
            if (history.isNotEmpty) ...[
              Text(
                'GEÇMİŞ',
                style: TextStyle(
                  color: muted,
                  fontSize: 11,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              for (final entry in history)
                _HistoryTile(
                  entry: entry,
                  isDark: isDark,
                  fg: fg,
                  muted: muted,
                ),
            ],
          ],
        ),
      ),
    );
  }

  List<_GratitudeEntry> _loadHistory() {
    final notes = HiveService.readDailyNotes();
    final entries = <_GratitudeEntry>[];
    for (final n in notes) {
      final items = n['gratitudeItems'] as List?;
      if (items != null && items.isNotEmpty) {
        entries.add(_GratitudeEntry(
          dateKey: n['dateKey'] as String? ?? '',
          items: items.map((e) => e.toString()).toList(),
          reflection: (n['reflectionResponse'] as String?) ?? '',
        ));
      }
    }
    entries.sort((a, b) => b.dateKey.compareTo(a.dateKey));
    return entries.take(30).toList();
  }
}

class _GratitudeEntry {
  final String dateKey;
  final List<String> items;
  final String reflection;
  _GratitudeEntry({
    required this.dateKey,
    required this.items,
    required this.reflection,
  });
}

class _GratitudeField extends StatelessWidget {
  final int number;
  final TextEditingController controller;
  final bool isDark;
  final Color accent;

  const _GratitudeField({
    required this.number,
    required this.controller,
    required this.isDark,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : GlassTheme.lightOutlineVariant,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              style: TextStyle(
                color: isDark ? Colors.white : GlassTheme.lightOnSurface,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Şükran duyduğum...',
                hintStyle: TextStyle(
                  color: isDark
                      ? Colors.white24
                      : GlassTheme.lightOnSurfaceVariant.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StreakStrip extends StatelessWidget {
  final Set<String> dates;
  final Color accent;
  final Color muted;
  const _StreakStrip({
    required this.dates,
    required this.accent,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    return Row(
      children: List.generate(7, (i) {
        final d = today.subtract(Duration(days: 6 - i));
        final key = d.toIso8601String().split('T')[0];
        final filled = dates.contains(key);
        const labels = ['P', 'S', 'Ç', 'P', 'C', 'C', 'P'];
        return Expanded(
          child: Column(
            children: [
              Text(
                labels[d.weekday - 1],
                style: TextStyle(color: muted, fontSize: 11),
              ),
              const SizedBox(height: 6),
              Container(
                height: 36,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: filled
                      ? accent.withValues(alpha: 0.25)
                      : muted.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: filled ? accent : muted.withValues(alpha: 0.2),
                    width: filled ? 1.5 : 1,
                  ),
                ),
                alignment: Alignment.center,
                child: filled
                    ? Icon(Icons.favorite, color: accent, size: 16)
                    : null,
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final _GratitudeEntry entry;
  final bool isDark;
  final Color fg;
  final Color muted;
  const _HistoryTile({
    required this.entry,
    required this.isDark,
    required this.fg,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : GlassTheme.lightOutlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            entry.dateKey,
            style: TextStyle(
              color: muted,
              fontSize: 11,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          for (final item in entry.items)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '• $item',
                style: TextStyle(color: fg, fontSize: 14),
              ),
            ),
          if (entry.reflection.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              entry.reflection,
              style: TextStyle(
                color: muted,
                fontSize: 13,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
