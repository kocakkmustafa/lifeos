/// L2-102 — `/ritual/<slot>`: the morning or evening ritual as one short
/// conversation, one question per area in use. An answer is a sentence of
/// the person: crisis check first, then `routeMessage` and the confirm
/// strip, where each proposal is its own item, chosen or dropped alone; a
/// chosen one is one journaled write through the gate, undoable alone. The
/// ritual itself writes no record; it keeps only its day ledger.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/core/safety/crisis_signal.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/features/brain/presentation/related_records_line.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart'
    show currencyCodeProvider;
import 'package:lifeos/features/ritual/ritual_providers.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_hook.dart';
import 'package:lifeos/features/story/confirm_strip_view.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/ai_safety.dart';

/// Makes the confirm strip of one ritual on the ritual's clock (its checks
/// at save, such as "not a future day", read the answer's moment, not the
/// wall); tests pass a strip with the kinds and the commit of the real gate.
final ritualStripProvider =
    Provider<
      ConfirmStrip Function(String Function() owner, DateTime Function() clock)
    >(
      (_) =>
          (owner, clock) => buildStoryStrip(activeOwner: owner, clock: clock),
    );

enum _Phase {
  loading,
  asking,
  done,
  settled,
  skipped,
  off,
  ended,
  otherOwner,
  unreadable,
}

class RitualScreen extends ConsumerStatefulWidget {
  const RitualScreen({super.key, required this.slot});

  final RitualSlot slot;

  @override
  ConsumerState<RitualScreen> createState() => _RitualScreenState();
}

class _RitualScreenState extends ConsumerState<RitualScreen> {
  final _ctrl = TextEditingController();
  late final ConfirmStrip _strip;
  late final String Function() _ownerNow;
  late final DateTime Function() _clock;
  late final RitualLedger _ledger;
  late final String _owner;
  late final DateTime _openedAt;
  _Phase _phase = _Phase.loading;
  List<RitualQuestion> _questions = const [];
  int _index = 0;
  bool _busy = false;
  bool _nothingTaken = false;

  DateTime get _day => ritualDay(_openedAt);

  /// The strip's moment: the same as an answer's (now on the ritual's date,
  /// else the opening), so a day of the ritual is never taken for a future
  /// or a past one.
  DateTime _stripNow() {
    final now = _clock();
    return ritualAnswerMoment(_openedAt, now) ?? now;
  }

  @override
  void initState() {
    super.initState();
    _ownerNow = ref.read(ritualOwnerProvider);
    _clock = ref.read(ritualClockProvider);
    _ledger = ref.read(ritualLedgerProvider);
    _owner = _ownerNow();
    _openedAt = _clock();
    _strip = ref.read(ritualStripProvider)(_ownerNow, _stripNow);
    unawaited(_load());
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _strip.dispose();
    super.dispose();
  }

  void _set(_Phase phase) {
    if (!mounted) return;
    setState(() => _phase = phase);
  }

  /// Reads the due slot again (the Today card).
  void _refreshDue() {
    if (!mounted) return;
    ref.read(ritualDueProvider.notifier).refresh();
  }

  Future<void> _load() async {
    final slot = widget.slot;
    try {
      if (await _ledger.isOff(_owner)) return _set(_Phase.off);
      final status = await _ledger.status(_owner, _day, slot);
      if (status == RitualDayStatus.finished ||
          status == RitualDayStatus.skipped) {
        return _set(_Phase.settled);
      }
      // Listened while read: the provider is dropped when nobody holds it.
      final areas = ref.listenManual(ritualAreasProvider.future, (_, _) {});
      final Set<RitualArea> inUse;
      try {
        inUse = await areas.read();
      } finally {
        areas.close();
      }
      final questions = await ritualQuestionsFor(
        _ledger,
        owner: _owner,
        slot: slot,
        now: _openedAt,
        inUse: inUse,
        healthAllowed: ref.read(ritualHealthAllowedProvider)(_owner),
      );
      if (!mounted) return;
      if (questions.isEmpty) {
        await _mark(RitualDayStatus.finished);
        return _set(_Phase.settled);
      }
      // A new list (after off and on again): from its first question.
      _questions = questions;
      _index = 0;
      _nothingTaken = false;
      await _mark(RitualDayStatus.started);
      _set(_Phase.asking);
    } on Object {
      // An unreadable ledger asks nothing (never twice), and says so.
      _set(_Phase.unreadable);
    }
  }

  Future<void> _mark(RitualDayStatus status) async {
    try {
      await _ledger.mark(_owner, _day, widget.slot, status);
    } on Object {
      // Kept in memory for this process; the next change writes it.
    }
    _refreshDue();
  }

  Future<void> _settle(RitualQuestion q) async {
    try {
      await _ledger.answer(_owner, _day, q);
    } on Object {
      // Kept in memory for this process; the next change writes it.
    }
  }

  /// The profile currency, awaited: nobody else on this screen holds the
  /// provider, so a plain read would be loading (null) and every amount
  /// would count as another currency, never savable. Null when unreadable.
  Future<String?> _profileCurrency() async {
    final sub = ref.listenManual(currencyCodeProvider.future, (_, _) {});
    try {
      return await sub.read();
    } on Object {
      return null;
    } finally {
      sub.close();
    }
  }

  /// False when the ritual may take nothing now: another owner signed in,
  /// or open too long. Says which.
  DateTime? _answerMoment() {
    if (_ownerNow() != _owner) {
      _set(_Phase.otherOwner);
      return null;
    }
    final at = ritualAnswerMoment(_openedAt, _clock());
    if (at == null) _set(_Phase.ended);
    return at;
  }

  Future<void> _next() async {
    if (_index + 1 >= _questions.length) {
      await _mark(RitualDayStatus.finished);
      _set(_Phase.done);
      return;
    }
    if (mounted) setState(() => _index++);
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _busy || _phase != _Phase.asking) return;
    // Safety first, as in the chat, before any other check: nothing of the
    // sentence is kept.
    if (looksLikeCrisis(text)) {
      _ctrl.clear();
      FocusScope.of(context).unfocus();
      await showCrisisSupport(context);
      return;
    }
    final moment = _answerMoment();
    if (moment == null) return;
    final q = _questions[_index];
    final language = Localizations.localeOf(context).languageCode;
    setState(() => _busy = true);
    String? rest;
    try {
      final currency = await _profileCurrency();
      if (!mounted) return;
      final hook = confirmStripHook(
        strip: _strip,
        ownerRefNow: _ownerNow,
        clock: () => moment,
        inputOf: (t, o) => typedStoryInput(
          t,
          o,
          now: moment,
          appLanguage: language,
          profileCurrency: currency,
        ),
      );
      rest = (await hook(
        routeMessage(text, appLanguage: language, now: moment),
        text,
      ))?.rest;
    } on Object {
      rest = null;
    }
    if (!mounted) return;
    _ctrl.clear();
    _nothingTaken = rest == null;
    await _settle(q);
    if (!mounted) return;
    setState(() => _busy = false);
    if (_phase != _Phase.asking) return;
    await _next();
  }

  Future<void> _skip() async {
    if (_busy || _phase != _Phase.asking) return;
    // Another owner or a ritual open too long marks nothing.
    if (_answerMoment() == null) return;
    setState(() => _busy = true);
    _nothingTaken = false;
    await _settle(_questions[_index]);
    if (!mounted) return;
    setState(() => _busy = false);
    if (_phase != _Phase.asking) return;
    await _next();
  }

  Future<void> _notToday() async {
    if (_busy || _phase != _Phase.asking) return;
    if (_answerMoment() == null) return;
    setState(() => _busy = true);
    await _mark(RitualDayStatus.skipped);
    if (!mounted) return;
    _busy = false;
    _set(_Phase.skipped);
  }

  Future<void> _setOff(bool off) async {
    // Only the owner who opened it switches their ritual off or on.
    if (_ownerNow() != _owner) return _set(_Phase.otherOwner);
    if (!off && ritualAnswerMoment(_openedAt, _clock()) == null) {
      return _set(_Phase.ended);
    }
    try {
      await _ledger.setOff(_owner, off);
    } on Object {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.maybeOf(
        context,
      )?.showSnackBar(SnackBar(content: Text(l10n.ritualChoiceNotKept)));
      return;
    }
    _refreshDue();
    if (off) return _set(_Phase.off);
    _set(_Phase.loading);
    await _load();
  }

  String _question(AppLocalizations l10n, RitualQuestion q) => switch (q) {
    RitualQuestion.sleep => l10n.ritualQuestionSleep,
    RitualQuestion.intention => l10n.ritualQuestionIntention,
    RitualQuestion.mood => l10n.ritualQuestionMood,
    RitualQuestion.spend => l10n.ritualQuestionSpend,
    RitualQuestion.learn => l10n.ritualQuestionLearn,
    RitualQuestion.done => l10n.ritualQuestionDone,
    RitualQuestion.vehicle => l10n.ritualQuestionVehicle,
    RitualQuestion.open => l10n.ritualQuestionOpen,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final morning = widget.slot == RitualSlot.morning;
    final otherDay = ritualDateKey(_clock()) != ritualDateKey(_openedAt);
    final children = <Widget>[
      if (otherDay && (_phase == _Phase.asking || _phase == _Phase.done))
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            l10n.ritualDayNote(
              MaterialLocalizations.of(context).formatMediumDate(_day),
            ),
            key: const ValueKey('ritual-day-note'),
            style: LifeType.caption(context),
          ),
        ),
      ..._body(context, l10n, morning),
      const SizedBox(height: 16),
      ConfirmStripView(strip: _strip, ownerRefNow: _ownerNow),
    ];
    return LifeScreenScaffold(
      title: morning ? l10n.ritualTitleMorning : l10n.ritualTitleEvening,
      showBack: true,
      // No switch once the ritual is over or another owner is in.
      trailing:
          _phase == _Phase.loading ||
              _phase == _Phase.otherOwner ||
              _phase == _Phase.unreadable ||
              _phase == _Phase.ended
          ? null
          : TextButton(
              key: const ValueKey('ritual-switch'),
              onPressed: _busy ? null : () => _setOff(_phase != _Phase.off),
              child: Text(
                _phase == _Phase.off ? l10n.ritualTurnOn : l10n.ritualTurnOff,
              ),
            ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: children,
      ),
    );
  }

  List<Widget> _body(
    BuildContext context,
    AppLocalizations l10n,
    bool morning,
  ) {
    Widget line(String key, String text) =>
        Text(text, key: ValueKey(key), style: LifeType.body(context));
    Widget back() => Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        key: const ValueKey('ritual-back'),
        onPressed: () =>
            context.canPop() ? context.pop() : context.go('/today'),
        child: Text(l10n.ritualBackToToday),
      ),
    );
    switch (_phase) {
      case _Phase.loading:
        return const [Center(child: CircularProgressIndicator())];
      case _Phase.done:
        return [
          if (_nothingTaken)
            line('ritual-nothing-taken', l10n.ritualNothingTaken),
          line(
            'ritual-done',
            morning ? l10n.ritualDoneMorning : l10n.ritualDoneEvening,
          ),
          back(),
        ];
      case _Phase.settled:
        return [line('ritual-settled', l10n.ritualSettled), back()];
      case _Phase.skipped:
        return [line('ritual-skipped', l10n.ritualSkipped), back()];
      case _Phase.off:
        return [line('ritual-off', l10n.ritualIsOff), back()];
      case _Phase.ended:
        return [line('ritual-ended', l10n.ritualEnded), back()];
      case _Phase.otherOwner:
        return [line('ritual-other-owner', l10n.ritualOtherAccount), back()];
      case _Phase.unreadable:
        return [line('ritual-unreadable', l10n.nehirLoadError), back()];
      case _Phase.asking:
        final q = _questions[_index];
        return [
          Text(
            l10n.ritualStep(_index + 1, _questions.length),
            style: LifeType.label(context),
          ),
          const SizedBox(height: 8),
          Text(
            _question(l10n, q),
            key: ValueKey('ritual-question-${q.name}'),
            style: LifeType.cardTitle(context),
          ),
          if (_nothingTaken) ...[
            const SizedBox(height: 8),
            line('ritual-nothing-taken', l10n.ritualNothingTaken),
          ],
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('ritual-input'),
            controller: _ctrl,
            enabled: !_busy,
            minLines: 1,
            maxLines: 4,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _send(),
            decoration: InputDecoration(hintText: l10n.ritualAnswerHint),
          ),
          RelatedRecordsLine(draft: _ctrl),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                key: const ValueKey('ritual-send'),
                onPressed: _busy ? null : _send,
                child: Text(l10n.ritualSend),
              ),
              OutlinedButton(
                key: const ValueKey('ritual-skip'),
                onPressed: _busy ? null : _skip,
                child: Text(l10n.ritualSkip),
              ),
              TextButton(
                key: const ValueKey('ritual-not-today'),
                onPressed: _busy ? null : _notToday,
                child: Text(l10n.ritualNotToday),
              ),
            ],
          ),
        ];
    }
  }
}
