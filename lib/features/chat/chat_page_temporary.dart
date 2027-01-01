part of 'chat_page.dart';

/// L2-057 — the temporary chat. While it is on nothing of the chat is kept:
/// no raw draft, no kept field text, no strip log, no pending note, no
/// photo in the held folder, no shared draft copy; an AI request goes out
/// marked temporary, so the server keeps no fingerprint of its text. A
/// record the person saves stays (they chose it); its origin holds no
/// words. Leaving it (switching it off, closing the chat, another account)
/// lets go of everything it showed. Nothing is written for it, so a cut of
/// the app leaves nothing either; the flag itself lives only in memory.
extension _ChatTemporary on _ChatPageState {
  bool get _temporary => _drafts.temporary;

  /// The flow now runs in a temporary chat (taken when the flow began).
  bool get _flowTemporary => Zone.current[#chatTemporary] == true;

  /// A record saved from a temporary chat keeps none of the person's words:
  /// the candidate row's text, its twin fingerprint, its source key and a
  /// finance entry's note are all made from `raw`, so it is written empty.
  /// The undo looks the record up by the same empty text.
  List<CaptureCandidate> _wordless(List<CaptureCandidate> list) =>
      !_flowTemporary
      ? list
      : [
          for (final x in list)
            CaptureCandidate(
              kind: x.kind,
              raw: '',
              provenance: x.provenance,
              amount: x.amount,
              unit: x.unit,
              date: x.date,
              status: x.status,
            ),
        ];

  /// The conversation on screen ends: open cards can no longer write and
  /// flows still running drop their answers; the conversation, a half
  /// PSS-10, a waiting edit and this session's write log go (an account
  /// switch, a temporary chat begun or left).
  void _endConversation() {
    _epoch++;
    _busy = false;
    // A kept photo stays with its account and is shown when that chat is
    // back; data being erased takes it along.
    _deletePhotos(stored: !BackupLifecycle.isWiping);
    _openDays.clear();
    _setCard(() {
      for (final m in _msgs) {
        final card = m.card;
        if (card != null && card.state == _CardState.busy) {
          card.state = _CardState.dismissed;
        }
      }
      _msgs.clear();
      _pss = null;
      _pssTrigger = '';
      _pendingEdit = null;
      _writes.clear();
      _lastWriteKind = null;
      _promptShown = false;
    });
    if (_drafts.temporary) _leaveTemporary();
  }

  /// What the temporary chat leaves in memory goes: the text of the field
  /// (not when the page closes: it goes with the page), its strip items and
  /// the day questions. The field is emptied while the flag still holds, so
  /// the normal chat's shared copy is not touched.
  void _leaveTemporary({bool closing = false}) {
    if (!closing) _setFieldQuietly('');
    _drafts.temporary = false;
    // Closing, the strip goes with the page.
    if (!closing) _strip?.dropTemporary();
    final clear = _drafts.clearOpenDays;
    // A provider is not changed while the tree finalizes (the page closes).
    if (clear != null) closing ? Future.microtask(clear) : clear();
  }

  /// Switches the temporary chat on or off; the conversation shown ends
  /// either way. Off, the normal chat's kept field and drafts come back.
  void _setTemporary(bool on) {
    if (on == _drafts.temporary || _busy || _listening || _voiceStarting) {
      return;
    }
    // The normal field's waiting keep is done before the field is emptied.
    _flushComposer();
    // The normal chat's drafts and kept photos stay stored: this page only
    // lets go of them, and works them off again when the normal chat is
    // back (a draft whose card began to write comes back as "may be saved").
    _photos.removeWhere(_drafts.photos.containsKey);
    _drafts.forget();
    _endConversation();
    if (on) {
      _drafts.temporary = true;
      _setFieldQuietly('');
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => _resumeDrafts());
    }
    if (mounted) _setCard(() {});
  }

  /// The switch in the header.
  Widget _temporarySwitch(BuildContext context, ChatStrings s) => IconButton(
    key: const ValueKey('chat-temporary'),
    tooltip: _temporary ? s.temporaryEnd : s.temporaryStart,
    constraints: const BoxConstraints(
      minWidth: kLifeTouchTarget,
      minHeight: kLifeTouchTarget,
    ),
    isSelected: _temporary,
    onPressed: _busy || _listening || _voiceStarting
        ? null
        : () => _setTemporary(!_temporary),
    icon: Icon(
      _temporary ? Icons.visibility_off_rounded : Icons.visibility_off_outlined,
      color: LifePalette.of(context).accent,
    ),
  );

  /// Says what the temporary chat keeps and who may receive its words.
  Widget _temporaryBanner(
    BuildContext context,
    ChatStrings s,
    bool aiOn,
  ) => Padding(
    key: const ValueKey('chat-temporary-banner'),
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
    child: Semantics(
      liveRegion: true,
      child: Text(
        '${s.temporaryBanner} ${aiOn ? s.temporaryToAi : s.temporaryToPhone}',
        style: LifeType.caption(
          context,
        ).copyWith(color: LifePalette.of(context).inkSecondary),
      ),
    ),
  );
}
