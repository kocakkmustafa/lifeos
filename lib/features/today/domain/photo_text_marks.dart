/// L2-094 — which words of an edited text came from a photo. The person may
/// type before, after and into them: a correction inside the photo's words
/// belongs to them, words typed beside them do not, and words typed in their
/// place are no photo text any more.
library;

/// A stretch [from]..[to] of the text; [letters] it had when it was read.
typedef _Mark = ({int from, int to, int letters});

class PhotoTextMarks {
  String _text = '';

  /// The stretches that came from photos, in order, not overlapping.
  List<_Mark> _marks = const [];

  static final _space = RegExp(r'\s');
  static int _letters(String s) => s.replaceAll(_space, '').length;
  bool _blank(int i) => _space.hasMatch(_text[i]);

  /// The words that came from photos, or null when none are left. Letters
  /// that stand right at a photo's word correct it (35 to 350); a word set
  /// apart from it is the person's own.
  String? get text {
    final parts = <String>[];
    var last = 0;
    for (final m in _marks) {
      var from = m.from;
      var to = m.to;
      if (from >= to) continue;
      if (!_blank(from)) {
        while (from > last && !_blank(from - 1)) {
          from--;
        }
      }
      if (!_blank(to - 1)) {
        while (to < _text.length && !_blank(to)) {
          to++;
        }
      }
      if (from < last) from = last;
      if (from >= to) continue;
      last = to;
      final words = _text.substring(from, to).trim();
      if (words.isNotEmpty) parts.add(words);
    }
    return parts.isEmpty ? null : parts.join('\n');
  }

  /// What was selected before the edit; null when it is not known.
  (int, int)? _selected;

  /// The text became [now] by one edit; [selected] is what is selected in it
  /// now, also when only that changed. Without it the edit is guessed from
  /// the two texts, and letters that are the same by chance mislead.
  void edited(String now, {(int, int)? selected}) {
    final was = _text;
    final before = _selected;
    _text = now;
    _selected = selected;
    if (now == was || _marks.isEmpty) return;
    // The edit replaced [head, tail) of the old text.
    final (head, tail) = _replaced(was, now, before, selected);
    _replace(was, now, head, tail);
  }

  static (int, int) _replaced(
    String was,
    String now,
    (int, int)? before,
    (int, int)? after,
  ) {
    // The caret stands behind what was typed.
    final caret = after != null && after.$1 == after.$2 ? after.$2 : null;
    if (caret != null && before != null) {
      final (from, to) = before;
      if (from <= caret &&
          to <= was.length &&
          now.length - caret == was.length - to &&
          was.substring(0, from) == now.substring(0, from) &&
          was.substring(to) == now.substring(caret)) {
        return (from, to);
      }
    }
    final shorter = now.length < was.length ? now.length : was.length;
    if (caret != null && was.endsWith(now.substring(caret))) {
      final tail = was.length - (now.length - caret);
      final most = tail < caret ? tail : caret;
      return (_sameAtStart(was, now, most), tail);
    }
    final head = _sameAtStart(was, now, shorter);
    var same = 0;
    while (same < shorter - head &&
        was.codeUnitAt(was.length - 1 - same) ==
            now.codeUnitAt(now.length - 1 - same)) {
      same++;
    }
    return (head, was.length - same);
  }

  static int _sameAtStart(String a, String b, int most) {
    var n = 0;
    while (n < most && a.codeUnitAt(n) == b.codeUnitAt(n)) {
      n++;
    }
    return n;
  }

  void _replace(String was, String now, int head, int tail) {
    final delta = now.length - was.length;
    // Typed over the first or last words of a stretch: the word that stands
    // right at what is left belongs to it.
    final typed = now.substring(head, tail + delta);
    final after = RegExp(r'^\S*').stringMatch(typed)!.length;
    final before = RegExp(r'\S*$').stringMatch(typed)!.length;
    _marks = [
      for (final m in _marks)
        if (tail <= m.from)
          (from: m.from + delta, to: m.to + delta, letters: m.letters)
        else if (head >= m.to)
          m
        else if (_left(was, m, head, tail, typed.isEmpty))
          (
            from: head > m.from ? m.from : tail + delta - before,
            to: tail < m.to ? m.to + delta : head + after,
            letters: m.letters,
          ),
    ];
  }

  /// Whether enough of [m] is left beside the edit: at least half of it (a
  /// third while letters are only taken out, to be typed anew), or three
  /// letters.
  static bool _left(String was, _Mark m, int head, int tail, bool taken) {
    final left =
        (head > m.from ? _letters(was.substring(m.from, head)) : 0) +
        (tail < m.to ? _letters(was.substring(tail, m.to)) : 0);
    return left > 0 && (left >= 3 || left * (taken ? 3 : 2) >= m.letters);
  }

  /// The last [length] characters of the text came from a photo.
  void addedAtEnd(int length) {
    final from = _text.length - length;
    _marks = [
      for (final m in _marks)
        if (m.from < from)
          (from: m.from, to: m.to < from ? m.to : from, letters: m.letters),
      (from: from, to: _text.length, letters: _letters(_text.substring(from))),
    ];
  }
}
