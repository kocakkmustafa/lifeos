import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/today/priority/today_priority_card.dart';
import 'package:lifeos/features/today/domain/today_priority_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// LIFE-P0-04 — Bugün öncelik kartları. Sıra ve gerekçe domain'de
/// ([TodayPriorityCard]) hesaplanır; burası yalnız çizer ve l10n metni üretir.
/// Kart yoksa (kayıt/aday yok, yükleniyor ya da hata) HİÇBİR ŞEY çizilmez:
/// başlık, boş kutu ya da öneri metni yok.
class TodayPrioritySection extends ConsumerWidget {
  const TodayPrioritySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Yeniden yüklenirken (hesap/misafir değişimi, silme/geri yükleme) Riverpod
    // önceki sonucu `value`'da tutar; önceki sahibin ham metni yenisinin altında
    // görünmesin diye yükleme sürerken bölüm çizilmez.
    final async = ref.watch(todayPriorityCardsProvider);
    final cards = async.isLoading
        ? const <TodayPriorityCard>[]
        : (async.value ?? const []);
    if (cards.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      key: const ValueKey('today-priority-section'),
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.todayPriorityTitle, style: LifeType.sectionLabel(context)),
          const SizedBox(height: 10),
          for (final card in cards) ...[
            _PriorityCardTile(card: card),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _PriorityCardTile extends StatelessWidget {
  const _PriorityCardTile({required this.card});

  final TodayPriorityCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = LifePalette.of(context);
    final reason = priorityReasonText(l10n, card);
    return Semantics(
      button: true,
      label: '${card.candidate.raw}. ${l10n.todayPriorityWhyNow}: $reason',
      excludeSemantics: true,
      // excludeSemantics çocuk InkWell'in dokunma eylemini siler; aynı sheet'i
      // açan eylemi burada açıkça veriyoruz (TalkBack/VoiceOver etkinleştirebilsin).
      onTap: () => showTodayPrioritySource(context, card),
      child: InkWell(
        key: ValueKey('today-priority-${card.sourceId}'),
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        onTap: () => showTodayPrioritySource(context, card),
        child: LifeGlass(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(_kindIcon(card.kind), size: 20, color: palette.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.candidate.raw,
                      style: LifeType.body(context).copyWith(fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reason,
                      style: LifeType.caption(
                        context,
                      ).copyWith(fontSize: 12, color: palette.accent),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 18, color: palette.inkTertiary),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Neden şimdi" cümlesi: yapısal gerekçe kodundan l10n ile üretilir.
String priorityReasonText(AppLocalizations l10n, TodayPriorityCard card) {
  final r = card.reason;
  final kind = priorityKindLabel(l10n, card.kind);
  return switch (r.code) {
    TodayPriorityReasonCode.overdue => l10n.todayPriorityReasonOverdue(
      kind,
      r.days,
    ),
    TodayPriorityReasonCode.dueToday => l10n.todayPriorityReasonToday(kind),
    TodayPriorityReasonCode.dueTomorrow => l10n.todayPriorityReasonTomorrow(
      kind,
    ),
    TodayPriorityReasonCode.dueInDays => l10n.todayPriorityReasonInDays(
      kind,
      r.days,
    ),
    TodayPriorityReasonCode.warrantyEndsToday =>
      l10n.todayPriorityWarrantyToday,
    TodayPriorityReasonCode.warrantyEndsTomorrow =>
      l10n.todayPriorityWarrantyTomorrow,
    TodayPriorityReasonCode.warrantyEndsInDays =>
      l10n.todayPriorityWarrantyInDays(r.days),
  };
}

String priorityKindLabel(AppLocalizations l10n, CandidateKind k) => switch (k) {
  CandidateKind.bill => l10n.captureTypeBill,
  CandidateKind.appointment => l10n.captureTypeAppointment,
  CandidateKind.warranty => l10n.captureTypeWarranty,
  CandidateKind.expense => l10n.captureTypeExpense,
  CandidateKind.income => l10n.captureTypeIncome,
  CandidateKind.water => l10n.captureTypeWater,
  CandidateKind.sleep => l10n.captureTypeSleep,
  CandidateKind.caffeine => l10n.captureTypeCaffeine,
  CandidateKind.workout => l10n.captureTypeWorkout,
  CandidateKind.steps => l10n.captureTypeSteps,
  CandidateKind.mood => l10n.captureTypeMood,
  CandidateKind.receipt => l10n.captureTypeReceipt,
  CandidateKind.unknown => l10n.captureSheetUnknownLabel,
};

IconData _kindIcon(CandidateKind k) => switch (k) {
  CandidateKind.bill => Icons.receipt_long_outlined,
  CandidateKind.appointment => Icons.event_outlined,
  CandidateKind.warranty => Icons.verified_user_outlined,
  _ => Icons.circle_outlined,
};

String _sourceLabel(AppLocalizations l10n, CaptureSource s) => switch (s) {
  CaptureSource.userManual => l10n.todayPrioritySourceUserManual,
  CaptureSource.importCsv => l10n.todayPrioritySourceImportCsv,
  CaptureSource.healthkit => l10n.todayPrioritySourceHealthkit,
  CaptureSource.calendar => l10n.todayPrioritySourceCalendar,
  CaptureSource.photoOcr => l10n.todayPrioritySourcePhotoOcr,
  CaptureSource.parsedAi => l10n.todayPrioritySourceParsedAi,
};

/// Kaynak ayrıntı sheet'i: ham metin, tür, tarih, kaynak, onay zamanı.
Future<void> showTodayPrioritySource(
  BuildContext context,
  TodayPriorityCard card,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _SourceSheet(card: card),
  );
}

class _SourceSheet extends StatelessWidget {
  const _SourceSheet({required this.card});

  final TodayPriorityCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mat = MaterialLocalizations.of(context);
    final c = card.candidate;
    final confirmedAt = c.provenance.confirmedAt?.toLocal();
    final rows = <(String, String)>[
      (l10n.todayPrioritySheetRaw, c.raw),
      (l10n.todayPrioritySheetType, priorityKindLabel(l10n, c.kind)),
      if (c.date != null)
        (l10n.todayPrioritySheetDate, mat.formatMediumDate(c.date!)),
      (l10n.todayPrioritySheetSource, _sourceLabel(l10n, c.provenance.source)),
      if (confirmedAt != null)
        (
          l10n.todayPrioritySheetConfirmed,
          '${mat.formatMediumDate(confirmedAt)} · '
              '${mat.formatTimeOfDay(TimeOfDay.fromDateTime(confirmedAt), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))}',
        ),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        key: const ValueKey('today-priority-sheet'),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              priorityReasonText(l10n, card),
              style: LifeType.h2(context).copyWith(fontSize: 17),
            ),
            const SizedBox(height: 14),
            for (final row in rows) ...[
              Text(row.$1, style: LifeType.sectionLabel(context)),
              const SizedBox(height: 2),
              Text(row.$2, style: LifeType.body(context)),
              const SizedBox(height: 12),
            ],
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.close),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
