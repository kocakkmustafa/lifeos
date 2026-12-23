import 'package:lifeos/core/services/purchase_verification.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// What the user reads when a restore brought no right (L2-181).
String restoreRefusalText(AppLocalizations l10n, RestoreRefusal refusal) =>
    switch (refusal) {
      RestoreRefusal.otherAccount => l10n.restoreRefusedOtherAccount,
      RestoreRefusal.signIn => l10n.restoreRefusedSignIn,
      RestoreRefusal.notConfirmed => l10n.restoreRefusedNotConfirmed,
      RestoreRefusal.unreachable => l10n.restoreRefusedUnreachable,
    };
