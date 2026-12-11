import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/routes/consent_route_path.dart';
import 'package:lifeos/core/services/ai_gateway.dart';
import 'package:lifeos/domain/consent/consent.dart' show AiDataClass;
import 'package:lifeos/l10n/app_localizations.dart';

/// LIFE-218: the contextual consent card. Shown instead of the generic
/// "unavailable" copy when the server answered `403 consent_required` and
/// named the data classes that lack consent. It never grants consent and never
/// resends anything: "Open permissions" only goes to the consent center.
bool isConsentCardCase(AiGatewayException e) =>
    e.code == 'consent_required' && e.missing.isNotEmpty;

/// Class label used inside the card sentence.
String consentCardClassLabel(AppLocalizations l10n, AiDataClass c) =>
    switch (c) {
      AiDataClass.normal => l10n.consentCardClassNormal,
      AiDataClass.health => l10n.consentCardClassHealth,
      AiDataClass.finance => l10n.consentCardClassFinance,
      AiDataClass.relationships => l10n.consentCardClassRelationships,
    };

/// Consent-center target for [missing] (`?missing=health,finance`).
String consentCenterLocation(List<AiDataClass> missing) =>
    '$consentCenterPath?missing=${missing.map((c) => c.wire).join(',')}';

/// Shows the card when [e] is a consent case; returns true if it was shown
/// (the caller then skips its generic error copy).
Future<bool> showConsentCardIfNeeded(
  BuildContext context,
  AiGatewayException e,
) async {
  if (!isConsentCardCase(e)) return false;
  final open = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    builder: (_) => ConsentRequiredCard(missing: e.missing),
  );
  if (open == true && context.mounted) {
    await context.push(consentCenterLocation(e.missing));
  }
  return true;
}

class ConsentRequiredCard extends StatelessWidget {
  const ConsentRequiredCard({super.key, required this.missing});

  final List<AiDataClass> missing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final classes = missing
        .map((c) => consentCardClassLabel(l10n, c))
        .join(', ');
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.consentCardTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.consentCardBody(classes),
              key: const ValueKey('consent-card-body'),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  key: const ValueKey('consent-card-dismiss'),
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(l10n.brainSettingsCancel),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  key: const ValueKey('consent-card-open'),
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(l10n.consentCardOpen),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
