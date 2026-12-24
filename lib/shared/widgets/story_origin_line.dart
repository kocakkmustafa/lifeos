/// L2-063 — the original sentence at the record: where a saved story record
/// came from, shown on the record's own screen with the record's words
/// emphasised. Reads (never writes) the active owner's origin entries through
/// [StoryHistoryIndexes.current]; shows nothing when the record has none.
library;

import 'package:flutter/material.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// The index the app binds at start (null = none yet: no line is shown).
abstract final class StoryHistoryIndexes {
  static StoryHistoryIndex? current;
}

/// Entries of an owner (journal id -> reference); injectable for tests.
typedef StoryOriginReader =
    Future<Map<String, StoryOriginRef>> Function(String ownerRef);

class StoryOriginLine extends StatefulWidget {
  const StoryOriginLine({
    super.key,
    required this.recordId,
    required this.ownerRefNow,
    this.reader,
  });

  /// The saved record ('<kindId>:<key>') as the origin entry keeps it.
  final String? recordId;

  /// The owner of now: another owner's entries are never read.
  final String Function() ownerRefNow;

  /// Default: [StoryHistoryIndexes.current].
  final StoryOriginReader? reader;

  @override
  State<StoryOriginLine> createState() => _StoryOriginLineState();
}

class _StoryOriginLineState extends State<StoryOriginLine> {
  late Future<StoryOriginRef?> _found = _find();

  Future<StoryOriginRef?> _find() async {
    final id = widget.recordId;
    if (id == null) return null;
    try {
      final read = widget.reader ?? StoryHistoryIndexes.current?.entriesOf;
      if (read == null) return null;
      final entries = await read(widget.ownerRefNow());
      for (final r in entries.values) {
        if (r.recordId == id) return r;
      }
    } on Object {
      // No line is better than a wrong one.
    }
    return null;
  }

  @override
  void didUpdateWidget(StoryOriginLine old) {
    super.didUpdateWidget(old);
    if (old.recordId != widget.recordId) _found = _find();
  }

  static String _label(AppLocalizations l, RecordOrigin o) => switch (o) {
    RecordOrigin.said => l.storyOriginSaid,
    RecordOrigin.fromSource => l.storyOriginFromSource,
    RecordOrigin.inferred => l.storyOriginInferred,
    RecordOrigin.computed => l.storyOriginComputed,
    RecordOrigin.unconfirmed => l.storyOriginUnconfirmed,
  };

  @override
  Widget build(BuildContext context) => FutureBuilder<StoryOriginRef?>(
    future: _found,
    builder: (context, snap) {
      final r = snap.data;
      if (r == null || r.story.isEmpty) return const SizedBox.shrink();
      final theme = Theme.of(context);
      final l = AppLocalizations.of(context)!;
      final base = theme.textTheme.bodyMedium;
      return Padding(
        key: const ValueKey('story-origin-line'),
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.storyOriginTitle, style: theme.textTheme.labelMedium),
            const SizedBox(height: 4),
            Text.rich(
              TextSpan(
                style: base,
                children: [
                  TextSpan(text: r.story.substring(0, r.start)),
                  TextSpan(
                    text: r.story.substring(r.start, r.end),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: r.story.substring(r.end)),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Text(_label(l, r.origin), style: theme.textTheme.bodySmall),
          ],
        ),
      );
    },
  );
}
