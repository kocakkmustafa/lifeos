// L2-053 — which language a part of a message is written in.
//
// The app language is only a default: a part written in another language is
// judged by that language's rules ("Mi salario 1200 €" on a Turkish phone is
// Spanish, its "mi" is not the Turkish question word). Pure Dart, no network.
library;

import 'package:lifeos/domain/text/circumflex_mark.dart';

/// The 14 languages the router knows. Regional forms (es_419, pt_BR, zh_Hans)
/// use the rules of their base language.
const kRouteLanguages = <String>[
  'tr',
  'en',
  'de',
  'es',
  'fr',
  'it',
  'pt',
  'pl',
  'id',
  'ar',
  'hi',
  'ja',
  'ko',
  'zh',
];

/// Base language of a locale code ('pt_BR' -> 'pt', 'zh-Hans' -> 'zh').
/// Unknown codes give 'en'.
String routeBaseLanguage(String? code) {
  if (code == null || code.isEmpty) return 'en';
  final base = code.toLowerCase().split(RegExp('[-_]')).first;
  return kRouteLanguages.contains(base) ? base : 'en';
}

const _latin = {'tr', 'en', 'de', 'es', 'fr', 'it', 'pt', 'pl', 'id'};

/// True for the languages written in Latin letters.
bool routeLatinLanguage(String lang) => _latin.contains(lang);

final _arabic = RegExp(r'[؀-ۿ]');
final _devanagari = RegExp(r'[ऀ-ॿ]');
final _kana = RegExp(r'[぀-ヿ]');
final _hangul = RegExp(r'[가-힯ᄀ-ᇿ㄰-㆏]');
final _han = RegExp(r'[一-鿿]');

/// Letters that belong to only one (or mostly one) Latin language.
const _strongLetters = <String, String>{
  'tr': 'ğşı',
  'de': 'ßä',
  'es': 'ñ¿¡',
  'pt': 'ãõ',
  'fr': 'œèêëîù',
  'it': 'òì',
  'pl': 'ąęłśźżńć',
};

/// Common words of each Latin language, folded (no accents). A word that is
/// common in two languages counts for both.
const _words = <String, String>{
  'tr':
      'bir bu ve icin dun bugun yarin harcadim aldim odedim ictim uyudum '
      'yurudum kostum lira tl kac kadar nasil degil hic yok cok ama ile gibi '
      'sonra oldu ettim yaptim bardak saat dakika adim kahve su para maas '
      'gelir gider bende benim bana sabah aksam gece hafta ay icecegim '
      'harcamadim icmedim mi mu misin miyim',
  'en':
      'the i and of to on for my spent drank slept today yesterday how much '
      'did didnt dont will was a in at with steps hours glass glasses coffee '
      'water last night paid bought got had walked this week month morning '
      'tomorrow is it that what many not no',
  'de':
      'ich und der die das habe hab heute gestern nicht kein keine fur wie '
      'viel ausgegeben getrunken geschlafen morgen werde will mein meine ist '
      'war schritte stunden mit zum beim auf noch bezahlt gekauft glas glaser '
      'kaffee wasser letzte nacht woche monat diese diesen einen ein euro',
  'es':
      'yo el la los las de en y que hoy ayer gaste bebi dormi cuanto cuantos '
      'manana voy no mi mis con por para un una del al salario pasos horas '
      'agua cafe he es esta este semana mes pague compre anoche vasos tome '
      'camine nada nunca quiero tengo pesos almuerzo cena',
  'fr':
      'je j le la les de des et en aujourd hui hier ai depense bu dormi '
      'combien demain vais ne pas mon ma mes pour avec un une du au est '
      'c cette ce semaine mois paye achete verres cafe eau heures pas '
      'marche rien jamais veux dois',
  'it':
      'io il lo la gli le di e ho oggi ieri speso bevuto dormito quanto '
      'domani non mio mia per con un una del e sono mi ma che caffe acqua '
      'ore passi settimana mese pagato comprato bicchieri stipendio niente '
      'mai voglio devo questa questo',
  'pt':
      'eu o a os as de em e hoje ontem gastei bebi dormi quanto amanha vou '
      'nao meu minha para com um uma do da no na copos agua cafe horas '
      'passos semana mes paguei comprei salario nada nunca quero preciso '
      'esta este essa reais real ontem obrigado',
  'pl':
      'ja i w na z sie dzisiaj dzis wczoraj wydalem wydalam wypilem wypilam '
      'spalem spalam ile jutro nie moj moja dla jest byl bylo zl zlotych '
      'krokow godzin kawe kawy wody szklanki tydzien miesiac zaplacilem '
      'kupilem nic nigdy chce musze',
  'id':
      'saya aku dan di ke yang ini itu hari kemarin tadi besok tidak belum '
      'berapa minum tidur habis bayar beli sudah udah akan mau rp ribu '
      'gelas jam langkah untuk dengan gaji uang kopi air pagi malam minggu '
      'bulan juta',
  // Hindi typed in Latin letters (Hinglish).
  'hi':
      'maine mera meri mere kal aaj kitna kitni kitne kya nahi nahin nhi '
      'karo kiya kiye diya diye liya liye piya piye hai hain tha thi wala '
      'wali wale rupaye rupay aur lekin bhi kar',
};

final _wordSets = {
  for (final e in _words.entries) e.key: e.value.split(' ').toSet(),
};

/// Folds Latin letters to plain ASCII-like form, lowercase. Turkish dotted and
/// dotless i both become "i".
String routeFold(String s) => routeFoldWithPlaces(s).text;

/// [routeFold] of [s], and for each place of the result (and its end) the
/// place in [s]. The result is longer than [s] (ß, œ) or shorter (the separate
/// circumflex mark): a place found in it is used on [s] through [at] only.
({String text, List<int> at}) routeFoldWithPlaces(String s) {
  final b = StringBuffer();
  final at = <int>[];
  var i = 0;
  for (final r in s.runes) {
    final typed = String.fromCharCode(r);
    if (typed != circumflexMark) {
      final c = switch (typed) {
        'İ' => 'i',
        'I' => 'ı',
        _ => typed,
      }.toLowerCase();
      final out = c == '’' ? "'" : _fold[c] ?? c;
      for (var k = 0; k < out.length; k++) {
        at.add(i);
      }
      b.write(out);
    }
    i += typed.length;
  }
  at.add(s.length);
  return (text: b.toString(), at: at);
}

const _fold = <String, String>{
  'á': 'a',
  'à': 'a',
  'â': 'a',
  'ä': 'a',
  'ã': 'a',
  'å': 'a',
  'ą': 'a',
  'é': 'e',
  'è': 'e',
  'ê': 'e',
  'ë': 'e',
  'ę': 'e',
  'í': 'i',
  'ì': 'i',
  'î': 'i',
  'ï': 'i',
  'ı': 'i',
  'ó': 'o',
  'ò': 'o',
  'ô': 'o',
  'ö': 'o',
  'õ': 'o',
  'ú': 'u',
  'ù': 'u',
  'û': 'u',
  'ü': 'u',
  'ç': 'c',
  'ć': 'c',
  'ğ': 'g',
  'ł': 'l',
  'ñ': 'n',
  'ń': 'n',
  'ş': 's',
  'ś': 's',
  'ź': 'z',
  'ż': 'z',
  'ß': 'ss',
  'œ': 'oe',
};

final _token = RegExp(r"[\p{L}\p{M}]+", unicode: true);

/// The language of [part], or null when the part itself does not say it.
///
/// Non-Latin scripts decide alone. Latin text is scored by letters that belong
/// to one language and by common words; a score needs at least two points and
/// a clear lead. [appLanguage] wins every tie it takes part in.
String? routeLanguageEvidence(String part, {String? appLanguage}) {
  if (_hangul.hasMatch(part)) return 'ko';
  if (_kana.hasMatch(part)) return 'ja';
  if (_han.hasMatch(part)) {
    return routeBaseLanguage(appLanguage) == 'ja' ? 'ja' : 'zh';
  }
  if (_arabic.hasMatch(part)) return 'ar';
  if (_devanagari.hasMatch(part)) return 'hi';
  final lower = joinedCircumflex(part).replaceAll('İ', 'i').toLowerCase();
  final score = <String, int>{};
  for (final MapEntry(:key, :value) in _strongLetters.entries) {
    for (final ch in value.split('')) {
      if (lower.contains(ch)) score[key] = (score[key] ?? 0) + 2;
    }
  }
  final tokens = [
    for (final m in _token.allMatches(routeFold(part))) m.group(0)!,
  ];
  for (final (i, t) in tokens.indexed) {
    for (final MapEntry(:key, :value) in _wordSets.entries) {
      if (!value.contains(t)) continue;
      // The Turkish question word never opens a sentence: "Mi salario" is
      // Spanish, "mi casa" Italian or Spanish.
      if (key == 'tr' && i == 0 && (t == 'mi' || t == 'mu')) continue;
      score[key] = (score[key] ?? 0) + 1;
    }
  }
  if (score.isEmpty) return null;
  final best = score.values.reduce((a, b) => a > b ? a : b);
  if (best < 2) return null;
  final top = [
    for (final l in kRouteLanguages)
      if (score[l] == best) l,
  ];
  final app = routeBaseLanguage(appLanguage);
  if (top.contains(app)) return app;
  final second = [
    for (final MapEntry(:key, :value) in score.entries)
      if (!top.contains(key)) value,
  ].fold<int>(0, (a, b) => a > b ? a : b);
  // A lead over the app language is needed to leave it.
  if (best - (score[app] ?? 0) < 2 && score.containsKey(app)) return null;
  if (best == second) return null;
  return top.first;
}

/// The language whose rules judge [part]: its own evidence, else [fallback],
/// else the app language.
String routeLanguageOf(String part, {String? appLanguage, String? fallback}) =>
    routeLanguageEvidence(part, appLanguage: appLanguage) ??
    fallback ??
    routeBaseLanguage(appLanguage);
