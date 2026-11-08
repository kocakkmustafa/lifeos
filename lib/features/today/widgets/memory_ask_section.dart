import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/application/memory/memory_query_service.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/memory/memory_query.dart';
import 'package:lifeos/features/today/domain/memory_query_providers.dart';
import 'package:lifeos/features/today/widgets/today_priority_section.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// LIFE-P0-05 — Bugün'de "Kayıtlarımdan sor" girişi. (Ayarlardaki AI Hafıza ile
/// karışmasın diye "Hafıza" denmez.) AI/ağ/sağlık izni yok: yalnız onaylı
/// kayıtlar yerelde sorgulanır.
class MemoryAskEntry extends StatelessWidget {
  const MemoryAskEntry({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = LifePalette.of(context);
    void open() => showMemoryAskSheet(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Semantics(
        button: true,
        label: l10n.memoryAskEntry,
        onTap: open,
        excludeSemantics: true,
        child: InkWell(
          key: const ValueKey('memory-ask-entry'),
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          onTap: open,
          child: LifeGlass(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.manage_search, size: 20, color: palette.accent),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    l10n.memoryAskEntry,
                    style: LifeType.body(context).copyWith(fontSize: 14),
                  ),
                ),
                Icon(Icons.chevron_right, size: 18, color: palette.inkTertiary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> showMemoryAskSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _MemoryAskSheet(),
  );
}

class _MemoryAskSheet extends ConsumerStatefulWidget {
  const _MemoryAskSheet();

  @override
  ConsumerState<_MemoryAskSheet> createState() => _MemoryAskSheetState();
}

class _MemoryAskSheetState extends ConsumerState<_MemoryAskSheet> {
  final _ctrl = TextEditingController();

  /// Gönderilmiş soru; yalnız bu sheet'in belleğinde, hiçbir yere yazılmaz.
  String? _asked;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit([String? text]) {
    if (text != null) _ctrl.text = text;
    final q = _ctrl.text.trim();
    if (q.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _asked = q);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final asked = _asked;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          key: const ValueKey('memory-ask-sheet'),
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.memoryAskEntry,
                style: LifeType.h2(context).copyWith(fontSize: 17),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('memory-ask-field'),
                      controller: _ctrl,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _submit,
                      decoration: InputDecoration(hintText: l10n.memoryAskHint),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    key: const ValueKey('memory-ask-send'),
                    onPressed: _submit,
                    child: Text(l10n.memoryAskSend),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (asked != null)
                _AnswerView(question: asked, onExample: _submit),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnswerView extends ConsumerWidget {
  const _AnswerView({required this.question, required this.onExample});

  final String question;
  final void Function(String) onExample;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(memoryAnswerProvider(question));
    // Yükleme (ör. sahip değişimi) sürerken önceki sahibin cevabı ÇİZİLMEZ.
    if (async.isLoading) {
      return const Center(
        key: ValueKey('memory-loading'),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: CircularProgressIndicator(),
        ),
      );
    }
    final result = async.value;
    if (result == null || result.kind == MemoryResultKind.unreadable) {
      return _Note(
        key: const ValueKey('memory-unreadable'),
        text: l10n.memoryUnreadable,
      );
    }
    if (result.kind == MemoryResultKind.notUnderstood) {
      return _NotUnderstood(onExample: onExample);
    }
    final answer = result.answer!;
    if (answer.status == MemoryAnswerStatus.unsupported) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Note(
            key: const ValueKey('memory-unsupported'),
            text: l10n.memoryUnsupported,
          ),
          const SizedBox(height: 12),
          _Examples(onExample: onExample),
        ],
      );
    }
    return _AnswerBody(answer: answer);
  }
}

class _Note extends StatelessWidget {
  const _Note({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: LifeType.body(context));
}

class _NotUnderstood extends StatelessWidget {
  const _NotUnderstood({required this.onExample});
  final void Function(String) onExample;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      key: const ValueKey('memory-not-understood'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.memoryNotUnderstood, style: LifeType.body(context)),
        const SizedBox(height: 12),
        _Examples(onExample: onExample),
      ],
    );
  }
}

class _Examples extends StatelessWidget {
  const _Examples({required this.onExample});
  final void Function(String) onExample;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final examples = [
      l10n.memoryExampleBill,
      l10n.memoryExampleWarranty,
      l10n.memoryExampleAppointment,
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final e in examples)
          ActionChip(label: Text(e), onPressed: () => onExample(e)),
      ],
    );
  }
}

class _AnswerBody extends StatelessWidget {
  const _AnswerBody({required this.answer});
  final MemoryAnswer answer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final q = answer.query;
    final topic = switch (q.topic) {
      MemoryTopic.bill => l10n.memoryTopicBill,
      MemoryTopic.appointment => l10n.memoryTopicAppointment,
      _ => l10n.memoryTopicWarranty,
    };
    final String headline = switch (answer.status) {
      MemoryAnswerStatus.found => l10n.memoryHeadlineFound(answer.count, topic),
      MemoryAnswerStatus.none => l10n.memoryNoneInRange(topic),
      MemoryAnswerStatus.noRecords => l10n.memoryNoRecords(topic),
      MemoryAnswerStatus.unsupported => l10n.memoryUnsupported,
    };
    return Column(
      key: const ValueKey('memory-answer'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Fatura konusunda "Evet/Hayır" YOK: ödeme durumu tutulmadığı için
        // "ödedim/ödenmiş" ima edilmez; yalnız tarafsız kayıt sayısı.
        if (answer.status == MemoryAnswerStatus.found &&
            q.intent == MemoryIntent.exists &&
            q.topic != MemoryTopic.bill) ...[
          Text(
            l10n.memoryAnswerYes,
            style: LifeType.h2(context).copyWith(fontSize: 17),
          ),
          const SizedBox(height: 4),
        ],
        Text(headline, style: LifeType.body(context)),
        if (answer.limits.contains(MemoryLimit.billNoPaymentStatus)) ...[
          const SizedBox(height: 4),
          Text(
            l10n.memoryLimitBillNoPayment,
            key: const ValueKey('memory-bill-limit'),
            style: LifeType.caption(context),
          ),
        ],
        const SizedBox(height: 4),
        Text(
          l10n.memoryPeriodLine(memoryPeriodText(l10n, q.period)),
          style: LifeType.caption(context),
        ),
        if (answer.items.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(l10n.memorySourcesTitle, style: LifeType.sectionLabel(context)),
          const SizedBox(height: 8),
          for (final item in answer.items) ...[
            _ItemTile(item: item),
            const SizedBox(height: 8),
          ],
        ],
        const SizedBox(height: 10),
        Text(l10n.memoryLimitsTitle, style: LifeType.sectionLabel(context)),
        const SizedBox(height: 4),
        for (final limit in answer.limits.where(
          (l) => l != MemoryLimit.billNoPaymentStatus,
        ))
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(switch (limit) {
              MemoryLimit.onlyConfirmed => l10n.memoryLimitOnlyConfirmed,
              MemoryLimit.billNoPaymentStatus => l10n.memoryLimitBillNoPayment,
              MemoryLimit.warrantyDateIsEnd => l10n.memoryLimitWarrantyEnd,
            }, style: LifeType.caption(context)),
          ),
      ],
    );
  }
}

/// Dönemin l10n metni (tarih içermez; yalnız dönem adı).
String memoryPeriodText(AppLocalizations l10n, MemoryPeriod p) =>
    switch (p.kind) {
      MemoryPeriodKind.nextDays => l10n.memoryPeriodNextDays(p.days),
      MemoryPeriodKind.lastDays => l10n.memoryPeriodLastDays(p.days),
      MemoryPeriodKind.all => l10n.memoryPeriodAll,
      MemoryPeriodKind.today => l10n.memoryPeriodToday,
      MemoryPeriodKind.tomorrow => l10n.memoryPeriodTomorrow,
      MemoryPeriodKind.thisWeek => l10n.memoryPeriodThisWeek,
      MemoryPeriodKind.lastWeek => l10n.memoryPeriodLastWeek,
      MemoryPeriodKind.thisMonth => l10n.memoryPeriodThisMonth,
      MemoryPeriodKind.lastMonth => l10n.memoryPeriodLastMonth,
      MemoryPeriodKind.upcoming => l10n.memoryPeriodUpcoming,
    };

/// Tutar kayıttaki değerle AYNI; yalnız ondalık ayracı yerele uyar (yuvarlama,
/// binlik ayracı, ek hane yok).
String _formatAmount(BuildContext context, MemoryItem item) {
  final a = item.amount;
  if (a == null) return '';
  var text = a == a.truncateToDouble() ? a.toInt().toString() : '$a';
  if (!text.contains('e') && text.contains('.')) {
    try {
      final sep = NumberFormat.decimalPattern(
        Localizations.localeOf(context).toLanguageTag(),
      ).symbols.DECIMAL_SEP;
      text = text.replaceFirst('.', sep);
    } on Object {
      // Bilinmeyen yerel: noktalı gösterim.
    }
  }
  final u = item.unit;
  return (u == null || u.isEmpty) ? text : '$text $u';
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item});
  final MemoryItem item;

  @override
  Widget build(BuildContext context) {
    final palette = LifePalette.of(context);
    final mat = MaterialLocalizations.of(context);
    final date = item.date == null ? null : mat.formatMediumDate(item.date!);
    final amount = _formatAmount(context, item);
    final detail = [?date, if (amount.isNotEmpty) amount];
    void open() => showMemorySource(context, item);
    return Semantics(
      button: true,
      label: [item.raw, ...detail].join('. '),
      onTap: open,
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('memory-item-${item.sourceId}'),
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        onTap: open,
        child: LifeGlass(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.raw,
                      style: LifeType.body(context).copyWith(fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (detail.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        detail.join(' · '),
                        style: LifeType.caption(
                          context,
                        ).copyWith(fontSize: 12, color: palette.accent),
                      ),
                    ],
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

String _sourceLabel(AppLocalizations l10n, CaptureSource s) => switch (s) {
  CaptureSource.userManual => l10n.todayPrioritySourceUserManual,
  CaptureSource.importCsv => l10n.todayPrioritySourceImportCsv,
  CaptureSource.healthkit => l10n.todayPrioritySourceHealthkit,
  CaptureSource.calendar => l10n.todayPrioritySourceCalendar,
  CaptureSource.photoOcr => l10n.todayPrioritySourcePhotoOcr,
  CaptureSource.parsedAi => l10n.todayPrioritySourceParsedAi,
};

/// Kaynak ayrıntı sheet'i (Bugün kaynak sheet'i deseni): kayıttaki alanlar.
Future<void> showMemorySource(BuildContext context, MemoryItem item) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _MemorySourceSheet(item: item),
  );
}

class _MemorySourceSheet extends StatelessWidget {
  const _MemorySourceSheet({required this.item});
  final MemoryItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mat = MaterialLocalizations.of(context);
    final confirmedAt = item.confirmedAt.toLocal();
    final amount = _formatAmount(context, item);
    final rows = <(String, String)>[
      (l10n.todayPrioritySheetRaw, item.raw),
      (l10n.todayPrioritySheetType, priorityKindLabel(l10n, item.kind)),
      if (item.date != null)
        (l10n.todayPrioritySheetDate, mat.formatMediumDate(item.date!)),
      if (amount.isNotEmpty) (l10n.memoryItemAmount, amount),
      (l10n.todayPrioritySheetSource, _sourceLabel(l10n, item.source)),
      (
        l10n.todayPrioritySheetConfirmed,
        '${mat.formatMediumDate(confirmedAt)} · '
            '${mat.formatTimeOfDay(TimeOfDay.fromDateTime(confirmedAt), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))}',
      ),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        key: const ValueKey('memory-source-sheet'),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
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
