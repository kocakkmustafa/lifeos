/// L2-158 — the Markdown export of the Mindsera journal, read as journal
/// entries.
///
/// The export has two forms ("versions"): all entries in one Markdown file,
/// or a ZIP with a folder per entry holding the entry and its analysis as
/// Markdown files. An entry starts at a level-1 heading that is its date,
/// `# MM/DD/YYYY` (the layout Mindsera describes for its Markdown files;
/// `# YYYY-MM-DD` is read too). Both forms give the same entries, so the same
/// entry has the same id whichever form it came in.
///
/// Nothing is lost in silence: text before the first dated heading is
/// counted `no_date`, a heading that is no real day `bad_date` (its text is
/// never added to the entry before it), an entry without text
/// `empty_entry`, an analysis file `analysis_not_read`, any other file
/// `not_markdown`.
library;

/// Whole-file errors: nothing of the file is taken.
abstract final class MindseraError {
  static const empty = 'empty_file';
  static const wrongFormat = 'wrong_format';
}

abstract final class MindseraReject {
  static const noDate = 'no_date';
  static const badDate = 'bad_date';
  static const emptyEntry = 'empty_entry';
  static const analysisNotRead = 'analysis_not_read';
  static const notMarkdown = 'not_markdown';
}

class MindseraEntry {
  const MindseraEntry({
    required this.file,
    required this.line,
    required this.day,
    required this.text,
  });

  /// The file of the export it came from ('' for a single file).
  final String file;

  /// The line of its dated heading in that file.
  final int line;

  /// `yyyy-MM-dd`.
  final String day;

  /// The entry's text, line ends as `\n`, trimmed.
  final String text;
}

class MindseraRowReject {
  const MindseraRowReject(this.file, this.line, this.reason, {this.detail});
  final String file;
  final int? line;
  final String reason;
  final String? detail;
}

class MindseraParse {
  const MindseraParse({
    this.entries = const [],
    this.rejects = const [],
    this.error,
  });
  final List<MindseraEntry> entries;
  final List<MindseraRowReject> rejects;
  final String? error;
}

/// A level-1 heading that looks like a date (real day or not).
final _datedHeading = RegExp(
  r'^#[ \t]+(?:(\d{1,2})/(\d{1,2})/(\d{4})|(\d{4})-(\d{2})-(\d{2}))[ \t]*$',
);

/// `yyyy-MM-dd` of a dated heading, or null when it is no real day.
String? _dayOf(RegExpMatch m) {
  final int y, mo, d;
  if (m.group(3) != null) {
    mo = int.parse(m.group(1)!);
    d = int.parse(m.group(2)!);
    y = int.parse(m.group(3)!);
  } else {
    y = int.parse(m.group(4)!);
    mo = int.parse(m.group(5)!);
    d = int.parse(m.group(6)!);
  }
  if (mo < 1 || mo > 12 || d < 1 || d > 31) return null;
  final dt = DateTime(y, mo, d);
  if (dt.year != y || dt.month != mo || dt.day != d) return null;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${y.toString().padLeft(4, '0')}-${two(mo)}-${two(d)}';
}

final _rule = RegExp(r'^(?:-{3,}|\*{3,}|_{3,})$');

bool _isMarkdown(String name) {
  final n = name.toLowerCase();
  return n.endsWith('.md') || n.endsWith('.markdown');
}

/// Files a system adds to an archive; no part of the export.
bool _systemFile(String name) {
  final base = name.substring(name.lastIndexOf('/') + 1);
  return name.startsWith('__MACOSX/') ||
      name.contains('/__MACOSX/') ||
      base.startsWith('.');
}

/// Reads the export's files (name -> text). A single Markdown file is given
/// as one entry of [files].
MindseraParse parseMindsera(Map<String, String> files) {
  final entries = <MindseraEntry>[];
  final rejects = <MindseraRowReject>[];
  var markdown = 0;
  final names = files.keys.toList()..sort();
  for (final name in names) {
    if (_systemFile(name)) continue;
    if (!_isMarkdown(name)) {
      rejects.add(
        MindseraRowReject(name, null, MindseraReject.notMarkdown, detail: name),
      );
      continue;
    }
    markdown++;
    final base = name.substring(name.lastIndexOf('/') + 1).toLowerCase();
    if (base.contains('analysis')) {
      rejects.add(
        MindseraRowReject(
          name,
          null,
          MindseraReject.analysisNotRead,
          detail: name,
        ),
      );
      continue;
    }
    _readFile(files.length == 1 ? '' : name, files[name]!, entries, rejects);
  }
  if (markdown == 0) {
    return const MindseraParse(error: MindseraError.wrongFormat);
  }
  if (entries.isEmpty && rejects.isEmpty) {
    return const MindseraParse(error: MindseraError.empty);
  }
  return MindseraParse(entries: entries, rejects: rejects);
}

void _readFile(
  String file,
  String text,
  List<MindseraEntry> entries,
  List<MindseraRowReject> rejects,
) {
  var t = text;
  if (t.isNotEmpty && t.codeUnitAt(0) == 0xFEFF) t = t.substring(1);
  final lines = t.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n');
  int? startLine; // line of the open section's heading; null before any
  String? day; // its day; null for a heading that is no real day
  String? rawHeading;
  final body = <String>[];

  void close() {
    // A rule line that closes an entry (`---`) separates entries; it is no
    // part of the text.
    while (body.isNotEmpty && _rule.hasMatch(body.last.trim()) ||
        body.isNotEmpty && body.last.trim().isEmpty) {
      body.removeLast();
    }
    final content = body.join('\n').trim();
    body.clear();
    if (startLine == null) {
      if (content.isNotEmpty) {
        rejects.add(
          MindseraRowReject(
            file,
            1,
            MindseraReject.noDate,
            detail: file.isEmpty ? null : file,
          ),
        );
      }
      return;
    }
    if (day == null) {
      rejects.add(
        MindseraRowReject(
          file,
          startLine,
          MindseraReject.badDate,
          detail: rawHeading,
        ),
      );
      return;
    }
    if (content.isEmpty) {
      rejects.add(
        MindseraRowReject(file, startLine, MindseraReject.emptyEntry),
      );
      return;
    }
    entries.add(
      MindseraEntry(file: file, line: startLine, day: day, text: content),
    );
  }

  for (var i = 0; i < lines.length; i++) {
    final m = _datedHeading.firstMatch(lines[i].trim());
    if (m == null) {
      body.add(lines[i]);
      continue;
    }
    close();
    startLine = i + 1;
    day = _dayOf(m);
    rawHeading = lines[i].trim();
  }
  close();
}
