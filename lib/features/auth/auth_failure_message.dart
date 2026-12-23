import 'package:lifeos/core/security/password_policy.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Localized text for a [PasswordPolicy] rule id. An unknown id falls back to
/// the rule's English description so a new rule never renders blank.
String passwordRuleText(AppLocalizations loc, String ruleId) =>
    switch (ruleId) {
      'min_length' => loc.authPasswordRuleMinLength,
      'uppercase' => loc.authPasswordRuleUppercase,
      'lowercase' => loc.authPasswordRuleLowercase,
      'digit' => loc.authPasswordRuleDigit,
      'special' => loc.authPasswordRuleSpecial,
      _ =>
        PasswordPolicy.rules
            .firstWhere(
              (rule) => rule.id == ruleId,
              orElse: () =>
                  const PasswordRule(id: '', description: '', pattern: null),
            )
            .description,
    };

String authFailureMessage(AppLocalizations loc, AuthFailureKind failure) =>
    switch (failure) {
      AuthFailureKind.credentialsMismatch => loc.authErrorCredentialsMismatch,
      AuthFailureKind.emailUnconfirmed => loc.authErrorEmailUnconfirmed,
      AuthFailureKind.rateLimited => loc.authErrorRateLimited,
      AuthFailureKind.offline => loc.authErrorOffline,
      AuthFailureKind.recoveryExpired => loc.authErrorRecoveryExpired,
      AuthFailureKind.sessionExpired => loc.authErrorSessionExpired,
      AuthFailureKind.sessionEnded => loc.authErrorSessionEnded,
      AuthFailureKind.sessionChanged => loc.authErrorSessionChanged,
      AuthFailureKind.passwordPolicy => loc.authErrorPasswordPolicy,
      AuthFailureKind.emailAlreadyRegistered =>
        loc.authErrorEmailAlreadyRegistered,
      AuthFailureKind.captchaFailed => loc.authErrorCaptchaFailed,
      AuthFailureKind.unavailable => loc.authErrorUnavailable,
      AuthFailureKind.notInThisVersion => loc.authErrorNotInThisVersion,
    };
