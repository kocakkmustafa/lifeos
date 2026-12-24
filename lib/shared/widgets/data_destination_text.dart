import 'package:flutter/material.dart';
import 'package:lifeos/domain/consent/data_destinations.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// L2-177 — the words of one place of [DataPlace]; [provider] is the AI
/// provider's display name the server gave (null: none is named).
String dataPlaceText(AppLocalizations l, DataPlace p, {String? provider}) =>
    switch (p) {
      DataPlace.thisPhone => l.dataPlaceThisPhone,
      DataPlace.lifeosServer => l.dataPlaceLifeosServer,
      // Without the server's name (consent card, before any request) no
      // provider is named: the dialog names the one the server gives.
      DataPlace.aiProvider =>
        provider == null
            ? l.dataPlaceAiProviderUnnamed
            : l.dataPlaceAiProvider(provider),
      DataPlace.approvedAiText => l.dataPlaceApprovedAiText,
      DataPlace.crashService => l.dataPlaceCrashService,
      DataPlace.externalTool => l.dataPlaceExternalTool,
      DataPlace.speechService => l.dataPlaceSpeechService,
    };

/// "Where it goes: …" of [flow], from the one table of places.
String dataFlowLine(AppLocalizations l, DataFlow flow, {String? provider}) =>
    l.dataGoesTo(
      flow.places
          .map((p) => dataPlaceText(l, p, provider: provider))
          .join('; '),
    );

/// L2-177 — the visible mark of an answer made by the online AI.
class AiMadeTag extends StatelessWidget {
  const AiMadeTag({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      key: const ValueKey('ai-made-tag'),
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.auto_awesome_outlined, size: 14, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            l.aiMadeTag,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
