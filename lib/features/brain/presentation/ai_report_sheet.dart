import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';

/// Hive box holding on-device AI-content feedback reports. Reports NEVER leave
/// the device (no network) — consistent with LifeOS's privacy model. This is
/// the GenAI-safety "report a response" mechanism (Play GenAI policy / Apple
/// 5.1.2): the user can flag an AI output as inaccurate/inappropriate and it is
/// genuinely persisted locally.
const String aiFeedbackBoxName = OwnedRecordStores.aiFeedbackBox;

/// Append one AI feedback report to the local box. Best-effort — never throws
/// (a feedback write must not crash the UI).
///
/// [contextType]/[contextId] tie the report to the specific AI output it is
/// about (e.g. `brain_correlation` / `sleep__mood`), so on-device quality
/// review can tell WHICH kind of output users flag — still zero network.
/// [scope]: whose report it is; the current account by default.
Future<void> saveAiFeedback({
  required String reason,
  String note = '',
  String? contextType,
  String? contextId,
  String? scope,
}) async {
  try {
    final now = DateTime.now();
    final store = OwnedRecordStores.aiFeedback;
    final view = store.view(scope ?? ScopeService.currentScope());
    await view.open();
    final id = '${now.microsecondsSinceEpoch}_${store.openKeys.length}';
    await view.put(id, <String, dynamic>{
      'ts': now.toIso8601String(),
      'reason': reason,
      if (note.trim().isNotEmpty) 'note': note.trim(),
      'contextType': ?contextType,
      'contextId': ?contextId,
    });
  } catch (_) {
    // Feedback is non-critical; swallow so the UI never breaks over it.
  }
}

/// Opens the "report an AI response" sheet. Returns after the user submits or
/// dismisses; shows a confirmation snackbar on submit.
///
/// [contextType]/[contextId]: raporu belirli bir AI çıktısına bağlar (ör.
/// `brain_answer`); içerik değil, yalnız tür ve kimlik saklanır.
///
/// [answerText]: raporlanan AI yanıtı; e-postaya yalnız kullanıcı işaretlerse
/// eklenir.
Future<void> showAiReportSheet(
  BuildContext context, {
  String? contextType,
  String? contextId,
  String? answerText,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: LifePalette.of(context).bgPrimary,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _AiReportSheet(
      contextType: contextType,
      contextId: contextId,
      answerText: answerText,
    ),
  );
}

class _AiReportSheet extends StatefulWidget {
  const _AiReportSheet({this.contextType, this.contextId, this.answerText});

  final String? contextType;
  final String? contextId;
  final String? answerText;

  @override
  State<_AiReportSheet> createState() => _AiReportSheetState();
}

class _AiReportSheetState extends State<_AiReportSheet> {
  String? _reasonKey;
  bool _includeAnswer = false;

  /// The report belongs to the account the sheet was opened in.
  final _scope = ScopeService.currentScope();
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reasons = <(String, String)>[
      ('inaccurate', l10n.aiReportReasonInaccurate),
      ('inappropriate', l10n.aiReportReasonInappropriate),
      ('unhelpful', l10n.aiReportReasonUnhelpful),
      ('other', l10n.aiReportReasonOther),
    ];
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: LifePalette.of(context).line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.aiReportTitle,
            style: LifeType.h2(context).copyWith(fontSize: 18),
          ),
          const SizedBox(height: 4),
          Text(l10n.aiReportSubtitle, style: LifeType.caption(context)),
          const SizedBox(height: LifeTokens.space4),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (key, label) in reasons)
                _ReasonChip(
                  label: label,
                  selected: _reasonKey == key,
                  onTap: () => setState(() => _reasonKey = key),
                ),
            ],
          ),
          const SizedBox(height: LifeTokens.space4),
          TextField(
            controller: _noteCtrl,
            maxLines: 3,
            minLines: 2,
            decoration: InputDecoration(
              hintText: l10n.aiReportNoteHint,
              hintStyle: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifePalette.of(context).inkTertiary,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(LifeTokens.radiusSheet),
                borderSide: BorderSide(color: LifePalette.of(context).line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(LifeTokens.radiusSheet),
                borderSide: BorderSide(color: LifePalette.of(context).line),
              ),
            ),
            style: LifeType.body(context).copyWith(fontSize: 14),
          ),
          const SizedBox(height: LifeTokens.space4),
          SizedBox(
            width: double.infinity,
            child: LifeButton.accent(
              label: l10n.aiReportSubmit,
              onPressed: _reasonKey == null
                  ? null
                  : () async {
                      // Capture before the async gap + pop — the sheet's own
                      // context is defunct once the sheet is dismissed, so a
                      // post-pop ScaffoldMessenger.of(context) would find none.
                      final messenger = ScaffoldMessenger.of(context);
                      final navigator = Navigator.of(context);
                      await saveAiFeedback(
                        reason: _reasonKey!,
                        note: _noteCtrl.text,
                        contextType: widget.contextType,
                        contextId: widget.contextId,
                        scope: _scope,
                      );
                      navigator.pop();
                      messenger.showSnackBar(
                        SnackBar(content: Text(l10n.aiReportSaved)),
                      );
                    },
            ),
          ),
          // Karar 2026-11-02: kullanıcı isterse raporu kendi e-posta
          // uygulamasından destek ekibine gönderir; içeriği gönderimden önce
          // görür. Yanıt metni yalnız işaretlenirse eklenir.
          if (widget.answerText != null)
            CheckboxListTile(
              key: const ValueKey('ai-report-include-answer'),
              contentPadding: EdgeInsets.zero,
              value: _includeAnswer,
              onChanged: (v) => setState(() => _includeAnswer = v ?? false),
              title: Text(
                l10n.aiReportIncludeAnswer,
                style: LifeType.body(context).copyWith(fontSize: 14),
              ),
            ),
          SizedBox(
            width: double.infinity,
            child: TextButton.icon(
              key: const ValueKey('ai-report-email'),
              icon: const Icon(Icons.mail_outline, size: 18),
              label: Text(l10n.aiReportEmailAction),
              onPressed: _reasonKey == null
                  ? null
                  : () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final navigator = Navigator.of(context);
                      final reasonLabel = reasons
                          .firstWhere((r) => r.$1 == _reasonKey)
                          .$2;
                      await saveAiFeedback(
                        reason: _reasonKey!,
                        note: _noteCtrl.text,
                        contextType: widget.contextType,
                        contextId: widget.contextId,
                        scope: _scope,
                      );
                      final opened = await launchUrl(
                        aiReportMailUri(
                          healthNote: l10n.supportMailHealthNote,
                          subject: l10n.aiReportEmailSubject,
                          reason: reasonLabel,
                          note: _noteCtrl.text,
                          answerText: _includeAnswer ? widget.answerText : null,
                        ),
                      );
                      navigator.pop();
                      if (!opened) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              l10n.aiReportNoMail(kAiReportSupportEmail),
                            ),
                          ),
                        );
                      }
                    },
            ),
          ),
        ],
      ),
    );
  }
}

class _ReasonChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ReasonChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? LifePalette.of(context).accent : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? LifePalette.of(context).accent
                : LifePalette.of(context).line,
          ),
        ),
        child: Text(
          label,
          style: LifeType.body(context).copyWith(
            fontSize: 13,
            color: selected
                ? LifePalette.of(context).onAccent
                : LifePalette.of(context).inkSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

const String kAiReportSupportEmail = 'support@yulalab.com';

/// Rapor e-postası. Gövde: neden, isteğe bağlı not ve (yalnız kullanıcı
/// işaretlerse) yanıt metni. Kimlik, hesap ya da kayıt verisi eklenmez.
/// [healthNote] stands above all of it: what a health detail in the mail is
/// used for (L2-173).
Uri aiReportMailUri({
  required String subject,
  required String reason,
  required String note,
  String? answerText,
  String? healthNote,
}) {
  final body = [
    ?healthNote,
    reason,
    if (note.trim().isNotEmpty) note.trim(),
    if (answerText != null && answerText.trim().isNotEmpty)
      '---\n${answerText.trim()}',
  ].join('\n\n');
  return Uri(
    scheme: 'mailto',
    path: kAiReportSupportEmail,
    query:
        'subject=${Uri.encodeComponent(subject)}'
        '&body=${Uri.encodeComponent(body)}',
  );
}
