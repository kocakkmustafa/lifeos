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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(m.text!, style: _msgStyle(context)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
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
