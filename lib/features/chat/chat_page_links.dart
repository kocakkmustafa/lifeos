part of 'chat_page.dart';

/// L2-080 — an answer that sends the person to a record's own place carries
/// the way there: the record itself when exactly one fits the words, else the
/// list of its kind. It works without any release switch and saves nothing.
extension _ChatLinks on _ChatPageState {
  /// [words]: what the person said about the record. [kind]: known already;
  /// otherwise it is read from the words, or from the record they name. The
  /// answer never waits for a store: such a button follows it.
  void _addLinked(
    String answer,
    String words, {
    EditKind? kind,
    bool delete = false,
  }) {
    final kinds = (kind == null ? editKindsOf(words) : {kind}).difference({
      EditKind.any,
      EditKind.multi,
    });
    final money = kinds.isEmpty && captureExplicitCurrencyCode(words) != null;
    final m = _Msg.text(
      _Who.assistant,
      answer,
      linkWords: words,
      links: [
        for (final k in kinds)
          // A mood has a form of today only, and nothing there deletes it.
          if (savedRecordList(context, k) != null &&
              (k != EditKind.mood || !delete && !_recordWords(words).elsewhere))
            k,
        if (money) EditKind.expense,
      ],
    );
    _add(m);
    if (kinds.isNotEmpty) return;
    // An amount of money is no habit, whatever else its words name.
    for (final k in money ? const [EditKind.income] : kNamedRecordKinds) {
      unawaited(_linkNamed(m, k));
    }
  }

  /// More records than this are not told apart by buttons: the list opens.
  static const _maxSaid = 5;

  /// A correction of a record the story saved: what fits is offered, one
  /// button each, also when it is only one. Nothing opens by itself: the
  /// button says what the record is, and the person sees whether it is meant.
  /// A tap opens it; the value is typed there, never taken from the words.
  /// False: no record fits; null: the records can not be read now (then
  /// "none" would be untrue). Neither answers. Only Save writes.
  Future<bool?> _addSaid(
    StoryHistory history,
    String words,
    String message,
    ChatStrings s,
  ) async {
    final List<HistoryRecord> found;
    try {
      found = await findSaidRecords(
        history,
        currentCaptureOwnerRef(),
        _recordWords(words),
        appLanguage: _language,
      );
    } on Object {
      return null;
    }
    if (!mounted || _flowStale) return true;
    if (found.isEmpty) return false;
    _add(
      _Msg.text(_Who.assistant, s.routeChangeAsk, saved: found)
        ..savedCorrect = ordersChange(
          message,
          currentCaptureOwnerRef(),
          ref.read(clockProvider).now(),
          appLanguage: _language,
        ),
    );
    return true;
  }

  /// The record's own card, read again for the account signed in now; [r]
  /// null = the whole list.
  Future<void> _openSaid(
    _Msg m,
    HistoryRecord? r, {
    bool correct = false,
  }) async {
    final history = StoryStripSources.history(currentCaptureOwnerRef);
    if (history == null || m.opening) return;
    m.opening = true; // two taps open it once
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => StoryHistoryScreen(
          history: history,
          activeOwner: currentCaptureOwnerRef,
          only: r?.recordId,
          correct: correct,
        ),
      ),
    );
    m.opening = false;
    if (mounted) _refreshAreas(); // corrected, deleted or taken back there
  }

  String _saidLabel(BuildContext context, HistoryRecord r) {
    final locale = Localizations.localeOf(context).toString();
    final w = r.origin.words.trim();
    return [
      if (w.isNotEmpty) w.length > 60 ? '${w.substring(0, 60)}…' : w,
      ...historyRecordValues(r, AppLocalizations.of(context)!, locale),
    ].join(' · ');
  }

  RecordWords _recordWords(String words) => RecordWords(
    words,
    now: ref.read(clockProvider).now(),
    languageCode: _language,
  );

  /// Adds the way to [kind] when one of its records is named in the words.
  Future<void> _linkNamed(_Msg m, EditKind kind) async {
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      final open = await findSavedRecord(
        container,
        kind,
        _recordWords(m.linkWords),
      );
      if (open == null || !mounted || m.links.contains(kind)) return;
    } on Object {
      return; // not readable now: the answer stands without this button
    }
    _setCard(() => m.links = [...m.links, kind]);
  }

  /// Looked up at the tap: the record may have changed since the answer.
  /// [kinds] share the list at [place]. A second tap meanwhile opens nothing.
  Future<void> _openLinked(_Msg m, String place, List<EditKind> kinds) async {
    if (m.opening) return;
    m.opening = true;
    try {
      await _openFound(m.linkWords, place, kinds);
    } finally {
      m.opening = false;
    }
  }

  Future<void> _openFound(
    String words,
    String place,
    List<EditKind> kinds,
  ) async {
    final container = ProviderScope.containerOf(context, listen: false);
    final said = _recordWords(words);
    final found = <SavedRecordOpen>[];
    try {
      for (final k in kinds) {
        final open = await findSavedRecord(container, k, said);
        if (open != null) found.add(open);
      }
    } on Object {
      found.clear(); // the list says itself what it can not read
    }
    if (!mounted) return;
    if (found.length == 1) return found.single(context, ref);
    await context.push<void>(place);
  }

  Widget _linkedAnswer(BuildContext context, _Msg m) {
    final lists = <(String, String), List<EditKind>>{};
    for (final k in m.links) {
      (lists[savedRecordList(context, k)!] ??= []).add(k);
    }
    // By the name the row has in Settings; none while it is not known who is
    // signed in.
    final l10n = AppLocalizations.of(context)!;
    final erase = !m.toErase
        ? null
        : switch (ref.watch(eraseOfferProvider)) {
            EraseOffer.guest => l10n.guestEraseDialogTitle,
            EraseOffer.account => l10n.settingsRowDeleteAccountTitle,
            EraseOffer.unknown => null,
          };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(m.text!, style: _msgStyle(context)),
        if (!m.toErase || erase != null) const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (erase != null)
              KeyedSubtree(
                key: const ValueKey('chat-open-erase'),
                child: _pill(
                  context,
                  erase,
                  () => unawaited(context.push<void>('/settings')),
                  filled: false,
                ),
              ),
            for (final r in m.saved.take(_maxSaid))
              KeyedSubtree(
                key: ValueKey('chat-said-${r.recordId}'),
                child: _pill(
                  context,
                  _saidLabel(context, r),
                  () => unawaited(_openSaid(m, r, correct: m.savedCorrect)),
                  filled: false,
                ),
              ),
            if (m.saved.length > _maxSaid)
              KeyedSubtree(
                key: const ValueKey('chat-said-all'),
                child: _pill(
                  context,
                  AppLocalizations.of(context)!.storyHistoryOpen,
                  () => unawaited(_openSaid(m, null)),
                  filled: false,
                ),
              ),
            for (final MapEntry(key: (title, place), value: kinds)
                in lists.entries)
              KeyedSubtree(
                key: ValueKey('chat-open-${kinds.first.name}'),
                child: _pill(
                  context,
                  title,
                  () => unawaited(_openLinked(m, place, kinds)),
                  filled: false,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
