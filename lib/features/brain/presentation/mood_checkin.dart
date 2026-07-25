// lib/features/mood/presentation/mood_checkin.dart
//
// Günlük Mood + Enerji Check-in.
// Tasarım sistemine bağlı; hiçbir renk/ölçü/font hardcoded değildir —
// hepsi LifeTokens / LifeType üzerinden gelir.
//
// İçerik:
//   • MoodCheckInCard   — Today/Home ekranına gömülen kompakt kart.
//   • MoodHistoryScreen — opsiyonel "/mood" tam sayfa geçmiş.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Sabitler — etiketler (renk/ölçü değil, salt metin) tek yerde.
// ─────────────────────────────────────────────────────────────────────────────

/// Ruh hali etiketleri (5 seviye) — yalnız gösterim; kalıcı veri DEĞİL.
List<String> _moodLabels(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return <String>[
    l10n.brainMoodScaleVeryBad,
    l10n.brainMoodScaleBad,
    l10n.brainMoodScaleOkay,
    l10n.brainMoodScaleGood,
    l10n.brainMoodScaleVeryGood,
  ];
}

/// Enerji etiketleri (5 seviye) — yalnız gösterim; kalıcı veri DEĞİL.
List<String> _energyLabels(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return <String>[
    l10n.brainEnergyScaleVeryLow,
    l10n.brainEnergyScaleLow,
    l10n.brainEnergyScaleMedium,
    l10n.brainEnergyScaleHigh,
    l10n.brainEnergyScaleVeryHigh,
  ];
}

// NOT: Faktör anahtarları (uyku/stres/...) brain hücresine ham string olarak
// KALICI YAZILIR — bunlar yerelleştirilmez (gösterim değil, depolanan veri).
const List<String> _kFactorKeys = <String>[
  'uyku',
  'stres',
  'iş',
  'ilişki',
  'beslenme',
  'egzersiz',
];

// ─────────────────────────────────────────────────────────────────────────────
// 1) MoodCheckInCard
// ─────────────────────────────────────────────────────────────────────────────

class MoodCheckInCard extends ConsumerWidget {
  const MoodCheckInCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<MoodEntry?> today = ref.watch(moodTodayProvider);

    return today.when(
      loading: () => const _MoodCardShell(child: _MoodLoading()),
      error: (_, _) => _MoodCardShell(
        child: _MoodError(onRetry: () => ref.invalidate(moodTodayProvider)),
      ),
      data: (MoodEntry? entry) {
        if (entry == null) {
          return const _MoodCardShell(child: _MoodEntryForm());
        }
        return _MoodCardShell(child: _MoodSummary(entry: entry));
      },
    );
  }
}

/// Karta ortak yüzey + iç boşluk verir (kendi içinde token kullanır).
class _MoodCardShell extends StatelessWidget {
  const _MoodCardShell({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(LifeTokens.space5),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifeTokens.line),
      ),
      child: child,
    );
  }
}

// ── yükleniyor ───────────────────────────────────────────────────────────────

class _MoodLoading extends StatelessWidget {
  const _MoodLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: LifeTokens.space5),
      child: Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

// ── hata ─────────────────────────────────────────────────────────────────────

class _MoodError extends StatelessWidget {
  const _MoodError({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          AppLocalizations.of(context)!.brainMoodErrorRead,
          style: LifeType.body(context),
        ),
        const SizedBox(height: LifeTokens.space3),
        LifeButton.ghost(
            label: AppLocalizations.of(context)!.brainMoodRetry,
            onPressed: onRetry),
      ],
    );
  }
}

// ── bugün girildi: özet ──────────────────────────────────────────────────────

class _MoodSummary extends ConsumerWidget {
  const _MoodSummary({required this.entry});
  final MoodEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String moodLabel =
        _moodLabels(context)[(entry.mood - 1).clamp(0, 4)];
    final String energyLabel =
        _energyLabels(context)[(entry.energy - 1).clamp(0, 4)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(AppLocalizations.of(context)!.brainMoodTodayLabel,
                style: LifeType.sectionLabel(context)),
            GestureDetector(
              onTap: () => _edit(ref),
              behavior: HitTestBehavior.opaque,
              child: Text(
                AppLocalizations.of(context)!.brainMoodEditLink,
                style: LifeType.caption(context).copyWith(color: LifeTokens.accent),
              ),
            ),
          ],
        ),
        const SizedBox(height: LifeTokens.space3),
        MetricRow(
            label: AppLocalizations.of(context)!.brainMoodRow,
            value: moodLabel),
        const SizedBox(height: LifeTokens.space2),
        MetricRow(
            label: AppLocalizations.of(context)!.brainEnergyRow,
            value: energyLabel),
        if (entry.factors.isNotEmpty) ...<Widget>[
          const SizedBox(height: LifeTokens.space3),
          Wrap(
            spacing: LifeTokens.space2,
            runSpacing: LifeTokens.space2,
            children: <Widget>[
              for (final String f in entry.factors)
                ChipAtom(label: f, accent: true),
            ],
          ),
        ],
      ],
    );
  }

  void _edit(WidgetRef ref) {
    // Özetten girişe dönmek için bugünkü kaydı tazeleyip formu yeniden açtırırız.
    // Form, mevcut entry'yi başlangıç değeri olarak alır.
    ref.read(_moodDraftProvider.notifier).state = _MoodDraft(
      mood: entry.mood,
      energy: entry.energy,
      factors: List<String>.of(entry.factors),
      editing: true,
    );
  }
}

// ── bugün girilmedi: giriş formu ─────────────────────────────────────────────

/// Form taslağı — yalnız bu ekranın geçici UI durumu (persistence DEĞİL).
class _MoodDraft {
  const _MoodDraft({
    this.mood,
    this.energy,
    this.factors = const <String>[],
    this.editing = false,
  });

  final int? mood;
  final int? energy;
  final List<String> factors;
  final bool editing;

  bool get canSubmit => mood != null && energy != null;

  _MoodDraft copyWith({
    int? mood,
    int? energy,
    List<String>? factors,
    bool? editing,
  }) {
    return _MoodDraft(
      mood: mood ?? this.mood,
      energy: energy ?? this.energy,
      factors: factors ?? this.factors,
      editing: editing ?? this.editing,
    );
  }
}

final _moodDraftProvider =
    StateProvider.autoDispose<_MoodDraft>((ref) => const _MoodDraft());

final _factorsOpenProvider = StateProvider.autoDispose<bool>((ref) => false);
final _submittingProvider = StateProvider.autoDispose<bool>((ref) => false);

class _MoodEntryForm extends ConsumerWidget {
  const _MoodEntryForm();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final _MoodDraft draft = ref.watch(_moodDraftProvider);
    final bool factorsOpen = ref.watch(_factorsOpenProvider);
    final bool submitting = ref.watch(_submittingProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(AppLocalizations.of(context)!.brainMoodFormTitle,
            style: LifeType.sectionLabel(context)),
        const SizedBox(height: LifeTokens.space4),

        // RUH HALİ
        Text(AppLocalizations.of(context)!.brainMoodLabel,
            style: LifeType.caption(context)),
        const SizedBox(height: LifeTokens.space2),
        _LevelScale(
          selected: draft.mood,
          labels: _moodLabels(context),
          onSelect: (int v) =>
              ref.read(_moodDraftProvider.notifier).state =
                  draft.copyWith(mood: v),
        ),

        const SizedBox(height: LifeTokens.space4),

        // ENERJİ
        Text(AppLocalizations.of(context)!.brainEnergyRow,
            style: LifeType.caption(context)),
        const SizedBox(height: LifeTokens.space2),
        _LevelScale(
          selected: draft.energy,
          labels: _energyLabels(context),
          onSelect: (int v) =>
              ref.read(_moodDraftProvider.notifier).state =
                  draft.copyWith(energy: v),
        ),

        const SizedBox(height: LifeTokens.space4),

        // FAKTÖRLER (opsiyonel / açılabilir)
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () =>
              ref.read(_factorsOpenProvider.notifier).state = !factorsOpen,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Text(AppLocalizations.of(context)!.brainMoodFactorsLabel,
                    style: LifeType.caption(context),
                    overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(width: 8),
              Text(
                factorsOpen
                    ? AppLocalizations.of(context)!.brainMoodFactorsHide
                    : AppLocalizations.of(context)!.brainMoodFactorsAdd,
                style: LifeType.caption(context).copyWith(color: LifeTokens.accent),
              ),
            ],
          ),
        ),
        if (factorsOpen) ...<Widget>[
          const SizedBox(height: LifeTokens.space3),
          Wrap(
            spacing: LifeTokens.space2,
            runSpacing: LifeTokens.space2,
            children: <Widget>[
              for (final String key in _kFactorKeys)
                ChipAtom(
                  label: key,
                  accent: draft.factors.contains(key),
                  onTap: () {
                    final List<String> next = List<String>.of(draft.factors);
                    next.contains(key) ? next.remove(key) : next.add(key);
                    ref.read(_moodDraftProvider.notifier).state =
                        draft.copyWith(factors: next);
                  },
                ),
            ],
          ),
        ],

        const SizedBox(height: LifeTokens.space5),

        // KAYDET
        LifeButton.accent(
          label: submitting
              ? AppLocalizations.of(context)!.brainMoodSaving
              : AppLocalizations.of(context)!.brainMoodSave,
          onPressed: (draft.canSubmit && !submitting)
              ? () => _submit(context, ref, draft)
              : null,
        ),
      ],
    );
  }

  Future<void> _submit(
    BuildContext context,
    WidgetRef ref,
    _MoodDraft draft,
  ) async {
    ref.read(_submittingProvider.notifier).state = true;
    try {
      await ref.read(moodBrainControllerProvider).submit(
            MoodEntry(
              mood: draft.mood!,
              energy: draft.energy!,
              factors: draft.factors,
              date: DateTime.now(),
            ),
          );
      ref.invalidate(moodTodayProvider);
            // Not/şükran metni 'son girişler' listesinde de anında görünsün.
            ref.invalidate(moodHistoryProvider);
      // Taslağı temizle ki bir sonraki girişte sıfırdan başlasın.
      ref.read(_moodDraftProvider.notifier).state = const _MoodDraft();
      ref.read(_factorsOpenProvider.notifier).state = false;
    } catch (e) {
      // Sessizce başarısız olmak yerine kullanıcıyı bilgilendir.
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(AppLocalizations.of(context)!.brainMoodSaveFailed)),
        );
      }
    } finally {
      ref.read(_submittingProvider.notifier).state = false;
    }
  }
}

// ── 5 seviyeli nokta-ölçek ───────────────────────────────────────────────────

class _LevelScale extends StatelessWidget {
  const _LevelScale({
    required this.selected,
    required this.labels,
    required this.onSelect,
  });

  final int? selected; // 1..5 veya null
  final List<String> labels;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            for (int i = 1; i <= 5; i++) ...<Widget>[
              Expanded(
                child: _LevelDot(
                  level: i,
                  active: selected == i,
                  label: labels[(i - 1).clamp(0, labels.length - 1)],
                  onTap: () => onSelect(i),
                ),
              ),
              if (i < 5) const SizedBox(width: LifeTokens.space2),
            ],
          ],
        ),
        const SizedBox(height: LifeTokens.space2),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(labels.first, style: LifeType.numCaption(context)),
            Text(labels.last, style: LifeType.numCaption(context)),
          ],
        ),
      ],
    );
  }
}

class _LevelDot extends StatelessWidget {
  const _LevelDot({
    required this.level,
    required this.active,
    required this.label,
    required this.onTap,
  });

  final int level;
  final bool active;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: active,
      label: '$level $label',
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOut,
        height: 44, // erişilebilir dokunma hedefi
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? LifeTokens.accent : LifeTokens.bgPrimary,
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          border: Border.all(
            color: active ? LifeTokens.accent : LifeTokens.line,
          ),
        ),
        child: Text(
          '$level',
          style: LifeType.body(context).copyWith(
            color: active ? LifeTokens.bgPrimary : LifeTokens.inkSecondary,
          ),
        ),
      ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2) MoodHistoryScreen — opsiyonel "/mood"
// ─────────────────────────────────────────────────────────────────────────────

class MoodHistoryScreen extends ConsumerWidget {
  const MoodHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<MoodEntry>> history = ref.watch(moodHistoryProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.brainMoodLabel,
        showBack: true,
      ),
      child: history.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => EmptyState(
          message:
              AppLocalizations.of(context)!.brainMoodHistoryDisconnected,
        ),
        data: (List<MoodEntry> entries) {
          if (entries.isEmpty) {
            return EmptyState(
              message:
                  AppLocalizations.of(context)!.brainMoodHistoryEmpty,
            );
          }
          return ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: LifeTokens.space5,
              vertical: LifeTokens.space4,
            ),
            children: <Widget>[
              Text(AppLocalizations.of(context)!.brainMoodHistoryLast30,
                  style: LifeType.h2(context)),
              const SizedBox(height: LifeTokens.space2),
              Text(
                AppLocalizations.of(context)!.brainMoodHistorySubtitle,
                style: LifeType.caption(context),
              ),
              const SizedBox(height: LifeTokens.space5),
              _MoodSparkline(entries: entries),
              const SizedBox(height: LifeTokens.space6),
              Text(AppLocalizations.of(context)!.brainMoodHistoryRecentEntries,
                  style: LifeType.sectionLabel(context)),
              const SizedBox(height: LifeTokens.space3),
              for (final MoodEntry e in entries.take(10))
                Padding(
                  padding:
                      const EdgeInsets.only(bottom: LifeTokens.space2),
                  child: MetricRow(
                    label: _formatDate(e.date),
                    value: AppLocalizations.of(context)!
                        .brainMoodHistoryEntryValue(
                      _moodLabels(context)[(e.mood - 1).clamp(0, 4)],
                      e.energy,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}';
}

/// Harici grafik paketi YOK — CustomPainter ile basit bar-sparkline.
class _MoodSparkline extends StatelessWidget {
  const _MoodSparkline({required this.entries});
  final List<MoodEntry> entries;

  @override
  Widget build(BuildContext context) {
    // Kronolojik: en eski → en yeni, son 30.
    final List<MoodEntry> data =
        entries.reversed.toList().take(30).toList().reversed.toList();
    return SizedBox(
      height: 72,
      child: CustomPaint(
        size: Size.infinite,
        painter: _SparkPainter(
          values: <int>[for (final MoodEntry e in data) e.mood],
          barColor: LifeTokens.accent,
          trackColor: LifeTokens.bgInset,
        ),
      ),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter({
    required this.values,
    required this.barColor,
    required this.trackColor,
  });

  final List<int> values; // her biri 1..5
  final Color barColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    const double gap = 3;
    final double barW =
        (size.width - gap * (values.length - 1)) / values.length;
    final Paint track = Paint()..color = trackColor;
    final Paint bar = Paint()..color = barColor;

    for (int i = 0; i < values.length; i++) {
      final double x = i * (barW + gap);
      // arka iz (tam yükseklik)
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 0, barW, size.height),
          const Radius.circular(2),
        ),
        track,
      );
      // değer (1..5 → oransal yükseklik)
      final double h = size.height * (values[i].clamp(1, 5) / 5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, size.height - h, barW, h),
          const Radius.circular(2),
        ),
        bar,
      );
    }
  }

  @override
  bool shouldRepaint(_SparkPainter old) => old.values != values;
}
