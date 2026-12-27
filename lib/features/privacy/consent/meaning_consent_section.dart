/// L2-190 — the separate consent to send the texts the search may read to an
/// outside meaning service (texts: L2-174). Shown only while a service is
/// bound (switches [kMeaningSearch] and [kMeaningRemote] on) and an account
/// is signed in; otherwise it takes no space. Nothing is stored until the
/// person taps "I agree"; withdrawing is one tap.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/meaning_consent_binding.dart';
import 'package:lifeos/core/localization/country_names.dart';
import 'package:lifeos/core/search/meaning/meaning_consent_control.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class MeaningConsentSection extends ConsumerStatefulWidget {
  const MeaningConsentSection({super.key});

  @override
  ConsumerState<MeaningConsentSection> createState() =>
      _MeaningConsentSectionState();
}

class _MeaningConsentSectionState extends ConsumerState<MeaningConsentSection> {
  MeaningConsentOutcome? _last;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    ScopeService.changes.addListener(_ownerChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(meaningConsentControlProvider)?.retryForget();
    });
  }

  @override
  void dispose() {
    ScopeService.changes.removeListener(_ownerChanged);
    super.dispose();
  }

  /// Another owner: the note of the one before is not shown to them.
  void _ownerChanged() {
    if (!mounted) return;
    setState(() => _last = null);
    ref.read(meaningConsentControlProvider)?.retryForget();
  }

  Future<void> _run(Future<MeaningConsentOutcome> Function() action) async {
    if (_busy) return;
    final generation = ScopeService.generation;
    setState(() => _busy = true);
    MeaningConsentOutcome outcome;
    try {
      outcome = await action();
    } catch (_) {
      outcome = MeaningConsentOutcome.failed;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _last = ScopeService.generation == generation ? outcome : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final control = ref.watch(meaningConsentControlProvider);
    if (control == null || !control.canAsk) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final on = control.granted;
    final who = control.provider.recipient;
    final country = countryName(l10n, control.provider.countryCode);
    // Without the country in the person's language nothing can be agreed to.
    if (country == null && !control.canWithdraw) return const SizedBox.shrink();
    final note = switch (_last) {
      MeaningConsentOutcome.failed => l10n.meaningConsentFailed,
      MeaningConsentOutcome.forgetPending => l10n.meaningConsentForgetPending(
        who,
      ),
      _ => null,
    };
    return Card(
      key: const ValueKey('consent-card-meaning'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.meaningConsentTitle, style: theme.textTheme.titleSmall),
            if (country != null) Text(l10n.meaningConsentBody(who, country)),
            Text(l10n.meaningConsentHealth),
            Text(l10n.meaningConsentRetention(who)),
            Text(l10n.meaningConsentWithdrawNote(who)),
            Text(
              on ? l10n.meaningConsentOn : l10n.meaningConsentOff,
              key: const ValueKey('consent-status-meaning'),
            ),
            if (note != null)
              Text(note, key: const ValueKey('consent-note-meaning')),
            Wrap(
              spacing: 8,
              children: [
                // Also for a consent to an older text, which no longer
                // counts but can still be withdrawn.
                if (on || control.canWithdraw)
                  OutlinedButton(
                    key: const ValueKey('consent-meaning-withdraw'),
                    onPressed: _busy ? null : () => _run(control.withdraw),
                    child: Text(l10n.meaningConsentWithdraw),
                  ),
                if (!on && country != null)
                  FilledButton(
                    key: const ValueKey('consent-meaning-grant'),
                    onPressed: _busy ? null : () => _run(control.grant),
                    child: Text(l10n.meaningConsentGrant),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
