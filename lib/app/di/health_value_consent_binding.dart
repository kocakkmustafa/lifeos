/// L2-173 — binds the consent asked before a health value is saved
/// ([HealthValueConsent]) to the consent record and to the question.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/routes/consent_route_path.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/features/privacy/consent/consent_copy.dart';
import 'package:lifeos/features/privacy/consent/health_value_sheet.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// `WidgetRef.read` of the app's root.
typedef HealthConsentReader = T Function<T>(ProviderListenable<T> provider);

/// Called when the app's root starts, before any screen can save. [navigator]:
/// the context of the root navigator, null while there is none.
HealthValueGate bindHealthValueConsent(
  HealthConsentReader read, {
  required BuildContext? Function() navigator,
}) => HealthValueConsent.gate = _ConsentGate(read, navigator);

class _ConsentGate implements HealthValueGate {
  _ConsentGate(this._read, this._navigator);

  final HealthConsentReader _read;
  final BuildContext? Function() _navigator;

  /// Two saves at one moment share one question.
  final _open = <String, Future<bool>>{};

  /// Asked once: after "Not now" the next saves only say that nothing was
  /// saved, until the app starts again. Permissions in Settings stay open.
  final _notNow = <String>{};

  static String? _account(String scope) =>
      scope == ScopeService.guestScope ? null : scope;

  /// From the store, not from the state of the screens: closed at once by a
  /// withdrawal, and closed while the record cannot be read.
  @override
  bool allows(String scope) => _read(
    consentStoreProvider,
  ).read().isGranted(ConsentPurpose.health, accountId: _account(scope));

  @override
  Future<bool> ask(String scope) =>
      _open[scope] ??= _ask(scope).whenComplete(() {
        // No value: `whenComplete` would wait for the question itself.
        _open.remove(scope);
      });

  Future<bool> _ask(String scope) async {
    final context = _navigator();
    if (context == null || !context.mounted) return false;
    if (_notNow.contains(scope)) {
      _say(context, null);
      return false;
    }
    final yes = await askHealthValueConsent(context);
    // The answer is of the person who was asked: never written for another.
    final same =
        ScopeService.currentScope() == scope &&
        _read(consentAccountIdProvider) == _account(scope);
    if (!yes || !same) {
      if (!yes) _notNow.add(scope);
      if (context.mounted) _say(context, null);
      return false;
    }
    // The value is saved as soon as the consent stands on the device; what
    // sends health data waits for the server ([HealthConsentReport]).
    final r = await _read(
      consentServiceProvider,
    ).grant(ConsentPurpose.health, source: 'health.value', reportLater: true);
    if (allows(scope)) return true;
    if (context.mounted) _say(context, r.outcome);
    return false;
  }

  void _say(BuildContext context, ConsentOutcome? outcome) {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (l == null || messenger == null) return;
    final failed = outcome == null
        ? null
        : ConsentCopy.fromL10n(l).outcome(outcome);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(failed ?? l.healthConsentRefused),
          persist: false,
          action: SnackBarAction(
            label: l.consentCardOpen,
            onPressed: () {
              if (context.mounted) GoRouter.of(context).push(consentCenterPath);
            },
          ),
        ),
      );
  }
}
