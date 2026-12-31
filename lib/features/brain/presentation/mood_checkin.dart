// lib/features/mood/presentation/mood_checkin.dart
//
// Günlük Mood + Enerji Check-in.
// Tasarım sistemine bağlı; hiçbir renk/ölçü/font hardcoded değildir —
// hepsi LifeTokens / LifeType üzerinden gelir.
//
// İçerik:
//   • MoodCheckInCard   — Today/Home ekranına gömülen kompakt kart.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/features/brain/brain_providers.dart';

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
        // Anxiety-only records remain available to the tracker/history, but
        // zero here means mood/energy was never recorded, not the first label.
        if (entry == null || (entry.mood == 0 && entry.energy == 0)) {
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
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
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
          onPressed: onRetry,
        ),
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
    final session = ref.watch(brainSessionProvider);
    final String moodLabel = _moodLabels(context)[(entry.mood - 1).clamp(0, 4)];
    final String energyLabel = _energyLabels(
      context,
    )[(entry.energy - 1).clamp(0, 4)];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              AppLocalizations.of(context)!.brainMoodTodayLabel,
              style: LifeType.sectionLabel(context),
            ),
            GestureDetector(
              onTap: () {
                if (session.isCurrent) _edit(ref);
              },
              behavior: HitTestBehavior.opaque,
              child: Text(
                AppLocalizations.of(context)!.brainMoodEditLink,
                style: LifeType.caption(
                  context,
                ).copyWith(color: LifePalette.of(context).accent),
              ),
            ),
          ],
        ),
        const SizedBox(height: LifeTokens.space3),
        MetricRow(
          label: AppLocalizations.of(context)!.brainMoodRow,
          value: moodLabel,
        ),
        const SizedBox(height: LifeTokens.space2),
        MetricRow(
          label: AppLocalizations.of(context)!.brainEnergyRow,
          value: energyLabel,
        ),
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

final _moodDraftProvider = StateProvider.autoDispose<_MoodDraft>((ref) {
  ref.watch(brainSessionProvider);
  return const _MoodDraft();
});

final _factorsOpenProvider = StateProvider.autoDispose<bool>((ref) {
  ref.watch(brainSessionProvider);
  return false;
});
final _submittingProvider = StateProvider.autoDispose<bool>((ref) {
  ref.watch(brainSessionProvider);
  return false;
});

class _MoodEntryForm extends ConsumerWidget {
  const _MoodEntryForm();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(brainSessionProvider);
    final _MoodDraft draft = ref.watch(_moodDraftProvider);
    final bool factorsOpen = ref.watch(_factorsOpenProvider);
    final bool submitting = ref.watch(_submittingProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          AppLocalizations.of(context)!.brainMoodFormTitle,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: LifeTokens.space4),

        // RUH HALİ
        Text(
          AppLocalizations.of(context)!.brainMoodLabel,
          style: LifeType.caption(context),
        ),
        const SizedBox(height: LifeTokens.space2),
        _LevelScale(
          selected: draft.mood,
          labels: _moodLabels(context),
          onSelect: (int v) => ref.read(_moodDraftProvider.notifier).state =
              draft.copyWith(mood: v),
        ),

        const SizedBox(height: LifeTokens.space4),

        // ENERJİ
        Text(
          AppLocalizations.of(context)!.brainEnergyRow,
          style: LifeType.caption(context),
        ),
        const SizedBox(height: LifeTokens.space2),
        _LevelScale(
          selected: draft.energy,
          labels: _energyLabels(context),
          onSelect: (int v) => ref.read(_moodDraftProvider.notifier).state =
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
                child: Text(
                  AppLocalizations.of(context)!.brainMoodFactorsLabel,
                  style: LifeType.caption(context),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                factorsOpen
                    ? AppLocalizations.of(context)!.brainMoodFactorsHide
                    : AppLocalizations.of(context)!.brainMoodFactorsAdd,
                style: LifeType.caption(
                  context,
                ).copyWith(color: LifePalette.of(context).accent),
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
                    ref.read(_moodDraftProvider.notifier).state = draft
                        .copyWith(factors: next);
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
              ? () {
                  if (session.isCurrent) _submit(context, ref, draft);
                }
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
    final session = ref.read(brainSessionProvider);
    if (!session.isCurrent) return;
    ref.read(_submittingProvider.notifier).state = true;
    try {
      await ref
          .read(moodBrainControllerProvider)
          .submit(
            MoodEntry(
              mood: draft.mood!,
              energy: draft.energy!,
              factors: draft.factors,
              date: DateTime.now(),
            ),
          );
      if (!context.mounted || !session.isCurrent) return;
      ref.invalidate(moodTodayProvider);
      // Not/şükran metni 'son girişler' listesinde de anında görünsün.
      ref.invalidate(moodHistoryProvider);
      // Taslağı temizle ki bir sonraki girişte sıfırdan başlasın.
      ref.read(_moodDraftProvider.notifier).state = const _MoodDraft();
      ref.read(_factorsOpenProvider.notifier).state = false;
    } on HealthValueNotAllowed {
      // Told already; the draft stays.
    } catch (e) {
      // Sessizce başarısız olmak yerine kullanıcıyı bilgilendir.
      if (context.mounted && session.isCurrent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.brainMoodSaveFailed),
          ),
        );
      }
    } finally {
      if (context.mounted && session.isCurrent) {
        ref.read(_submittingProvider.notifier).state = false;
      }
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
            color: active
                ? LifePalette.of(context).accent
                : LifePalette.of(context).bgPrimary,
            borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
            border: Border.all(
              color: active
                  ? LifePalette.of(context).accent
                  : LifePalette.of(context).line,
            ),
          ),
          child: Text(
            '$level',
            style: LifeType.body(context).copyWith(
              color: active
                  ? LifePalette.of(context).bgPrimary
                  : LifePalette.of(context).inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
