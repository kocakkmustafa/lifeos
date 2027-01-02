import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/erase_offer.dart';
import 'package:lifeos/features/settings/account_deletion_flow.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/store_subscriptions.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

/// Account deletion as the person sees it: the confirmation dialog, the
/// deletion itself, its outcome and, when the server part fails, the failure
/// screen with a new attempt. Opened from Settings and from the age lock.
///
/// [openSignIn] replaces opening the existing sign-in screen (`/auth`) in
/// tests; it resolves true when the person signed in.
Future<void> showAccountDeletion(
  BuildContext context,
  WidgetRef ref, {
  Future<bool> Function(BuildContext context)? openSignIn,
  @visibleForTesting Future<bool> Function()? openSubscriptions,
}) async {
  final l10n = AppLocalizations.of(context)!;
  // The account the person sees while typing the confirmation word.
  final confirmedFor = ref.read(authServiceProvider).currentUser?.id;
  final confirmed = await _confirmErasure(
    context,
    title: l10n.settingsDeleteDialogTitle,
    intro: l10n.settingsDeleteDialogIntro,
    bullets: [
      l10n.settingsDeleteDialogBulletData,
      l10n.settingsDeleteDialogBulletSubscription,
    ],
    // Deleting the account does not end a store subscription: its page is
    // one tap away, before anything is deleted.
    manageSubscription: openSubscriptions ?? openStoreSubscriptions,
    warning: l10n.settingsDeleteDialogBulletIrreversible,
    button: l10n.settingsDeleteAccountButton,
  );
  if (!context.mounted) return;
  if (!confirmed) return;
  void showMessage(String text, {bool stays = false}) {
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      stays
          ? stayingSnackBar(text, matter: Matter.accountDeletion)
          : SnackBar(content: Semantics(liveRegion: true, child: Text(text))),
    );
  }

  // LIFE-DEL-02, L2-141: remote deletion first, then this account's data on
  // this device; the guest area and other accounts stay, and the whole device
  // is wiped (restart from onboarding) only when nobody else has data here.
  // A remote deletion that fails or cannot be
  // confirmed erases nothing on the device: the failure screen says what is
  // still there and offers a new attempt (the confirmation is not asked again).
  // LIFE-181: a stale sign-in asks for ONE fresh sign-in, then retries once.
  // A new attempt is for the account that was confirmed, never for one that
  // became current while the failure screen was open.
  for (;;) {
    final auth = ref.read(authServiceProvider);
    if (auth.currentUser?.id != confirmedFor) {
      // Says only that this attempt did not start: an earlier one may have
      // reached the server, and the person's own keys may already be gone.
      if (context.mounted) {
        ScaffoldMessenger.of(context).settle(Matter.accountDeletion);
      }
      showMessage(l10n.settingsDeleteOtherAccountNow);
      return;
    }
    final outcome = await runAccountDeletionFlow(
      auth: auth,
      delete: ({required afterFreshSignIn}) => ref
          .read(accountDeletionServiceProvider)
          .deleteAccountAndWipe(afterFreshSignIn: afterFreshSignIn),
      reauthenticate: () => _reauthenticateForDeletion(context, openSignIn),
    );
    if (!context.mounted) return;
    // This attempt has its answer: an earlier one's is over.
    ScaffoldMessenger.of(context).settle(Matter.accountDeletion);
    switch (outcome) {
      case AccountDeletionFlowOutcome.deleted:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.settingsAccountDeletedSnack)),
        );
        await Future.delayed(const Duration(seconds: 1));
        if (context.mounted) context.go('/');
        return;
      case AccountDeletionFlowOutcome.ownerUnavailable:
        // Preflight guarantees that no remote/local deletion was started. Only
        // this typed rejection may promise that the account/records were
        // retained.
        showMessage(l10n.settingsAccountOwnerDeletionUnavailable, stays: true);
        return;
      case AccountDeletionFlowOutcome.reauthenticationCancelled:
        showMessage(l10n.settingsReauthCancelled);
        return;
      case AccountDeletionFlowOutcome.reauthenticatedAsOtherAccount:
        showMessage(l10n.settingsReauthOtherAccount, stays: true);
        return;
      case AccountDeletionFlowOutcome.reauthenticationStillRequired:
        showMessage(l10n.settingsReauthStillRequired, stays: true);
        return;
      case AccountDeletionFlowOutcome.remoteFailed:
        // The service stopped before or at the remote call and erased no
        // record on this device (only the person's own provider keys may
        // already be gone). Say so, and offer a new attempt.
        if (!await _showDeletionNotDone(context)) return;
        if (!context.mounted) return;
      case AccountDeletionFlowOutcome.unconfirmed:
        // The app does not know whether the account is gone: never say it
        // was not deleted.
        showMessage(l10n.settingsDeleteUnconfirmedSnack, stays: true);
        return;
      case AccountDeletionFlowOutcome.failed:
        // Not a typed remote failure: claim nothing about what remains.
        showMessage(l10n.settingsAccountDeleteFailedSnack(l10n.genericError));
        return;
    }
  }
}

/// The failure screen of a deletion whose server part failed or could not be
/// confirmed. True when the person asks for a new attempt.
Future<bool> _showDeletionNotDone(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final palette = LifePalette.of(context);
  final again = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      key: const Key('accountDeletionNotDone'),
      backgroundColor: palette.bgPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Semantics(
        header: true,
        child: Text(l10n.settingsDeleteNotDoneTitle, style: LifeType.h2(ctx)),
      ),
      content: SingleChildScrollView(
        child: Semantics(
          liveRegion: true,
          child: Text(
            l10n.settingsDeleteNotDoneBody,
            style: LifeType.body(ctx).copyWith(fontSize: 14),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(
            l10n.close,
            style: LifeType.body(ctx).copyWith(color: palette.inkTertiary),
          ),
        ),
        ElevatedButton(
          key: const Key('accountDeletionTryAgain'),
          style: ElevatedButton.styleFrom(
            backgroundColor: palette.danger,
            foregroundColor: palette.bgPrimary,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.retry),
        ),
      ],
    ),
  );
  return again == true;
}

/// LIFE-181: explains why, then opens the EXISTING sign-in screen. True
/// only when the user went through it and signed in.
Future<bool> _reauthenticateForDeletion(
  BuildContext context,
  Future<bool> Function(BuildContext context)? openSignIn,
) async {
  if (!context.mounted) return false;
  final l10n = AppLocalizations.of(context)!;
  final palette = LifePalette.of(context);
  final proceed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: palette.bgPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Semantics(
        header: true,
        child: Text(l10n.settingsReauthTitle, style: LifeType.h2(ctx)),
      ),
      content: Text(
        l10n.settingsReauthBody,
        style: LifeType.body(ctx).copyWith(fontSize: 14),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(
            l10n.settingsCancelButton,
            style: LifeType.body(ctx).copyWith(color: palette.inkTertiary),
          ),
        ),
        Semantics(
          button: true,
          label: l10n.settingsReauthButtonSemantics,
          excludeSemantics: true,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.accent,
              foregroundColor: palette.bgPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.settingsReauthButton),
          ),
        ),
      ],
    ),
  );
  if (proceed != true || !context.mounted) return false;
  final open = openSignIn;
  if (open != null) return open(context);
  return await context.push<bool>('/auth') == true;
}

/// The typed-word confirmation shared by every erasing action on this
/// screen family (same word, same layout). True only when the person typed
/// the word and pressed [button].
Future<bool> _confirmErasure(
  BuildContext context, {
  required String title,
  required String intro,
  required List<String> bullets,
  required String warning,
  required String button,
  Future<bool> Function()? manageSubscription,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final confirmWord = l10n.settingsDeleteConfirmWord;
  final confirmCtrl = TextEditingController();
  var subscriptionsUnavailable = false;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: LifePalette.of(context).bgPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      // Title and content scroll together: at large text the title alone can
      // be as tall as a small screen.
      scrollable: true,
      title: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: LifePalette.of(context).danger,
            size: 22,
          ),
          const SizedBox(width: 8),
          Flexible(child: Text(title, style: LifeType.h2(ctx))),
        ],
      ),
      content: StatefulBuilder(
        builder: (ctx, setState) {
          final canDelete =
              confirmCtrl.text.trim().toUpperCase() ==
              confirmWord.toUpperCase();
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(intro, style: LifeType.body(ctx).copyWith(fontSize: 14)),
              const SizedBox(height: 8),
              for (final line in bullets)
                Text(line, style: LifeType.caption(ctx).copyWith(fontSize: 12)),
              if (manageSubscription != null)
                TextButton.icon(
                  key: const Key('accountDeletionManageSubscription'),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: Text(l10n.paywallManageSubscription),
                  onPressed: () async {
                    final opened = await manageSubscription();
                    // Shown inside the dialog: a message below it would
                    // stay hidden behind the dialog.
                    if (ctx.mounted) {
                      setState(() => subscriptionsUnavailable = !opened);
                    }
                  },
                ),
              if (subscriptionsUnavailable)
                Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.genericError,
                    key: const Key('accountDeletionSubscriptionsUnavailable'),
                    style: LifeType.caption(ctx).copyWith(
                      fontSize: 12,
                      color: LifePalette.of(context).danger,
                    ),
                  ),
                ),
              Text(
                warning,
                style: LifeType.caption(
                  ctx,
                ).copyWith(fontSize: 12, color: LifePalette.of(context).danger),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.settingsDeleteConfirmPrompt,
                style: LifeType.caption(ctx).copyWith(fontSize: 12),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: confirmCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  hintText: confirmWord,
                  filled: true,
                  fillColor: LifePalette.of(context).bgInset,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              // Under each other when large text needs the width.
              Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(
                      l10n.settingsCancelButton,
                      style: LifeType.body(
                        ctx,
                      ).copyWith(color: LifePalette.of(context).inkTertiary),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canDelete
                          ? LifePalette.of(context).danger
                          : LifePalette.of(context).line,
                      foregroundColor: LifePalette.of(context).bgPrimary,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: canDelete
                        ? () => Navigator.pop(ctx, true)
                        : null,
                    child: Text(button),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    ),
  );

  return confirmed == true;
}

/// Asks before everything the app has on this phone is erased, offered when
/// the records of a deleted account could not be erased on their own. The app
/// cannot always tell whose the unreadable ones are, so the text says that
/// other people's records here go too. Same typed word as account deletion.
Future<bool> confirmEraseEverything(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return _confirmErasure(
    context,
    title: l10n.settingsEraseEverythingButton,
    intro: l10n.settingsEraseEverythingIntro,
    bullets: [l10n.settingsEraseEverythingOthers],
    warning: l10n.settingsDeleteDialogBulletIrreversible,
    button: l10n.guestEraseButton,
  );
}

/// Erasing for a person without an account (the guest area), offered in
/// Settings and on the age lock, where account deletion has nothing to
/// delete. Same typed-word confirmation as account deletion; nothing is
/// erased before it. Uses the tested local-only path ([AccountDeletionService.wipeLocalDevice] for the
/// guest area); it may also erase the app's own backups (when no other
/// owner's data is found on this phone), so the text says "may".
///
/// Erases only while it is known that nobody is signed in, asked again after
/// the word was typed. True when the records are gone.
Future<bool> showGuestDataErasure(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context)!;
  final confirmed = await _confirmErasure(
    context,
    title: l10n.guestEraseDialogTitle,
    intro: l10n.guestEraseDialogIntro,
    bullets: [
      l10n.guestEraseDialogBulletRecords,
      l10n.guestEraseDialogBulletBackups,
    ],
    warning: l10n.settingsDeleteDialogBulletIrreversible,
    button: l10n.guestEraseButton,
  );
  if (!confirmed || !context.mounted) return false;
  final service = ref.read(accountDeletionServiceProvider);
  var erased = false;
  String message;
  // Nothing else can be tapped while the records go.
  final navigator = Navigator.of(context, rootNavigator: true);
  final waiting = DialogRoute<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: Center(
        child: CircularProgressIndicator(semanticsLabel: l10n.loading),
      ),
    ),
  );
  unawaited(navigator.push(waiting));
  try {
    if (!await isKnownGuest(ref)) throw const AccountOwnerPurgeUnavailable();
    // Not `ref` after this: the erase renews what it reads.
    await service.wipeLocalDevice();
    erased = true;
    message = l10n.guestErasedSnack;
  } catch (_) {
    // A refusal can also come after the person's own keys were removed:
    // never promise that nothing was erased.
    message = l10n.guestEraseFailedSnack;
  } finally {
    if (waiting.isActive) navigator.removeRoute(waiting);
  }
  if (!context.mounted) return erased;
  ScaffoldMessenger.of(context).settle(Matter.guestErase);
  ScaffoldMessenger.of(context).showSnackBar(
    erased
        ? SnackBar(content: Semantics(liveRegion: true, child: Text(message)))
        : stayingSnackBar(message, matter: Matter.guestErase),
  );
  return erased;
}
