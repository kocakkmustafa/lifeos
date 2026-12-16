// LIFE-UI-03 / LIFE-019b-2 — Bugün / Keşfet / İçgörü ortak ekran metinleri.
//
// Metinler ARB'dedir (`lifeStrings*` anahtarları); bu sınıf ince bir
// sarmalayıcıdır. `tr` bayrağı, bu sınıfı genişleten diğer
// `life_strings_*.dart` dosyalarının hâlâ kullandığı TR/EN seçicisidir.
// Bayrakla kurulan örnek (testler) metinleri TR/EN yerelleştirmesinden okur.
import 'package:flutter/widgets.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';

class LifeStrings {
  const LifeStrings(this.tr, [this.loc]);

  final bool tr;

  /// Bağlamdan gelen yerelleştirme; yoksa `tr` bayrağına göre TR/EN.
  final AppLocalizations? loc;

  static LifeStrings of(BuildContext context) => LifeStrings(
    Localizations.localeOf(context).languageCode == 'tr',
    AppLocalizations.of(context),
  );

  AppLocalizations get _l =>
      loc ?? (tr ? AppLocalizationsTr() : AppLocalizationsEn());

  /// ARB'ye taşınmış `life_strings_*.dart` uzantılarının okuduğu
  /// yerelleştirme (bağlamdan ya da `tr` bayrağına göre TR/EN).
  AppLocalizations get l10n => _l;

  // Sohbet bağlantı satırı: ekranlar gösterir, sohbet yazar.
  String get chatAdd => _l.lifeStringsChatAdd;
  String get chatReply => _l.lifeStringsChatReply;
  String get chatFix => _l.lifeStringsChatFix;
  String get chatAsk => _l.lifeStringsChatAsk;

  // Güven metinleri
  String get notMedical => _l.lifeStringsNotMedical;
  String get notInvestment => _l.lifeStringsNotInvestment;
  String get correlationNote => _l.lifeStringsCorrelationNote;

  // Bugün
  String get today => _l.lifeStringsToday;
  String get goalsLabel => _l.lifeStringsGoalsLabel;
  String get search => _l.lifeStringsSearch;
  String tasksProgress(int pct) => _l.lifeStringsTasksProgress(pct);
  String get tasksName => _l.lifeStringsTasksName;
  String get waterName => _l.lifeStringsWaterName;
  String get caloriesIn => _l.lifeStringsCaloriesIn;
  String tasksValue(int done, int total) =>
      _l.lifeStringsTasksValue(done, total);
  String get routines => _l.lifeStringsRoutines;
  String routinesDone(int done, int total) =>
      _l.lifeStringsRoutinesDone(done, total);
  String get routinesEmpty => _l.lifeStringsRoutinesEmpty;
  String get tasksTitle => _l.lifeStringsTasksTitle;

  // Keşfet
  String get discover => _l.lifeStringsDiscover;
  String areaCount(int n) => _l.lifeStringsAreaCount(n);

  // İçgörü
  String get insights => _l.lifeStringsInsights;
  String get patternsTag => _l.lifeStringsPatternsTag;
  String get insightTag => _l.lifeStringsInsightTag;
  String get suggestionTag => _l.lifeStringsSuggestionTag;
}
