/// L2-080 — from the words of a correction to the saved record they mean, in
/// the stores of the signed-in account, on the device: the one record that
/// fits, or none when several or no record fit (the list is opened then). It
/// only reads; what changes a record is its own sheet, after a tap.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/services/lifestyle_repository.dart'
    show lifestyleActivitiesProvider;
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show CaptureDay, captureDayOf, captureExplicitCurrencyCode;
import 'package:lifeos/domain/routing/route_rules.dart';
import 'package:lifeos/features/chat/chat_life_providers.dart';
import 'package:lifeos/features/chat/local_edit_intent.dart';
import 'package:lifeos/features/chat/local_health_intent.dart' show foldTr;
import 'package:lifeos/features/finance/finance_transactions_screen.dart';
import 'package:lifeos/features/finance/providers/finance_a_providers.dart';
import 'package:lifeos/features/health/presentation/screens/meds_management_screen.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_screen.dart';
import 'package:lifeos/features/health/screens/bloodwork/marker_detail_screen.dart';
import 'package:lifeos/features/life/presentation/screens/habits_screen.dart';
import 'package:lifeos/features/life/presentation/screens/quarterly_plan_screen.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/features/life/providers/quarterly_plan_provider.dart';
import 'package:lifeos/features/life/screens/gratitude_journal_screen.dart';
import 'package:lifeos/features/life/screens/lifestyle_activities_screen.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/saved_money_change.dart';
import 'package:lifeos/features/today/presentation/widgets/day_entry_open.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_finans_a.dart';
import 'package:lifeos/shared/design/life_strings_saglik.dart';
import 'package:lifeos/shared/design/life_strings_yasam_detay.dart';
import 'package:lifeos/shared/widgets/saved_record_actions.dart';

/// Opens one found record.
typedef SavedRecordOpen =
    Future<void> Function(BuildContext context, WidgetRef ref);

/// The title and the place of the list of [kind]; null: it has none.
(String, String)? savedRecordList(BuildContext context, EditKind kind) {
  final l = AppLocalizations.of(context)!;
  final s = LifeStrings.of(context);
  return switch (kind) {
    EditKind.water => (l.todayHydrationTitle, '/today/health/hydration'),
    EditKind.sleep => (s.sleepDetail, '/today/health/sleep'),
    EditKind.expense ||
    EditKind.income => (s.finTransactions, '/finance/transactions'),
    EditKind.mood => (l.todayMoodTitle, '/today/mood'),
    EditKind.lab => (l.healthBloodworkMenu, '/health/bloodwork'),
    EditKind.med => (l.healthMedsManagementTitle, '/health/meds/manage'),
    EditKind.habit => (l.lifeHabitsTitle, '/life/habits'),
    EditKind.goal ||
    EditKind.plan => (l.lifeTopBarQuarterlyPlan, '/life/quarterly-plan'),
    EditKind.gratitude => (s.gratitudeScreenTitle, '/life/gratitude'),
    EditKind.lifestyle => (s.lifestyleActivitiesTitle, '/life/lifestyle'),
    EditKind.any || EditKind.multi => null,
  };
}

/// What a person can call a record by, and how it opens.
typedef _Found = ({String name, SavedRecordOpen open});

/// The kinds looked through when the words name no kind.
const kNamedRecordKinds = [
  EditKind.expense,
  EditKind.income,
  EditKind.med,
  EditKind.habit,
  EditKind.goal,
  EditKind.lifestyle,
  EditKind.gratitude,
  EditKind.lab,
];

/// The words about a record: what was said, and the day it names.
class RecordWords {
  RecordWords(this.text, {required this.now, String? languageCode})
    : _day = captureDayOf(text, now: now, languageCode: languageCode),
      _night = captureDayOf(
        text,
        now: now,
        sleep: true,
        languageCode: languageCode,
      );

  final String text;
  final DateTime now;
  final CaptureDay _day, _night;

  DateTime get today => DateTime(now.year, now.month, now.day);

  /// A day was said that can not be told for sure: no record is picked.
  bool get dayOpen => _day.open;

  /// Another day than today was said.
  bool get elsewhere => _day.elsewhere;

  /// The day the words name; null when they name none.
  DateTime? get day => _day.date ?? (_day.mentioned ? today : null);
  DateTime get night => _night.date ?? today;

  static final _split = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);
  static final _spaced = RegExp(
    r'^[\p{sc=Latin}\p{sc=Cyrillic}\p{N}]',
    unicode: true,
  );

  static Set<String> _tokens(String s) => {
    for (final w in foldTr(s).split(_split))
      if (w.length >= 4 && !RegExp(r'^\d').hasMatch(w)) w,
  };

  /// Words that order the change, in any language, and small words of four
  /// letters or more: they name no record.
  static final _order = RegExp(
    '^(?:${[for (final r in kRouteRules.values) ?r.change].join('|')}|'
    'make|mach|mache|setze|mets|mettez|metti|poner|ustaw|jadikan|'
    'with|from|this|that|instead|please|bitte)\$',
    unicode: true,
  );

  /// The words of a name that tell it from another record: no currency, no
  /// day, no word of a kind and none of the order itself. A name of three
  /// letters fits only as a whole ("gym"), so "the" and "den" never do.
  static Set<String> _telling(Set<String> words, DateTime now) => {
    for (final w in words)
      if (captureExplicitCurrencyCode('1 $w') == null &&
          editKindsOf(w).isEmpty &&
          !_order.hasMatch(w) &&
          !captureDayOf(w, now: now).mentioned)
        w,
  };

  late final _said = _tokens(text);
  bool _says(String n) => _said.any((w) => w.startsWith(n));

  /// How well [name] fits the words; 0: not at all. "kahve" fits "kahveyi".
  /// A name said whole fits best, the longer one before the shorter; else at
  /// least half of its telling words must have been said.
  int fits(String name) {
    final whole = foldTr(name).trim();
    if (whole.length >= 2 && _holds(foldTr(text), whole)) {
      return 1000 + whole.length;
    }
    final words = _tokens(name);
    if (!words.any(_says)) return 0;
    final telling = _telling(words, now);
    final n = telling.where(_says).length;
    return n * 2 >= telling.length ? n : 0;
  }

  /// [name] stands in [said] from the start of a word; a script without
  /// spaces between words has no such edge.
  static bool _holds(String said, String name) {
    if (!_spaced.hasMatch(name)) return said.contains(name);
    final end = name.length < 4 ? r'(?:$|[^\p{L}\p{N}])' : '';
    return RegExp(
      '(?:^|[^\\p{L}\\p{N}])${RegExp.escape(name)}$end',
      unicode: true,
    ).hasMatch(said);
  }
}

/// The record of [kind] that [words] mean, or null.
Future<SavedRecordOpen?> findSavedRecord(
  ProviderContainer container,
  EditKind kind,
  RecordWords words,
) async {
  if (words.dayOpen) return null;
  if (kind == EditKind.water || kind == EditKind.sleep) {
    // An amount of a day has no name: the only one of that day fits.
    final all = await _dayEntries(container, kind, words);
    return all.length == 1 ? all.single.open : null;
  }
  var best = 0;
  SavedRecordOpen? open;
  for (final f in await _named(container, kind, words)) {
    final n = words.fits(f.name);
    if (n == 0 || n < best) continue;
    open = n == best ? null : f.open; // two that fit alike: neither
    best = n;
  }
  return open;
}

Future<List<_Found>> _dayEntries(
  ProviderContainer container,
  EditKind kind,
  RecordWords words,
) async {
  final water = kind == EditKind.water;
  final day = water ? words.day ?? words.today : words.night;
  final repo = container.read(dailyEntryRepositoryProvider);
  await repo.ensureBoxOpen(); // a closed box reads as an empty day
  final entries = repo.listEntriesByDateRange(
    day,
    day,
    water ? TrackerTypes.hydrationMl : TrackerTypes.sleepTstMin,
  );
  return [
    for (final e in entries)
      if (DateUtils.isSameDay(e.date, day))
        (
          name: '',
          open: (context, ref) {
            final s = LifeStrings.of(context);
            final value = water
                ? '${e.value.toInt()} ml'
                : s.hoursMinutes(e.value);
            return openDayEntry(
              context,
              ref,
              e,
              title: '${dayEntryDate(context, e.date)} · $value',
              unit: water ? 'ml' : s.hourUnit,
              perUnit: water ? 1 : 60,
            );
          },
        ),
  ];
}

_Found _sheet(
  String name,
  SavedRecordActions Function(BuildContext context) of,
) => (name: name, open: (context, _) => openSavedRecord(context, of(context)));

Future<List<_Found>> _named(
  ProviderContainer container,
  EditKind kind,
  RecordWords words,
) async {
  switch (kind) {
    case EditKind.expense || EditKind.income:
      return _money(container, kind.name, words);
    case EditKind.med:
      return [
        for (final m in container.read(medsManagementRepoProvider).load())
          _sheet(m.name, (c) => MedsManagementScreen.record(c, m)),
      ];
    case EditKind.habit:
      final repo = container.read(habitRepositoryProvider);
      await repo.ensureBoxOpen();
      return [
        for (final h in await repo.getHabits())
          _sheet(h.name, (c) => habitRecord(c, h)),
      ];
    case EditKind.goal:
      final repo = container.read(quarterlyPlanRepositoryProvider);
      return [
        for (final p in await repo.getAllPlans())
          for (final g in p.goals)
            _sheet(g.title, (c) => QuarterlyPlanScreen.goalRecord(c, p.id, g)),
      ];
    case EditKind.lifestyle:
      return [
        for (final a in container.read(lifestyleActivitiesProvider))
          _sheet(a.title, (c) => lifestyleRecord(c, a)),
      ];
    case EditKind.gratitude:
      return _gratitude(container, words);
    case EditKind.lab:
      return _labs(
        await container.read(bloodworkEntriesProvider.future),
        words,
      );
    default:
      return const [];
  }
}

bool _onDay(RecordWords words, DateTime? date) =>
    words.day == null || DateUtils.isSameDay(words.day, date);

List<_Found> _labs(List<Map<String, dynamic>> rows, RecordWords words) {
  final out = <_Found>[];
  for (final r in rows) {
    final (id, value) = (r['id'], r['value']);
    final marker = kBloodMarkers
        .where((m) => m.id == r['markerId'])
        .firstOrNull;
    if (id is! String || value is! num || marker == null) continue;
    if (!_onDay(words, DateTime.tryParse('${r['date']}'))) continue;
    out.add(
      _sheet(
        marker.shortName,
        (c) => bloodRecord(c, marker, id, value.toDouble()),
      ),
    );
  }
  return out;
}

/// The movements of the named day, or of this month and the one before.
Future<List<_Found>> _money(
  ProviderContainer container,
  String type,
  RecordWords words,
) async {
  final day = words.day;
  final months = day != null
      ? [DateTime(day.year, day.month)]
      : [
          DateTime(words.now.year, words.now.month),
          DateTime(words.now.year, words.now.month - 1),
        ];
  final out = <_Found>[];
  for (final month in months) {
    // Held while it loads: nobody else watches it from the chat.
    final held = container.listen(
      financeMonthTransactionsProvider(month).future,
      (_, _) {},
    );
    try {
      for (final tx in await held.read()) {
        if (tx.type != type ||
            !SavedMoneyChange.covers(tx.id, tx.type) ||
            !_onDay(words, DateTime.tryParse(tx.date))) {
          continue;
        }
        out.add((
          name: tx.note.isEmpty ? tx.category : tx.note,
          open: (context, _) => Navigator.of(context).push<void>(
            MaterialPageRoute(
              builder: (_) => FinanceTransactionDetailScreen(tx: tx),
            ),
          ),
        ));
      }
    } finally {
      held.close();
    }
  }
  return out;
}

/// The lines of the named day, or of the seven days its list shows.
Future<List<_Found>> _gratitude(
  ProviderContainer container,
  RecordWords words,
) async {
  final store = container.read(chatGratitudeStoreProvider);
  final (day, t) = (words.day, words.today);
  final days = day != null
      ? [day]
      : [for (var i = 0; i < 7; i++) DateTime(t.year, t.month, t.day - i)];
  final out = <_Found>[];
  for (final d in days) {
    final key =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
    for (final (i, line) in (await store.readDay(key)).indexed) {
      if (line.trim().isEmpty) continue;
      out.add(_sheet(line, (_) => gratitudeRecord(key, i, line, () {})));
    }
  }
  return out;
}
