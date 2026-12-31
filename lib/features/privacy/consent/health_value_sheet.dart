import 'package:flutter/material.dart';

import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/features/privacy/consent/consent_copy.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// L2-173 — the question before the first health value of a person is saved,
/// with the words of the consent card. True: "Allow"; anything else (the
/// other button, a tap beside it, back) is "Not now".
Future<bool> askHealthValueConsent(BuildContext context) async =>
    await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const HealthValueSheet(),
    ) ??
    false;

class HealthValueSheet extends StatelessWidget {
  const HealthValueSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final copy = ConsentCopy.fromL10n(l).purposes[ConsentPurpose.health]!;
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l.healthConsentAskTitle, style: text.titleLarge),
          ),
          const SizedBox(height: 12),
          Text(copy.body),
          const SizedBox(height: 8),
          Text(copy.destination, style: text.bodySmall),
          const SizedBox(height: 20),
          FilledButton(
            key: const ValueKey('health-value-allow'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(copy.grant, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const ValueKey('health-value-notnow'),
            onPressed: () => Navigator.pop(context, false),
            child: Text(copy.notNow, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
