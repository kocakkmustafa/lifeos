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
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/routing/route_rules.dart';
import 'package:lifeos/features/chat/chat_life_providers.dart';
import 'package:lifeos/features/chat/local_edit_intent.dart';
import 'package:lifeos/features/chat/local_health_intent.dart' show foldTr;
import 'package:lifeos/features/finance/domain/finance_story_expense.dart'
    show storyRecordIdOfTx;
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
import 'package:lifeos/features/story/story_strip_assembly.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart'
    show currentCaptureOwnerRef, savedMoodChangeProvider;
import 'package:lifeos/features/today/domain/saved_money_change.dart';
import 'package:lifeos/features/today/presentation/screens/mood_list_screen.dart'
    show openSavedMood;
import 'package:lifeos/features/today/presentation/widgets/day_entry_open.dart';
import 'package:lifeos/features/today/presentation/widgets/mood_recent_notes.dart'
    show moodDayKey;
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
    : _appLanguage = languageCode,
      _day = captureDayOf(text, now: now, languageCode: languageCode),
      _night = captureDayOf(
        text,
        now: now,
        sleep: true,
        languageCode: languageCode,
      );

  final String text;
  final DateTime now;
  final String? _appLanguage;
  final CaptureDay _day, _night;

  DateTime get today => DateTime(now.year, now.month, now.day);

  /// A day was said that can not be told for sure: no record is picked.
  bool get dayOpen => _day.open;

  /// The day the words name; null when they name none.
  DateTime? get day => _day.date ?? (_day.mentioned ? today : null);
  DateTime get night => _night.date ?? today;

  static final _split = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

  /// A script without spaces stands apart from a Latin name in it
  /// ("把Netflix改成").
  static final _edge = RegExp(
    r'(?<=[\p{sc=Latin}\p{N}])(?=[\p{sc=Han}\p{sc=Hira}\p{sc=Kana}\p{sc=Hang}])|'
    r'(?<=[\p{sc=Han}\p{sc=Hira}\p{sc=Kana}\p{sc=Hang}])(?=[\p{sc=Latin}\p{N}])',
    unicode: true,
  );
  static String _fold(String s) => foldTr(s).replaceAll(_edge, ' ');

  static Set<String> _tokens(String s) => {
    for (final w in _fold(s).split(_split))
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
  bool _says(String n) => _said.any(
    (w) => (w.startsWith(n) && _ends(n, w.substring(n.length))) || _turns(n, w),
  );

  /// What a language sets behind a word that stays the same word, folded:
  /// "kahveyi" is the kahve, "kahverengi" and "kirazı" are other things.
  static final _endings = <String, RegExp>{
    for (final MapEntry(:key, :value) in const {
      'tr':
          '(?:l[ae]r)?(?:[iu]m(?:[iu]z)?|m(?:[iu]z)?|[iu]n(?:[iu]z)?|'
          'n(?:[iu]z)?|s?[iu])?'
          '(?:y?[iu]|n[iu]|n?[iu]n|[yn]?[ae]|n?[dt][ae]n?|y?l[ae])?(?:ki)?',
      'de': 'e|e?n|e?s|er',
      'en': 'ing|ed',
      'fr': 'x',
      'ar': 'ي|ك|ه|ها|نا|كم|هم|ات',
      'hi': 'े|ें|ों|ो|ियाँ|ियां|ियों',
      'pl': 'a|u|owi|em|om|ie|y|i|e|ów|ę|ą|ami|ach',
      'id': 'nya|ku|mu',
    }.entries)
      key: RegExp('^(?:$value)\$', unicode: true),
  };
  static final _plural = RegExp(r'^(?:e?s)?$');

  /// Languages that change the last letters of the word itself, folded:
  /// "gelato" is said as "gelati", "refeição" as "refeições".
  static const _changed = <String, List<(String, String)>>{
    'ar': [('ة', 'ت')],
    'es': [('z', 'ces')],
    'it': [('io', 'i'), ('o', 'i'), ('e', 'i')],
    'pt': [('ão', 'ões'), ('m', 'ns')],
  };

  /// The language read from the words, and the app's: a short sentence is
  /// easily read as another one.
  late final _languages = {
    _language,
    if (_appLanguage case final a?) routeBaseLanguage(a),
  };

  /// [word] is [name] with its last letters changed. In Arabic they change
  /// only before "my", "your", "our".
  bool _turns(String name, String word) {
    if (name.length < 4) return false;
    for (final l in _languages) {
      for (final (end, to) in _changed[l] ?? const <(String, String)>[]) {
        if (!name.endsWith(end)) continue;
        final form = name.substring(0, name.length - end.length) + to;
        if (l != 'ar') {
          if (word == form) return true;
        } else if (word.startsWith(form) &&
            _endings[l]!.hasMatch(word.substring(form.length))) {
          return true;
        }
      }
    }
    return false;
  }

  late final _language = routeBaseLanguage(
    routeMessage(text, appLanguage: _appLanguage, now: now).language,
  );

  static RegExp _u(String s) => RegExp(s, unicode: true);
  static final _latin = _u(r'\p{sc=Latin}');
  static final _hangul = _u(r'\p{sc=Hang}');
  static final _kana = _u(r'[\p{sc=Kana}ー]');
  static final _noSpaces = _u(r'[\p{sc=Han}\p{sc=Hira}]');
  static final _arabic = _u(r'\p{sc=Arab}');

  /// The small words Korean sets behind a noun: "커피를" is the 커피,
  /// "커피머신" is another thing.
  static final _particles = _u(
    r'^들?(?:값|비|요금|때)?(?:을|를|은|는|이|가|의|에서?|도|만|와|과|이?랑|으?로|까지|부터)?'
    r'(?!\p{sc=Hang})',
  );

  /// [rest], what follows [name] in the same word, leaves it the same thing.
  bool _ends(String name, String rest) {
    if (rest.isEmpty) return true;
    final last = String.fromCharCode(name.runes.last);
    if (_noSpaces.hasMatch(last)) return true; // such a word shows no end
    if (_kana.hasMatch(last)) return !rest.startsWith(_kana);
    if (_hangul.hasMatch(last)) return _particles.hasMatch(rest);
    // "swim" is said as "swimming".
    if (_language == 'en' && rest == '${last}ing') return true;
    return (name.length >= 4 || !_latin.hasMatch(last)) &&
        (_plural.hasMatch(rest) ||
            (_endings[_language]?.hasMatch(rest) ?? false));
  }

  /// How well [name] fits the words; 0: not at all. "kahve" fits "kahveyi".
  /// A name said whole fits best, the longer one before the shorter; else at
  /// least half of its telling words must have been said.
  int fits(String name) {
    final whole = _fold(name).trim();
    if (whole.length >= 2 && _holds(_fold(text), whole)) {
      return 1000 + whole.length;
    }
    final words = _tokens(name);
    if (!words.any(_says)) return 0;
    final telling = _telling(words, now);
    final n = telling.where(_says).length;
    return n * 2 >= telling.length ? n : 0;
  }

  /// [name] stands in [said] as whole words, the last with an ending at most
  /// (none behind a name of three letters); a script that sets no space
  /// between words has no such edge.
  bool _holds(String said, String name) {
    final first = String.fromCharCode(name.runes.first);
    final before = _noSpaces.hasMatch(first)
        ? ''
        : _kana.hasMatch(first)
        ? r'(?<![\p{sc=Kana}ー])'
        : _arabic.hasMatch(first)
        // "The", "and", "to" are written together with the word.
        ? r'(?<![\p{L}\p{M}\p{N}])[وف]?(?:ال|بال|كال|لل|[بل])?'
        : r'(?<![\p{L}\p{M}\p{N}])';
    return _u(
      '$before${RegExp.escape(name)}([\\p{L}\\p{M}\\p{N}]*)',
    ).allMatches(said).any((m) => _ends(name, m[1]!));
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
  if (kind == EditKind.mood) {
    // A day has one mood; no day said means today.
    final mood = await container
        .read(savedMoodChangeProvider)
        .on(moodDayKey(words.day ?? words.today));
    return mood == null
        ? null
        : (context, ref) => openSavedMood(context, ref, mood);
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
  // Offered, the story's own history leads to what the story saved.
  final inHistory = StoryStripSources.history(currentCaptureOwnerRef) != null;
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
            inHistory && storyRecordIdOfTx(tx.id) != null ||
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
