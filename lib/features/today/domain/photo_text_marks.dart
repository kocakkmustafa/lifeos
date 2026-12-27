/// L2-094 — which words of an edited text came from a photo. The person may
/// type before, after and into them: a correction inside the photo's words
/// belongs to them, words typed beside them do not, and words typed in their
/// place are no photo text any more.
library;

class PhotoTextMarks {
  String _text = '';

  /// The stretches that came from photos, in order, not overlapping.
  List<(int, int)> _marks = const [];

  /// Fewer letters than this left of a stretch an edit went into: its words
  /// are gone (a word typed over them can share a letter by chance).
  static const _leastLeft = 3;

  /// The words that came from photos, or null when none are left.
  String? get text {
    final parts = [
      for (final (from, to) in _marks) _text.substring(from, to).trim(),
    ].where((t) => t.isNotEmpty);
    return parts.isEmpty ? null : parts.join('\n');
  }

  /// The text became [now] by one edit.
  void edited(String now) {
    final was = _text;
    _text = now;
    if (now == was || _marks.isEmpty) return;
    // The edit replaced [head, tail) of the old text.
    final shorter = now.length < was.length ? now.length : was.length;
    var head = 0;
    while (head < shorter && was.codeUnitAt(head) == now.codeUnitAt(head)) {
      head++;
    }
    var same = 0;
    while (same < shorter - head &&
        was.codeUnitAt(was.length - 1 - same) ==
            now.codeUnitAt(now.length - 1 - same)) {
      same++;
    }
    final tail = was.length - same;
    final delta = now.length - was.length;
    // Letters typed right onto a photo's word correct it (35 to 350); a word
    // set apart from it is the person's own.
    final typed = now.substring(head, tail + delta);
    final after = RegExp(r'^\S*').stringMatch(typed)!.length;
    final before = RegExp(r'\S*$').stringMatch(typed)!.length;
    _marks = [
      for (final (from, to) in _marks)
        if (tail <= from)
          (from + delta - (tail == from ? before : 0), to + delta)
        else if (head >= to)
          (from, to + (head == to ? after : 0))
        else if (_left(was, from, to, head, tail))
          (
            // Cut at the front: the typed words stand before what is left.
            from <= head ? from : tail + delta,
            // Cut at the end: they stand after it.
            to >= tail ? to + delta : head,
          ),
    ];
  }

  static bool _left(String was, int from, int to, int head, int tail) {
    final left =
        (head > from ? was.substring(from, head) : '') +
        (tail < to ? was.substring(tail, to) : '');
    return left.replaceAll(RegExp(r'\s'), '').length >= _leastLeft;
  }

  /// The last [length] characters of the text came from a photo.
  void addedAtEnd(int length) =>
      _marks = [..._marks, (_text.length - length, _text.length)];
}
