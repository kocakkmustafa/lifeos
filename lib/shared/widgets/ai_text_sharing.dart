import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Per-action, exact-text consent. No persisted sync setting can authorize it.
Future<AiTextGrant?> requestAiTextSharing(
  BuildContext context,
  WidgetRef ref,
  AiTextTask task,
  String text, {
  VoidCallback? beforeDialog,
}) async {
  final l10n = AppLocalizations.of(context)!;
  try {
    return await ref
        .read(aiGatewayClientProvider)
        .prepare(
          task,
          text,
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
                            l10n.aiShareBody(d.provider, d.model, d.dailyLimit),
                          ),
                          const SizedBox(height: 12),
                          SelectableText(d.text),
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
    if (e.code == 'consent_required') return null;
    rethrow;
  }
}

/// Shared, fixed copy for all AI entry points. Text and manual CRUD are kept.
String aiGatewayMessage(AppLocalizations l10n, String code) => switch (code) {
  'limit' => l10n.aiGatewayLimit,
  'review_required' => l10n.aiGatewayReviewRequired,
  'request_not_retryable' => l10n.aiGatewayNotRetryable,
  _ => l10n.aiGatewayUnavailable,
};
