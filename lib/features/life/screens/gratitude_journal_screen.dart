import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/saved_value_change.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_yasam_detay.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/saved_record_actions.dart';

/// `/life/gratitude` — Gümüş Erik (LIFE-UI-04, tuval Yasam5).
///
/// Okuma ekranı: son 7 günün şükran notları. Yeni not sohbette eklenir;
/// a line opens to correct or delete it (L2-080).
class GratitudeJournalScreen extends ConsumerStatefulWidget {
  const GratitudeJournalScreen({super.key});

  @override
  ConsumerState<GratitudeJournalScreen> createState() =>
      _GratitudeJournalScreenState();
}

class _GratitudeDay {
  final DateTime date;
  final List<String> lines;
  const _GratitudeDay(this.date, this.lines);
}

class _GratitudeJournalScreenState
    extends ConsumerState<GratitudeJournalScreen> {
  static const _store = GratitudeJournalStore();
  static const _days = 7;

  List<_GratitudeDay> _history = const [];
  bool _loading = true;
  bool _failed = false;
  int _loadRevision = 0;

  @override
  void initState() {
    super.initState();
    BackupLifecycle.changes.addListener(_onLifetimeChanged);
    _load();
    ref.listenManual(appDayProvider, (_, _) => _load());
  }

  static String _key(DateTime d) => d.toIso8601String().substring(0, 10);

  Future<void> _load() async {
    final load = ++_loadRevision;
    final lifetime = BackupLifecycle.revision;
    final now = ref.read(dayClockProvider)();
    final result = <_GratitudeDay>[];
    try {
      for (var i = 0; i < _days; i++) {
        // Calendar days: one of them has 23 hours where the clock changes.
        final date = DateTime(now.year, now.month, now.day - i);
        final values = await _store.readDay(_key(date));
        if (!mounted ||
            load != _loadRevision ||
            lifetime != BackupLifecycle.revision ||
            BackupLifecycle.isWiping) {
          return;
        }
        result.add(_GratitudeDay(date, values));
      }
      setState(() {
        _history = result;
        _failed = false;
        _loading = false;
      });
    } on BackupOperationCancelled {
      // A wipe or account transition revoked the old content.
    } catch (_) {
      if (mounted && load == _loadRevision) {
        setState(() {
          _failed = true;
          _loading = false;
        });
      }
    }
  }

  SavedRecordActions _line(DateTime date, int line, String text) =>
      gratitudeRecord(_key(date), line, text, () {
        if (mounted) _load();
      });

  void _onLifetimeChanged() {
    if (!mounted) return;
    _loadRevision++;
    setState(() {
      _history = const [];
      _failed = false;
      _loading = true;
    });
    if (!BackupLifecycle.isWiping) _load();
  }

  @override
  void dispose() {
    BackupLifecycle.changes.removeListener(_onLifetimeChanged);
    _loadRevision++;
    super.dispose();
  }

  String _dayLabel(BuildContext context, LifeStrings s, int index, DateTime d) {
    if (index == 0) return s.today;
    if (index == 1) return s.gratitudeYesterday;
    return MaterialLocalizations.of(context).formatMediumDate(d);
  }

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    var total = 0;
    for (final d in _history) {
      total += d.lines.where((l) => l.trim().isNotEmpty).length;
    }
    final children = <Widget>[];
    if (_failed) {
      children.add(
        LifeCard(
          // LIFE-019: the retry button may take at most half of the row, so a
          // long localized label at large text scale wraps inside the button
          // instead of overflowing; the usual layout (message left, button
          // right) is unchanged.
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                Expanded(
                  child: Text(l10n.genericError, style: LifeType.body(context)),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth / 2),
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        _failed = false;
                        _loading = true;
                      });
                      _load();
                    },
                    style: TextButton.styleFrom(
                      minimumSize: const Size(
                        kLifeTouchTarget,
                        kLifeTouchTarget,
                      ),
                      foregroundColor: p.accentText,
                    ),
                    child: Text(l10n.retry, textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } else if (!_loading) {
      children.add(
        LifeHeroCard(
          label: s.gratitudeWeekLabel,
          value: s.gratitudeNoteCount(total),
        ),
      );
      var shown = 0;
      for (var i = 0; i < _history.length; i++) {
        final day = _history[i];
        final notes = <MapEntry<int, String>>[
          for (var n = 0; n < day.lines.length; n++)
            if (day.lines[n].trim().isNotEmpty) MapEntry(n + 1, day.lines[n]),
        ];
        if (notes.isEmpty) continue;
        shown++;
        children
          ..add(const SizedBox(height: LifeTokens.space5))
          ..add(
            Text(
              LifeType.upperOf(context, _dayLabel(context, s, i, day.date)),
              style: LifeType.label(context),
            ),
          )
          ..add(const SizedBox(height: LifeTokens.space2))
          ..add(
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  for (var n = 0; n < notes.length; n++)
                    LifeRow(
                      key: ValueKey('gratitude-note-$i-${notes[n].key}'),
                      title: notes[n].value,
                      onTap: () => openSavedRecord(
                        context,
                        _line(day.date, notes[n].key - 1, notes[n].value),
                      ),
                      divider: n < notes.length - 1,
                    ),
                ],
              ),
            ),
          );
      }
      if (shown == 0) {
        children
          ..add(const SizedBox(height: LifeTokens.space5))
          ..add(
            LifeCard(
              child: Text(s.gratitudeEmpty, style: LifeType.body(context)),
            ),
          );
      }
    }
    children
      ..add(const SizedBox(height: LifeTokens.space5))
      ..add(LifeChatLink(label: s.chatAsk));

    return LifeScreenScaffold(
      title: s.gratitudeScreenTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: children,
      ),
    );
  }
}

/// One line of the gratitude [day] (yyyy-MM-dd) as this list opens it.
SavedRecordActions gratitudeRecord(
  String day,
  int line,
  String text,
  void Function() changed,
) {
  final slot = SavedValueSlot.gratitude(day, line);
  return SavedRecordActions(
    title: text,
    text: text,
    correctText: (t) => slot.correctText(t, changed: changed),
    delete: () => slot.delete(changed: changed),
  );
}
