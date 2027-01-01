import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/guest_memory_move.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

/// L2-022: asks once, after a sign-in, whether the guest area's memory moves
/// to this account. Draws nothing itself; the app shell hosts it.
///
/// "Keep separate" and the back button both leave everything where it is.
/// Closing the app is no answer: the question comes back at the next start.
class GuestMemoryQuestion extends ConsumerStatefulWidget {
  const GuestMemoryQuestion({super.key});

  @override
  ConsumerState<GuestMemoryQuestion> createState() =>
      _GuestMemoryQuestionState();
}

class _GuestMemoryQuestionState extends ConsumerState<GuestMemoryQuestion> {
  bool _open = false;

  /// Answered in this run. An answer that could not be stored must not bring
  /// the question back at once; it returns at the next start.
  String? _answeredScope;

  Future<void> _ask(GuestMemoryOffer offer) async {
    if (_open || !mounted || offer.scope != ScopeService.currentScope()) return;
    _open = true;
    try {
      if (await askGuestMemory(context, ref, offer)) {
        _answeredScope = offer.scope;
      }
    } finally {
      _open = false;
      // An offer for the next account may have arrived meanwhile.
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final offer = ref.watch(guestMemoryOfferProvider).value;
    // Not over the sign-in page: closing that page would close the question.
    final onTop = ModalRoute.isCurrentOf(context) ?? true;
    if (offer != null &&
        !offer.answered &&
        offer.scope != _answeredScope &&
        onTop &&
        !_open) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _ask(offer));
    }
    return const SizedBox.shrink();
  }
}

/// Shows the question for [offer] and carries the answer out. False: the
/// question was closed without an answer.
Future<bool> askGuestMemory(
  BuildContext context,
  WidgetRef ref,
  GuestMemoryOffer offer,
) async {
  final move = ref.read(guestMemoryMoveProvider);
  final messenger = ScaffoldMessenger.maybeOf(context);
  final l10n = AppLocalizations.of(context)!;
  final navigator = Navigator.of(context, rootNavigator: true);
  final route = DialogRoute<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _GuestMemoryDialog(offer: offer),
  );
  // The question names one account: it goes away with it, unanswered.
  void onAccountChange() {
    if (route.isActive) navigator.removeRoute(route);
  }

  ScopeService.changes.addListener(onAccountChange);
  final bool? yes;
  try {
    yes = await navigator.push(route);
  } finally {
    ScopeService.changes.removeListener(onAccountChange);
  }
  if (offer.scope != ScopeService.currentScope()) return false;
  // Closed by something else, for example a link that opens another page.
  if (yes == null) return false;
  if (yes) {
    _tell(messenger, l10n, await move.accept(offer.scope), offer.staying);
  } else {
    await move.decline(offer.scope);
  }
  return true;
}

void _tell(
  ScaffoldMessengerState? messenger,
  AppLocalizations l10n,
  GuestMemoryMoveResult result,
  int staying,
) {
  if (messenger == null || !messenger.mounted) return;
  messenger.settle(Matter.guestMemory);
  final text = switch (result) {
    GuestMemoryMoveResult.moved =>
      staying == 0
          ? l10n.guestMemoryMoved
          : '${l10n.guestMemoryMoved} ${l10n.guestMemoryStaying(staying)}',
    GuestMemoryMoveResult.unfinished => l10n.guestMemoryUnfinished,
    GuestMemoryMoveResult.notStarted => l10n.guestMemoryNotMoved,
  };
  // Long only when something stayed behind.
  if (result == GuestMemoryMoveResult.moved && staying > 0) {
    messenger.showSnackBar(stayingSnackBar(text, matter: Matter.guestMemory));
  } else {
    messenger.showSnackBar(
      SnackBar(duration: const Duration(seconds: 8), content: Text(text)),
    );
  }
}

class _GuestMemoryDialog extends ConsumerWidget {
  const _GuestMemoryDialog({required this.offer});

  final GuestMemoryOffer offer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final email = ref.watch(authServiceProvider).currentUser?.email ?? '';
    final screen = watchAiAvailable(ref)
        ? l10n.settingsRowAiMemoryTitle
        : l10n.settingsRowMemoryTitle;
    Widget line(String text, {bool strong = false}) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: LifeType.body(context).copyWith(
          color: strong ? p.inkPrimary : p.inkSecondary,
          fontWeight: strong ? FontWeight.w600 : null,
        ),
      ),
    );
    final dialog = AlertDialog(
      backgroundColor: p.bgPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      scrollable: true,
      title: Text(l10n.guestMemoryTitle, style: LifeType.h2(context)),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          line(l10n.guestMemoryWhat),
          line(l10n.guestMemoryCount(offer.total), strong: true),
          if (offer.staying > 0) line(l10n.guestMemoryStaying(offer.staying)),
          line(
            email.isEmpty
                ? l10n.guestMemoryToThisAccount
                : l10n.guestMemoryToAccount(email),
            strong: true,
          ),
          line(l10n.guestMemoryYesMeans),
          line(l10n.guestMemoryNoMeans(screen)),
          line(l10n.guestMemoryMoneyStays),
          if (offer.tookGuestRecords case final took?)
            line(
              took ? l10n.guestMemoryRecordsHere : l10n.guestMemoryRecordsStay,
            ),
        ],
      ),
      actions: [
        TextButton(
          key: const Key('guestMemoryKeep'),
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.guestMemoryKeep),
        ),
        ElevatedButton(
          key: const Key('guestMemoryMove'),
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.guestMemoryMove),
        ),
      ],
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, false); // the back button is a no
      },
      child: dialog,
    );
  }
}

/// The same choice on the memory screen, as long as something can still move.
class GuestMemoryCard extends ConsumerStatefulWidget {
  const GuestMemoryCard({super.key});

  @override
  ConsumerState<GuestMemoryCard> createState() => _GuestMemoryCardState();
}

class _GuestMemoryCardState extends ConsumerState<GuestMemoryCard> {
  bool _busy = false;

  Future<void> _start(GuestMemoryOffer offer) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (offer.unfinished) {
        // The answer was already yes; go on without asking again.
        final messenger = ScaffoldMessenger.maybeOf(context);
        final l10n = AppLocalizations.of(context)!;
        final move = ref.read(guestMemoryMoveProvider);
        _tell(messenger, l10n, await move.accept(offer.scope), offer.staying);
      } else {
        await askGuestMemory(context, ref, offer);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final offer = ref.watch(guestMemoryOfferProvider).value;
    if (offer == null || offer.scope != ScopeService.currentScope()) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: LifeCard(
        title: l10n.guestMemoryCardTitle,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              offer.unfinished
                  ? l10n.guestMemoryUnfinished
                  : l10n.guestMemoryCount(offer.total),
              style: LifeType.body(context),
            ),
            const SizedBox(height: 8),
            TextButton(
              key: const Key('guestMemoryCardMove'),
              onPressed: _busy ? null : () => unawaited(_start(offer)),
              child: Text(l10n.guestMemoryMove),
            ),
          ],
        ),
      ),
    );
  }
}
