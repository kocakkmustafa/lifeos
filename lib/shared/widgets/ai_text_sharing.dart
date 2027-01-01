import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/safety/crisis_signal.dart';
import 'package:lifeos/shared/widgets/ai_safety.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/config/legal_urls.dart';
import 'package:lifeos/core/error/app_failure_message.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/core/services/ai_gateway_failure.dart';
import 'package:lifeos/domain/consent/data_destinations.dart';
import 'package:lifeos/shared/widgets/data_destination_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

// L2-177: every AI entry point also marks its answers and says where a
// voice or a text goes, from the one table.
export 'package:lifeos/domain/consent/data_destinations.dart' show DataFlow;
export 'package:lifeos/shared/widgets/data_destination_text.dart'
    show AiMadeTag, dataFlowLine;

/// Legal display name for the server-reported provider id. The raw id
/// (`anthropic`) never reaches the consent copy; unknown ids are shown as is.
String aiProviderDisplayName(AppLocalizations l10n, String provider) =>
    provider == 'anthropic' ? l10n.aiShareProviderAnthropic : provider;

Future<void> _openAiPrivacyPolicy() async {
  final uri = Uri.parse(LegalUrls.privacy);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
  }
}

/// Per-action, exact-text consent (consent version
/// [AiGatewayClient.consentVersion]). No persisted sync setting can authorize
/// it. The dialog names the provider, where it processes, the purpose, possible
/// health data, retention/training terms and the privacy policy; the only
/// path that sends is the explicit consent action.
Future<AiTextGrant?> requestAiTextSharing(
  BuildContext context,
  WidgetRef ref,
  AiTextTask task,
  String text, {
  VoidCallback? beforeDialog,
  List<AiChatExchange> conversation = const [],
  bool temporary = false,
}) async {
  // F4: kendine zarar sinyali taşıyan metin hiçbir AI görevine gitmez;
  // yerine yardım kaynağı gösterilir (iptal gibi null döner).
  if (looksLikeCrisis(text)) {
    beforeDialog?.call();
    await showCrisisSupport(context);
    return null;
  }
  if (!context.mounted) return null;
  final l10n = AppLocalizations.of(context)!;
  try {
    return await ref
        .read(aiGatewayClientProvider)
        .prepare(
          task,
          text,
          conversation: conversation,
          temporary: temporary,
          approve: (d) async {
            if (!context.mounted) return false;
            beforeDialog?.call();
            return await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text(l10n.aiShareTitle),
                    content: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.aiShareBody(
                              aiProviderDisplayName(l10n, d.provider),
                              d.model,
                              d.dailyLimit,
                            ),
                          ),
                          // L2-177: where the text really goes, from the
                          // one table of places, before it is sent.
                          const SizedBox(height: 12),
                          Text(
                            dataFlowLine(
                              l10n,
                              DataFlow.aiText,
                              provider: aiProviderDisplayName(l10n, d.provider),
                            ),
                            key: const ValueKey('ai-share-destination'),
                          ),
                          // L2-057: what the server keeps of a request
                          // from a temporary chat, said before it is sent.
                          if (d.temporary) ...[
                            const SizedBox(height: 12),
                            Text(
                              l10n.aiShareTemporaryNote,
                              key: const ValueKey('ai-share-temporary-note'),
                            ),
                          ],
                          const SizedBox(height: 12),
                          SelectableText(d.text),
                          // Multi-turn: say plainly that earlier turns of
                          // this chat go along, how many, and that the
                          // server does not keep them.
                          if (d.history.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              l10n.aiShareHistoryNote(d.history.length),
                              key: const ValueKey('ai-share-history-note'),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Text(
                            l10n.aiShareConsentLabel,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton(
                              onPressed: _openAiPrivacyPolicy,
                              child: Text(l10n.aiSharePrivacyLink),
                            ),
                          ),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: Text(l10n.brainSettingsCancel),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: Text(l10n.aiShareSend),
                      ),
                    ],
                  ),
                ) ==
                true;
          },
        );
  } on AiGatewayException catch (e) {
    // L2-103: an earlier turn of the chat window carries the signal: the
    // window is not sent, the crisis card comes instead.
    if (e.code == 'crisis') {
      if (context.mounted) {
        beforeDialog?.call();
        await showCrisisSupport(context);
      }
      return null;
    }
    // A server 403 that names missing classes goes on to the consent card.
    if (e.code == 'consent_required' && e.missing.isEmpty) return null;
    rethrow;
  }
}

/// Chat copy: three parts (what happened / is it safe / what to do) from the
/// single LIFE-177 mapper. Raw error text never reaches the user.
String aiGatewayFailureText(AppLocalizations l10n, AiGatewayException e) {
  // The server's own answer that the last result is still open: its copy says
  // when a new request is possible (the server closes it within ten minutes).
  // A broken connection keeps the general "not confirmed" copy below.
  if (!e.outcomeUnknown &&
      (e.code == 'review_required' || e.code == 'request_not_retryable')) {
    return aiGatewayMessage(l10n, e.code);
  }
  final failure = e.toAppFailure();
  // Consent/account codes have no AppFailure: keep the previous fixed copy.
  return failure == null
      ? aiGatewayMessage(l10n, e.code)
      : appFailureMessage(l10n, failure).toString();
}

/// Shared, fixed copy for all AI entry points. Text and manual CRUD are kept.
String aiGatewayMessage(AppLocalizations l10n, String code) => switch (code) {
  'limit' => l10n.aiGatewayLimit,
  'review_required' => l10n.aiGatewayReviewRequired,
  'request_not_retryable' => l10n.aiGatewayNotRetryable,
  'model_refused' => l10n.aiGatewayModelRefused,
  'model_output_invalid' => l10n.aiGatewayModelOutputInvalid,
  'service_paused' => l10n.aiGatewayPaused,
  _ => l10n.aiGatewayUnavailable,
};
