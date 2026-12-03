import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/l10n/app_localizations.dart';

String authFailureMessage(AppLocalizations loc, AuthFailureKind failure) =>
    switch (failure) {
      AuthFailureKind.credentialsMismatch => loc.authErrorCredentialsMismatch,
      AuthFailureKind.emailUnconfirmed => loc.authErrorEmailUnconfirmed,
      AuthFailureKind.rateLimited => loc.authErrorRateLimited,
      AuthFailureKind.offline => loc.authErrorOffline,
      AuthFailureKind.recoveryExpired => loc.authErrorRecoveryExpired,
      AuthFailureKind.sessionExpired => loc.authErrorSessionExpired,
      AuthFailureKind.sessionChanged => loc.authErrorSessionChanged,
      AuthFailureKind.passwordPolicy => loc.authErrorPasswordPolicy,
      AuthFailureKind.unavailable => loc.authErrorUnavailable,
      AuthFailureKind.notInThisVersion => loc.authErrorNotInThisVersion,
    };
