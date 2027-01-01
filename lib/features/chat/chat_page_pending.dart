part of 'chat_page.dart';

/// L2-054: pending notes as a lock, the visible undo of a card and the
/// confirm strip of this surface (moved out of [_ChatPageState]; behaviour
/// unchanged).
extension _ChatPending on _ChatPageState {
  static ConfirmStrip _newStrip() =>
      buildStoryStrip(activeOwner: currentCaptureOwnerRef);

  /// The confirm strip under the messages: at most 60 % of the [room] the
  /// header, the composer and the keyboard leave (desk 19 D: 45 % of the
  /// whole screen pushed Save, Fix and Drop under an open keyboard).
  Widget _stripHost(ConfirmStrip strip, double room) => ConstrainedBox(
    constraints: BoxConstraints(maxHeight: room * .6),
    // Anchored at the bottom: when the items are taller than the room, the
    // buttons of the newest one (Save, Fix, Drop, Undo) stay in sight and
    // the rest scrolls up.
    child: SingleChildScrollView(
      reverse: true,
      child: ConfirmStripHost(
        strip: strip,
        ownerRefNow: currentCaptureOwnerRef,
        onFill: (t) => _ctrl.text = t,
        inputOf: (t, o) async {
          // Read before the wait: the draft of this send, its moment, the
          // language and the kind of chat.
          final inputId = Zone.current[#chatDraft] as String?;
          final at = _draftAt;
          final language = Localizations.localeOf(context).languageCode;
          final temporary = _flowTemporary;
          final currency = await _storyCurrency();
          return typedStoryInput(
            t,
            o,
            // L2-056: the raw draft's id, so a draft worked off again after
            // a cut gives the same item ids (never a second item of one
            // input).
            inputId: inputId,
            now: at,
            appLanguage: language,
            profileCurrency: currency.code,
            currencyChosen: currency.chosen,
            temporary: temporary,
          );
        },
      ),
    ),
  );

  /// How long a send waits for the stored currency. No answer in time =
  /// unknown: the card or strip asks (never guessed, never lost).
  static const _currencyLimit = Duration(seconds: 2);

  /// The currency the finance store keeps (the profile's, else its default)
  /// and whether the person chose it, WAITED for: a provider read once while
  /// it still loads gave null, and every named amount was 'not clear'
  /// (device desk 19). Unreadable storage: unknown, so money asks.
  Future<({String? code, bool chosen})> _storyCurrency() async {
    try {
      // Own timer, cancelled with the page: a store that never answers
      // leaves no timer behind a closed chat.
      final answer = Completer<String?>();
      late final Timer limit;
      limit = Timer(_currencyLimit, () {
        _currencyWaits.remove(limit);
        if (!answer.isCompleted) {
          answer.completeError(TimeoutException('stored currency'));
        }
      });
      _currencyWaits.add(limit);
      ref
          .read(financePlanningRepoProvider)
          .profileCurrency()
          .then(
            (v) {
              limit.cancel();
              _currencyWaits.remove(limit);
              if (!answer.isCompleted) answer.complete(v);
            },
            onError: (Object e) {
              limit.cancel();
              _currencyWaits.remove(limit);
              if (!answer.isCompleted) answer.completeError(e);
            },
          );
      final chosen = await answer.future;
      // The default of [currencyCodeProvider] and of the write port.
      return (code: chosen ?? 'USD', chosen: chosen != null);
    } on Object {
      return (code: null, chosen: false);
    }
  }

  /// Desk 19 C: a strip item newly saved or undone: the area lists are read
  /// again at once (the chat lies over the area screen; its lists stay
  /// alive and would show the old rows until a restart).
  void _onStripChange() {
    final strip = _strip;
    if (strip == null || !mounted) return;
    final now = {
      for (final i in strip.items)
        if (i.state == StripItemState.saved || i.state == StripItemState.undone)
          '${i.itemId}:${i.state.name}',
    };
    final fresh = now.difference(_stripWrote).isNotEmpty;
    _stripWrote
      ..clear()
      ..addAll(now);
    if (!fresh) return;
    _refreshAreas();
  }

  void _refreshAreas() {
    final c = ProviderScope.containerOf(context, listen: false);
    refreshStoryAreas(
      c.invalidate,
      () => c.read(appRefreshProvider.notifier).bump(),
    );
  }

  /// L2-054: the visible undo of a done card. Erases exactly the records
  /// this card wrote, one at a time, with the owner they were written for;
  /// says what really happened.
  Future<void> _undoCard(_Card c) async {
    final ws = c.undoable(_writes);
    if (c.state != _CardState.done || c.undoing || ws.isEmpty) return;
    final s = ChatStrings.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    _setCard(() => c.undoing = true);
    String? fail;
    for (final w in ws) {
      if (w.ownerRef != currentCaptureOwnerRef()) {
        fail = s.editBlocked;
        break;
      }
      try {
        await _oneAtATime(w, s, () async {
          await _eraseRecord(w, s, container);
          return true;
        });
      } on _EraseNotDone catch (e) {
        fail = e.text;
        break;
      } on Object {
        fail = w.eraseStarted ? s.eraseUnfinished : s.eraseNotStarted;
        break;
      }
    }
    if (!mounted) return;
    _setCard(() {
      c.undoing = false;
      c.result = fail ?? s.undone(ws.length);
      c.undoError = fail != null;
    });
  }

  /// L2-054: takes the note's lock before a card of it writes: one write of
  /// a note at a time (whatever card of it is approved), and the mark is
  /// stored BEFORE the records, so after a cut the note is never written
  /// again by itself (see [_processPending]). False: the card writes nothing.
  Future<bool> _lockNote(_Card c, String note, bool Function() stale) async {
    if (!_writingNotes.add(note)) {
      _setCard(() => c.state = _CardState.idle);
      return false;
    }
    final s = ChatStrings.of(context);
    final marked = await _markNote(
      note,
      on: true,
      again: _retriedNotes.contains(note),
    );
    // The mark awaited storage: an account switch meanwhile writes nothing
    // (the mark stays with the note of the old account).
    if (!marked || stale()) {
      _writingNotes.remove(note);
      if (stale()) {
        _revoke(c);
      } else {
        _setCard(() {
          c.state = _CardState.idle;
          c.result = s.failedBeforeWrite;
        });
      }
      return false;
    }
    return true;
  }

  Future<bool> _markNote(
    String id, {
    required bool on,
    bool again = false,
  }) async {
    try {
      return await ref
          .read(chatPendingNotesProvider.notifier)
          .markStarted(id, on: on, again: again);
    } on Object {
      return false;
    }
  }

  /// L2-054: a note whose write had started (the app was cut before it was
  /// removed) may already be saved: it is shown with "send again" and
  /// "delete", never written by itself. The next unmarked note is processed.
  Future<void> _processPending() async {
    final notes = ref.read(chatPendingNotesProvider);
    if (notes.isEmpty || _busy) return;
    final s = ChatStrings.of(context);
    for (final n in notes) {
      if (n.startedAt == null || !_toldStarted.add(n.id)) continue;
      _add(
        _Msg.text(
          _Who.assistant,
          s.pendingMaybeSaved(n.text),
          deleteId: n.id,
          retryId: n.id,
        ),
      );
    }
    final next = notes.where((n) => n.startedAt == null).firstOrNull;
    if (next == null) return;
    await _later(
      () => _handle(next.text, pendingId: next.id, refDate: next.createdAt),
    );
  }

  /// The person's word for a note that may already be saved: processed
  /// again as a new card (nothing is written before its approve).
  Future<void> _retryNote(String id) async {
    if (_busy) return;
    final n = ref
        .read(chatPendingNotesProvider)
        .where((x) => x.id == id)
        .firstOrNull;
    if (n == null || _writingNotes.contains(id)) return;
    // The mark stays until a card of it writes or nothing was written: a cut
    // in between still shows "may already be saved".
    _retriedNotes.add(id);
    await _later(() => _handle(n.text, pendingId: n.id, refDate: n.createdAt));
  }

  /// L2-055: a note processed again later is never saved without asking:
  /// the strip would take the time of now as the time it was written.
  Future<void> _later(Future<void> Function() run) {
    final strip = _strip;
    return strip == null ? run() : strip.withoutAutoSave(run);
  }

  /// Saves the AI's reading of a card; how many entries were written.
  Future<int> _applyAi(_Card c) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final parse = ref.read(aiParseServiceProvider);
    final apply = ref.read(aiEntryApplyServiceProvider);
    final grant = c.grant;
    final input = c.input!;
    final count = await apply.apply(
      c.ai!,
      source: c.aiSource!,
      checkCurrent: () {
        if (grant != null) parse.checkApproved(input, grant);
      },
    );
    if (count > 0) {
      if (mounted && !_flowStale) _lastWriteKind = EditKind.multi;
      invalidateEducationProviders(container.invalidate);
      container.invalidate(aiSleepMinutesProvider);
      container.invalidate(sleepEntriesProvider);
      invalidateFinanceProviders(container.invalidate);
    }
    return count;
  }
}
