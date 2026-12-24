part of 'chat_page.dart';

/// L2-054: pending notes as a lock, the visible undo of a card and the
/// confirm strip of this surface (moved out of [_ChatPageState]; behaviour
/// unchanged).
extension _ChatPending on _ChatPageState {
  static ConfirmStrip _newStrip() {
    final kinds = StoryKinds.live();
    return ConfirmStrip(
      commit: StoryCommit(
        kinds: kinds,
        activeOwner: currentCaptureOwnerRef,
        // The gate's journal reader comes with its journal; until then a
        // repeated key is never answered "saved" (the item stays open).
        isUndone: (_) async => throw UnsupportedError('journal reader'),
      ),
      kinds: kinds,
    );
  }

  /// The confirm strip under the messages, at most 45 % of the screen.
  Widget _stripHost(ConfirmStrip strip) => ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .45,
    ),
    child: SingleChildScrollView(
      child: ConfirmStripHost(
        strip: strip,
        ownerRefNow: currentCaptureOwnerRef,
        inputOf: (t, o) => typedStoryInput(
          t,
          o,
          // L2-056: the raw draft's id, so a draft worked off again after a
          // cut gives the same item ids (never a second item of one input).
          inputId: Zone.current[#chatDraft] as String?,
          now: _draftAt,
          appLanguage: Localizations.localeOf(context).languageCode,
          profileCurrency: ref.read(currencyCodeProvider).asData?.value,
          temporary: _flowTemporary,
        ),
      ),
    ),
  );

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
}
