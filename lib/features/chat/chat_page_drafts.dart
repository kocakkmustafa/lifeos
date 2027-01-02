part of 'chat_page.dart';

/// L2-056: what the raw drafts of this page need in memory.
class _Drafts {
  /// Sent drafts of this session not settled yet, with the scope they were
  /// kept in. Emptied on an account switch: the old account's drafts stay
  /// stored and are worked off when that account opens the chat again.
  final scopeOf = <String, String>{};

  /// Drafts being worked off now (no card yet): never let go meanwhile.
  final handling = <String>{};

  /// Drafts whose card write runs now (one at a time per draft).
  final writing = <String>{};

  /// Drafts this session marked as being written; a later card of the same
  /// draft may write after the mark (the person's word on that card).
  final marked = <String>{};

  /// Drafts a card of which wrote: the mark stays until the draft goes.
  final wrote = <String>{};

  /// Kept photos: path -> (draft id, scope).
  final photos = <String, (String, String)>{};

  /// Photo drafts whose file is on its way into the held folder now (kept
  /// over a switch: the file still arrives).
  final keeping = <String>{};

  ChatRawDraftStore? store;

  /// The scope each owner's strip log is kept in (kept over a switch: a
  /// late answer of the old account goes to its own place).
  final ownerScope = <String, String>{};

  /// Owners whose kept strip log this page has revived (before that a keep
  /// adds to the kept log instead of replacing it).
  final revived = <String>{};

  /// When each sent draft was written (its words are read on that day).
  final atOf = <String, DateTime>{};

  /// A resume was asked for while one ran (an account switch).
  bool resumeAgain = false;

  /// A resume was asked for while data was being erased: done after it.
  bool resumeAfterErase = false;

  /// Words of the field came from dictation.
  bool voice = false;

  /// The field is changed by the page itself (restore, account switch):
  /// nothing is stored for it.
  bool quiet = false;
  Timer? composerTimer;
  String? composerScope;
  bool resuming = false;

  /// L2-057: the page is a temporary chat now: nothing of it is kept.
  bool temporary = false;

  /// Empties the day questions of the chat (read once at start: the page's
  /// close may not use ref).
  void Function()? clearOpenDays;

  void forget() {
    scopeOf.clear();
    handling.clear();
    writing.clear();
    marked.clear();
    wrote.clear();
    photos.clear();
    atOf.clear();
    voice = false;
    composerTimer?.cancel();
  }
}

/// L2-056: raw drafts of text, voice and chosen photos. A sent text is kept
/// before it is worked off and lets go only when every card of it is
/// settled; a card marks it BEFORE it writes, so after a cut a draft is
/// worked off again only when nothing of it was written, else it is shown
/// as "may already be saved". The text being written and the chosen photos
/// come back after a cut too, always in the account they were given in.
extension _ChatDrafts on _ChatPageState {
  /// L2-056: when the raw draft of this flow was written (null: now).
  DateTime? get _draftAt {
    final id = Zone.current[#chatDraft] as String?;
    return id == null ? null : _drafts.atOf[id];
  }

  /// L2-056: the id of the pending note a raw draft leaves (AI off), so a
  /// draft worked off again after a cut never leaves a second note.
  String? get _draftNoteId {
    final id = Zone.current[#chatDraft] as String?;
    return id == null ? null : '$id~note';
  }

  /// Read once at start: dispose may not use ref.
  ChatRawDraftStore get _draftStore => _drafts.store!;

  void _initDrafts() {
    _drafts.store = ref.read(chatRawDraftStoreProvider);
    _drafts.clearOpenDays = ref.read(chatOpenDaysProvider.notifier).clear;
    _noteOwnerScope();
    final strip = _strip;
    if (strip != null) {
      // Each answer of the strip is kept at once, in the place of the
      // account it belongs to (never while data is being erased).
      strip.onKept = (owner) {
        final scope = _drafts.ownerScope[owner];
        if (scope == null || BackupLifecycle.isWiping) return;
        final store = _draftStore;
        final kept = store.load(scope: scope);
        // Another account's place that holds nothing was erased (or never
        // kept anything): nothing is written there again.
        if (scope != store.scopeNow && kept.isEmpty) return;
        final log = _drafts.revived.contains(owner)
            ? strip.logOf(owner)
            : strip.logWith(owner, kept.strip);
        unawaited(store.setStrip(log, scope: scope));
      };
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _resumeDrafts());
  }

  void _noteOwnerScope() =>
      _drafts.ownerScope[currentCaptureOwnerRef()] = _draftStore.scopeNow;

  /// The field changed: its text is kept a moment later (never a crisis
  /// text, never a change the page made itself).
  void _keepComposer() {
    // L2-057: a temporary chat's field is never kept.
    if (_drafts.quiet || _drafts.temporary) return;
    _drafts.composerTimer?.cancel();
    final scope = _drafts.composerScope = _draftStore.scopeNow;
    _drafts.composerTimer = Timer(const Duration(milliseconds: 300), () {
      if (!mounted || BackupLifecycle.isWiping) return;
      if (scope != _draftStore.scopeNow) return;
      final t = _ctrl.text;
      final keep = t.trim().isEmpty || looksLikeCrisis(t) ? '' : t;
      unawaited(
        _draftStore.setComposer(
          keep,
          voice: keep.isNotEmpty && _drafts.voice,
          scope: scope,
        ),
      );
    });
  }

  /// The page closes while a keep of the field waits: it is kept now.
  void _flushComposer() {
    final t = _drafts.composerTimer;
    if (t == null || !t.isActive || BackupLifecycle.isWiping) return;
    t.cancel();
    final text = _ctrl.text;
    final keep = text.trim().isEmpty || looksLikeCrisis(text) ? '' : text;
    unawaited(
      _draftStore.setComposer(
        keep,
        voice: keep.isNotEmpty && _drafts.voice,
        scope: _drafts.composerScope,
      ),
    );
  }

  /// Sets the field without storing it again.
  void _setFieldQuietly(String text) {
    _drafts.quiet = true;
    try {
      _ctrl.text = text;
      _ctrl.selection = TextSelection.collapsed(offset: text.length);
    } finally {
      _drafts.quiet = false;
    }
  }

  /// Zone values of a flow: epoch, owner and the raw draft its cards
  /// belong to (inherited from the flow it runs in).
  Map<Object?, Object?> _flowZone(String? draftId) => {
    #chatEpoch: _epoch,
    #chatTemporary: _drafts.temporary,
    #chatOwner: currentCaptureOwnerRef(),
    #chatDraft: draftId ?? Zone.current[#chatDraft],
  };

  /// A new card gets its turn and the raw draft of the flow it comes from.
  void _tagCard(_Card? c) {
    if (c == null) return;
    c.turn = _turn;
    c.draftId ??= Zone.current[#chatDraft] as String?;
  }

  /// The field changed: shared draft text and the kept copy follow.
  void _fieldChanged() {
    // L2-057: the shared copy keeps the normal chat's text, never this one.
    if (!_drafts.temporary) {
      ref.read(chatDraftProvider.notifier).set(_ctrl.text);
    }
    _keepComposer();
  }

  /// Account switch: this page lets go of the old account's drafts (they
  /// stay stored for it) and works off those of the new one.
  void _forgetDrafts() {
    _drafts.forget();
    _noteOwnerScope();
    _setFieldQuietly('');
    WidgetsBinding.instance.addPostFrameCallback((_) => _resumeDrafts());
  }

  /// The page closes: a waiting keep of the field is done now.
  void _closeDrafts() {
    _flushComposer();
    _deletePhotos(stored: _closedByErase);
    if (_drafts.temporary) _leaveTemporary(closing: true);
  }

  /// The page closes because data is being erased, not by the person: what
  /// the erase does not take is shown when they open the chat again.
  bool get _closedByErase =>
      BackupLifecycle.isWiping || AccountErasureUi.state.value.busy;

  /// An erase is over: what it left is worked off now.
  void _resumeAfterErase() {
    if (!_drafts.resumeAfterErase || BackupLifecycle.isWiping) return;
    _drafts.resumeAfterErase = false;
    WidgetsBinding.instance.addPostFrameCallback((_) => _resumeDrafts());
  }

  /// Takes the note's mark and the draft's lock before a card writes.
  Future<bool> _lockCard(_Card c, String? note, bool Function() stale) async {
    if (note != null && !await _lockNote(c, note, stale)) return false;
    if (await _lockDraft(c, stale)) return true;
    if (note != null) _writingNotes.remove(note);
    return false;
  }

  /// A card of a draft wrote (or may have): the mark stays until it goes.
  void _cardWrote(_Card c) {
    final id = c.draftId;
    if (id != null) _drafts.wrote.add(id);
  }

  /// The card's write is over: its draft may let go.
  void _cardDone(_Card c) {
    _drafts.writing.remove(c.draftId);
    _settleDrafts();
  }

  /// After this frame, drafts with no open card let go.
  void _settleSoon() {
    if (_drafts.scopeOf.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _settleDrafts());
  }

  /// Keeps [text] as a raw draft, then works it off. A crisis text is never
  /// kept; when the store fails the text is worked off as before.
  Future<void> _sendDraft(String text) async {
    _drafts.composerTimer?.cancel();
    final voice = _drafts.voice;
    _drafts.voice = false;
    // L2-057: a temporary chat's text is worked off, never kept.
    if (_drafts.temporary) return _handle(text);
    if (looksLikeCrisis(text)) {
      unawaited(_draftStore.setComposer(''));
      return _handle(text);
    }
    // L2-096: a memory command is answered here, never kept as a draft.
    final command = await StorySurface.onCommand?.call(context, text);
    if (!mounted) return;
    if (command != null) {
      unawaited(_draftStore.setComposer(''));
      _add(_Msg.text(_Who.user, text));
      _setCard(() => _busy = true);
      try {
        await _runFlow(
          () => command(context, (r) => _add(_Msg.text(_Who.assistant, r))),
        );
      } finally {
        if (mounted) _setCard(() => _busy = false);
      }
      return;
    }
    final store = _draftStore;
    final scope = store.scopeNow;
    final epoch = _epoch;
    final d = RawDraft(
      id: const Uuid().v4(),
      origin: voice ? RawDraftOrigin.voice : RawDraftOrigin.typed,
      ownerRef: currentCaptureOwnerRef(),
      at: ref.read(clockProvider).now(),
      text: text,
    );
    // One change: the draft is kept and the field's copy goes together.
    final ok = await store.update(
      (cur) => cur.copyWith(drafts: [...cur.drafts, d], composer: ''),
      scope: scope,
    );
    if (!mounted) return;
    // The account changed while the draft was stored: it stays with the
    // account it was given in and is worked off there, never here.
    if (epoch != _epoch ||
        BackupLifecycle.isWiping ||
        d.ownerRef != currentCaptureOwnerRef() ||
        scope != store.scopeNow) {
      return;
    }
    if (!ok) return _handle(text);
    _drafts.scopeOf[d.id] = scope;
    _drafts.handling.add(d.id);
    try {
      await _runFlow(() => _handleImpl(text), draftId: d.id);
    } finally {
      _drafts.handling.remove(d.id);
    }
    _settleDrafts();
  }

  /// A draft lets go when no card of it waits or writes any more (also when
  /// it gave no card at all: an answer, a question, a pending note).
  void _settleDrafts() {
    if (!mounted || _drafts.scopeOf.isEmpty) return;
    for (final id in _drafts.scopeOf.keys.toList()) {
      if (_drafts.writing.contains(id) || _drafts.handling.contains(id)) {
        continue;
      }
      final open = _msgs.any((m) {
        final c = m.card;
        return c != null &&
            c.draftId == id &&
            (c.state == _CardState.idle || c.state == _CardState.busy);
      });
      if (open) continue;
      final scope = _drafts.scopeOf.remove(id)!;
      _drafts.marked.remove(id);
      _drafts.wrote.remove(id);
      unawaited(_draftStore.remove(id, scope: scope));
    }
  }

  /// Takes the draft's lock before a card of it writes; true when the card
  /// may write. A draft the store no longer holds has nothing to protect.
  Future<bool> _lockDraft(_Card c, bool Function() stale) async {
    final id = c.draftId;
    final scope = id == null ? null : _drafts.scopeOf[id];
    if (id == null || scope == null) return true;
    if (!_drafts.writing.add(id)) {
      _setCard(() => c.state = _CardState.idle);
      return false;
    }
    final store = _draftStore;
    var ok = true;
    if (store.load(scope: scope).drafts.any((d) => d.id == id)) {
      ok = await store.markStarted(
        id,
        again: _drafts.marked.contains(id),
        scope: scope,
      );
    }
    if (!ok || stale()) {
      _drafts.writing.remove(id);
      if (stale()) {
        _revoke(c);
      } else {
        _setCard(() {
          c.state = _CardState.idle;
          c.result = ChatStrings.of(context).failedBeforeWrite;
        });
      }
      return false;
    }
    _drafts.marked.add(id);
    return true;
  }

  /// Nothing of the card was written: its note and its draft are free again
  /// (a draft another card of which wrote keeps its mark).
  Future<void> _freeMarks(_Card c, String? note) async {
    if (note != null) await _markNote(note, on: false);
    final id = c.draftId;
    final scope = id == null ? null : _drafts.scopeOf[id];
    if (id == null || scope == null || _drafts.wrote.contains(id)) return;
    if (await _draftStore.markStarted(id, on: false, scope: scope)) {
      _drafts.marked.remove(id);
    }
  }

  /// Works off the drafts of the account of now that a cut left: the text
  /// of the field, the chosen photos, the strip, then each sent text once.
  Future<void> _resumeDrafts() async {
    // L2-057: the normal chat's drafts wait until the temporary chat ends.
    if (!mounted || _drafts.temporary) return;
    if (BackupLifecycle.isWiping) {
      _drafts.resumeAfterErase = true;
      return;
    }
    if (_drafts.resuming) {
      _drafts.resumeAgain = true;
      return;
    }
    final store = _draftStore;
    final scope = store.scopeNow;
    final owner = currentCaptureOwnerRef();
    final st = store.load(scope: scope);
    if (st.strip.isEmpty) _drafts.revived.add(owner);
    if (st.isEmpty) return;
    _drafts.resuming = true;
    final epoch = _epoch;
    bool gone() => !mounted || epoch != _epoch || BackupLifecycle.isWiping;
    try {
      if (_ctrl.text.trim().isEmpty && st.composer.isNotEmpty) {
        _setFieldQuietly(st.composer);
        _drafts.voice = st.composerVoice;
      }
      final mine = [
        for (final d in st.drafts)
          if (d.ownerRef == owner) d,
      ];
      for (final d in mine.where((d) => d.origin == RawDraftOrigin.photo)) {
        if (gone()) return;
        await _resumePhoto(d, scope);
      }
      final strip = _strip;
      // Also when the strip holds items (another account's, or this
      // account's of this session): revive replays only what it lacks.
      if (strip != null && st.strip.isNotEmpty) {
        await strip.revive([
          for (final e in st.strip)
            if (e['w'] == owner) e,
        ]);
        if (gone()) return;
        _drafts.revived.add(owner);
        strip.onKept?.call(owner);
      }
      for (final d in mine.where((d) => d.origin != RawDraftOrigin.photo)) {
        if (gone()) return;
        if (_drafts.scopeOf.containsKey(d.id)) continue;
        if (d.startedAt != null) {
          await _maybeSaved(d, scope);
          continue;
        }
        // Words of another day with AI off: the local reading knows only
        // today, so the draft waits as a note of its own day.
        if (!_sameDay(d.at) && !await _aiOn()) {
          if (gone()) return;
          await _draftToNote(d, scope);
          continue;
        }
        if (gone()) return;
        _drafts.scopeOf[d.id] = scope;
        _drafts.atOf[d.id] = d.at;
        _drafts.handling.add(d.id);
        try {
          await _later(
            () => _runFlow(
              () => _handleImpl(d.text, refDate: d.at),
              draftId: d.id,
            ),
          );
        } finally {
          _drafts.handling.remove(d.id);
        }
      }
    } finally {
      _drafts.resuming = false;
      if (_drafts.resumeAgain) {
        _drafts.resumeAgain = false;
        WidgetsBinding.instance.addPostFrameCallback((_) => _resumeDrafts());
      }
    }
    _settleDrafts();
  }

  bool _sameDay(DateTime at) {
    final now = ref.read(clockProvider).now();
    return at.year == now.year && at.month == now.month && at.day == now.day;
  }

  /// The draft becomes a pending note of the day it was written; it goes
  /// only when the note is kept.
  Future<void> _draftToNote(RawDraft d, String scope) async {
    final ok = await ref
        .read(chatPendingNotesProvider.notifier)
        .add(d.text, id: '${d.id}~note', now: d.at);
    if (!mounted || !ok) return;
    await _draftStore.remove(d.id, scope: scope);
  }

  /// A draft whose card had begun to write: it may already be saved. It
  /// becomes a pending note with its mark (send again or delete, never a
  /// write by itself) and the draft goes.
  Future<void> _maybeSaved(RawDraft d, String scope) async {
    final epoch = _epoch;
    final moved = await ref
        .read(chatPendingNotesProvider.notifier)
        .add(d.text, id: d.id, now: d.at, startedAt: d.startedAt);
    if (!mounted || !moved) return;
    await _draftStore.remove(d.id, scope: scope);
    // L2-057: a temporary chat begun meanwhile shows no normal note (it
    // stays a pending note of the normal chat).
    if (!mounted || epoch != _epoch || !_toldStarted.add(d.id)) return;
    _add(
      _Msg.text(
        _Who.assistant,
        ChatStrings.of(context).pendingMaybeSaved(d.text),
        deleteId: d.id,
        retryId: d.id,
      ),
    );
  }

  Future<void> _resumePhoto(RawDraft d, String scope) async {
    // Being kept right now: [_pickPhoto] shows it when its file is there.
    bool known() =>
        _drafts.keeping.contains(d.id) ||
        _drafts.photos.values.any((x) => x.$1 == d.id);
    if (known()) return;
    final epoch = _epoch;
    String? path;
    try {
      final f = File('${(await AppTempFiles.chatDraftDir()).path}/${d.file}');
      if (f.existsSync()) path = f.path;
    } catch (_) {}
    // L2-057: the conversation ended meanwhile (a temporary chat began): the
    // draft stays kept and is shown when the normal chat is back.
    if (!mounted || epoch != _epoch || known()) return;
    if (path == null) {
      // The system let it go: said once, the draft goes.
      await _draftStore.remove(d.id, scope: scope);
      if (mounted) {
        _add(_Msg.text(_Who.assistant, ChatStrings.of(context).photoLost));
      }
      return;
    }
    _photos.add(path);
    _drafts.photos[path] = (d.id, scope);
    _add(_Msg.image(path));
    _add(_Msg.text(_Who.assistant, ChatStrings.of(context).photoReceived));
  }

  /// Bu konuşmada gösterilen fotoğraf kopyaları; sohbet kapanınca silinir
  /// (L2-056: kopya ve taslağı birlikte). [stored]: photos kept as a draft
  /// stay stored, the page only lets go of them; those of an account that is
  /// being erased go in any case.
  void _deletePhotos({bool stored = false}) {
    if (stored) {
      _photos.removeWhere((path) {
        final kept = _drafts.photos[path];
        return kept != null && !BackupLifecycle.erases(kept.$2);
      });
    }
    for (final path in _photos) {
      final kept = _drafts.photos.remove(path);
      unawaited(() async {
        await AppTempFiles.deleteAfterUse(path);
        if (kept != null) await _draftStore.remove(kept.$1, scope: kept.$2);
      }());
    }
    _photos.clear();
  }

  Future<void> _pickPhoto({required bool gallery}) async {
    final svc = ref.read(photoCaptureServiceProvider);
    final epoch = _epoch;
    final owner = currentCaptureOwnerRef();
    final path = gallery ? await svc.pickFromGallery() : await svc.takePhoto();
    if (path == null) return;
    // Seçici açıkken hesap değiştiyse fotoğraf yeni hesabın sohbetine girmez.
    if (!mounted ||
        epoch != _epoch ||
        owner != currentCaptureOwnerRef() ||
        BackupLifecycle.isWiping) {
      return AppTempFiles.deleteAfterUse(path);
    }
    // L2-057: a temporary chat's photo is not kept (no draft, no move).
    final kept = _drafts.temporary ? path : await _keepPhoto(path, owner);
    if (!mounted ||
        epoch != _epoch ||
        owner != currentCaptureOwnerRef() ||
        BackupLifecycle.isWiping) {
      final mark = _drafts.photos.remove(kept);
      final d = mark == null
          ? null
          : _draftStore
                .load(scope: mark.$2)
                .drafts
                .where((x) => x.id == mark.$1)
                .firstOrNull;
      // The conversation ended while the photo was being kept (another
      // account, a temporary chat): it stays a draft of the account it was
      // given in and is shown when that chat is back. Erased or closed by
      // the person meanwhile, it goes.
      if (d != null &&
          (epoch != _epoch || _closedByErase) &&
          !BackupLifecycle.erases(mark!.$2)) {
        if (mounted &&
            !BackupLifecycle.isWiping &&
            owner == currentCaptureOwnerRef() &&
            !_drafts.temporary) {
          await _resumePhoto(d, mark.$2);
        }
        return;
      }
      await AppTempFiles.deleteAfterUse(kept);
      if (d != null) await _draftStore.remove(d.id, scope: mark!.$2);
      return;
    }
    _photos.add(kept);
    _add(_Msg.image(kept));
    _add(_Msg.text(_Who.assistant, ChatStrings.of(context).photoReceived));
  }

  /// Moves a chosen photo into the held chat folder and keeps it as a raw
  /// draft (draft first, then the file: a cut in between is said once).
  /// When it cannot be kept the photo stays where it was, as before.
  Future<String> _keepPhoto(String path, String owner) async {
    final store = _draftStore;
    final scope = store.scopeNow;
    final id = const Uuid().v4();
    final dot = path.lastIndexOf('.');
    final ext = dot > path.lastIndexOf('/') ? path.substring(dot) : '';
    final name = '$id$ext';
    _drafts.keeping.add(id);
    try {
      final ok = await store.add(
        RawDraft(
          id: id,
          origin: RawDraftOrigin.photo,
          ownerRef: owner,
          at: ref.read(clockProvider).now(),
          file: name,
        ),
        scope: scope,
      );
      if (!ok) return path;
      final to = '${(await AppTempFiles.chatDraftDir()).path}/$name';
      if (!await AppTempFiles.isOwnCopy(path)) {
        // The person's own file (the macOS picker gives the original): a
        // copy is kept, the file itself is never moved or deleted.
        await File(path).copy(to);
      } else {
        try {
          await File(path).rename(to);
        } on FileSystemException {
          await File(path).copy(to);
          await AppTempFiles.deleteAfterUse(path);
        }
      }
      _drafts.photos[to] = (id, scope);
      return to;
    } catch (_) {
      await store.remove(id, scope: scope);
      return path;
    } finally {
      _drafts.keeping.remove(id);
    }
  }
}
