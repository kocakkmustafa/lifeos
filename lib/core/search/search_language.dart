/// L2-105 — what the search knows of a language: the words of a question
/// that name nothing to look for, and the words for days and months.
///
/// Quiet are the closed classes (question words, pronouns, articles,
/// prepositions, particles, auxiliaries) and the few verbs that only say
/// that something was recorded: go, do, have, get, take, buy, pay, see. A
/// verb that names what was done (visit, run, measure) is never quiet.
///
/// Nothing here is shown: these are words a person types. The text audit
/// counts the table by its language keys; its baseline names this file.
library;

import 'package:lifeos/core/search/search_letters.dart';
import 'package:lifeos/core/search/search_money.dart';

/// The measure of money that went out, for a word such as "spent".
const String kSpentMeasure = 'expense';

class SearchLanguage {
  SearchLanguage._({
    required this.asked,
    required String quiet,
    String months = '',
    String monthMark = '',
    String yesterday = '',
    String today = '',
    String beforeYesterday = '',
    String lastWeek = '',
    String thisWeek = '',
    String lastMonth = '',
    String thisMonth = '',
    String water = '',
    String sleep = '',
    String weight = '',
    String training = '',
    this.asWritten = '',
    String beside = '',
    String units = '',
    String money = '',
    String apart = '',
    String lastNight = '',
    String intake = '',
    this.intakeBefore = '',
    this.intakeBehind = '',
    this.dayEnding = '',
    this.unspaced = false,
  }) : quiet = _words(quiet),
       water = _words(water),
       sleep = _words(sleep),
       weight = _words(weight),
       training = _words(training),
       spent = _words(asked.spent),
       _pay = _words(asked.pay),
       _buy = _words(asked.buy),
       _price = _words(asked.price),
       _expense = _words(asked.expense),
       _spend = _words(asked.spend),
       _cost = _words(asked.cost),
       _named = _words(asked.named),
       _unclear = _words('${asked.unclear} ${asked.unclearSpent}'),
       beside = _words(beside),
       units = _words(units),
       intake = _words(intake),
       money = _words(money),
       apart = _words(apart),
       lastNight = plainLetters(lastNight),
       _phrases = [
         for (final w
             in '$quiet $water $sleep $weight $training ${asked.spent} '
                     '${asked.price} ${asked.cost} ${asked.unclear}'
                 .split(RegExp(r'\s+')))
           if (w.contains('_'))
             (
               RegExp(
                 '(?<![\\p{L}\\p{N}])'
                 '${plainLetters(w).split('_').join(r"[\s'’-]+")}'
                 '(?![\\p{L}\\p{N}])',
                 unicode: true,
               ),
               plainLetters(w).replaceAll('_', ''),
             ),
       ],
       months = [
         for (final m in months.split(RegExp(r'\s+')))
           if (m.isNotEmpty)
             [for (final form in m.split('/')) plainLetters(form)],
       ],
       monthMark = plainLetters(monthMark),
       yesterday = plainLetters(yesterday),
       today = plainLetters(today),
       beforeYesterday = plainLetters(beforeYesterday),
       lastWeek = plainLetters(lastWeek),
       thisWeek = plainLetters(thisWeek),
       lastMonth = plainLetters(lastMonth),
       thisMonth = plainLetters(thisMonth);

  static Set<String> _words(String list) => {
    for (final w in list.split(RegExp(r'\s+')))
      if (w.isNotEmpty) plainLetters(w).replaceAll('_', ''),
  };

  /// Folded with [plainLetters]. In an unspaced language: pieces to cut out.
  final Set<String> quiet;

  /// Twelve lists of forms, January first; empty when the search reads the
  /// months of this language already ([readSearchWords]) or as numbers.
  final List<List<String>> months;

  /// Words that may stand before a month and go with it, as a pattern.
  final String monthMark;

  /// Patterns, folded with [plainLetters] as the text they are read on.
  final String yesterday;
  final String today;
  final String beforeYesterday;
  final String lastWeek;
  final String thisWeek;
  final String lastMonth;
  final String thisMonth;

  /// What may be written onto a word for a day (Korean particles), as a
  /// pattern.
  final String dayEnding;

  /// What a person says of water, of sleep, of their weight and of training:
  /// the noun with its forms and the forms of the verb ("drank", "slept").
  /// Folded with [plainLetters]; in Japanese the stems a question leaves.
  /// Words written with `_` between them count only together ("work_out").
  final Set<String> water;
  final Set<String> sleep;
  final Set<String> weight;
  final Set<String> training;

  /// What a person says of money that went out. Most of the verbs are
  /// [quiet]: "how much rent did I pay" asks for the rent; they count when
  /// nothing else is asked for ([spendingTerm]).
  final Set<String> spent;

  /// The words and patterns of money ([kMoneyWords]).
  final MoneyWords asked;
  final Set<String> _pay;
  final Set<String> _buy;
  final Set<String> _price;
  final Set<String> _expense;
  final Set<String> _spend;
  final Set<String> _cost;
  final Set<String> _named;
  final Set<String> _unclear;

  /// The words that only say that it is asked about money. A bill or a
  /// subscription is a part of the name and not among them.
  late final Set<String> moneyWords = {
    ..._pay,
    ..._buy,
    ..._price,
    ..._expense,
    ..._spend,
    ..._cost,
    ..._unclear,
    if (!unspaced) ...money,
  };

  /// The words for a bill or a subscription.
  Set<String> get bills => _named;

  /// A quiet word that is another word once folded: Turkish "şu" (that) and
  /// "su" (water). Quiet only where it is typed with its own letters.
  final String asWritten;

  /// Words beside a measure that name nothing to look for: how it is counted
  /// ("on average", "per week"), the [units] of the body's measures (hours,
  /// glasses, kilos, nights) and the names of [money]. Left out only beside a
  /// word of a measure: "how many hours did I work" still asks for hours.
  final Set<String> beside;
  final Set<String> units;
  final Set<String> money;

  /// Korean words that only begin like one of a measure (sneakers) and are
  /// no form of it.
  final Set<String> apart;

  /// The night before today, as a pattern.
  final String lastNight;

  final List<(RegExp, String)> _phrases;

  /// [text], folded with [plainLetters], with the words that count only
  /// together written as one.
  String joined(String text) {
    var out = text;
    for (final (pattern, word) in _phrases) {
      out = out.replaceAll(pattern, word);
    }
    return out;
  }

  /// The stored metrics that [term], a word of a question, is said of. What
  /// was spent is kept as `expense` ([kSpentMeasure]).
  List<String> measuresOf(String term) => [
    if (_among(water, term)) ...['water', 'water_ml'],
    if (_among(sleep, term)) ...['sleep', 'sleep_hours'],
    if (_among(weight, term)) 'weight',
    if (_among(training, term)) ...[
      'workout',
      'workout_minutes',
      'cardio_minutes',
    ],
    if (_among(spent, term)) kSpentMeasure,
  ];

  /// The other forms of [term] among the words of its measure ("suyu", "su").
  Iterable<String> formsOf(String term) => [
    for (final list in [water, sleep, weight, training])
      if (_among(list, term))
        for (final word in list)
          if (_sameStem(word, term)) word,
  ];

  static bool _sameStem(String a, String b) {
    final short = a.length < b.length ? a : b;
    final long = identical(short, a) ? b : a;
    return short.length < 3
        ? long.startsWith(short)
        : long.startsWith(short.substring(0, short.length - 1));
  }

  /// Whether [plain], a question folded and [joined], asks about money
  /// (search_money.dart). [find] looks for a pattern standing alone; [sum]
  /// says whether a sum is asked, and not how much of a thing.
  MoneyAsked moneyIn(
    String plain,
    List<String> words,
    RegExpMatch? Function(String pattern) find,
    bool Function() sum,
  ) {
    bool said(Set<String> list) => unspaced
        ? list.any(plain.contains)
        : words.any((word) => _among(list, word));
    if (find(asked.notPaid) != null) return MoneyAsked.maybe;
    // "The price of the medicine" asks for a sum, "when" or "where" does not.
    MoneyAsked named() =>
        find(asked.notSum) != null && find(asked.howMuchSpent) == null
        ? MoneyAsked.paid
        : MoneyAsked.yes;
    if (said(_price)) return named();
    final pay = said(_pay) || said(_named) || !unspaced && said(money);
    if (pay && sum() || said(_buy) && find(asked.forHowMuch) != null) {
      return MoneyAsked.yes;
    }
    if (pay || said(_buy)) {
      return said(_spend) && sum() ? MoneyAsked.howMuchSpent : MoneyAsked.paid;
    }
    if (find(asked.energy) != null) return MoneyAsked.other;
    if (said(_expense)) return named();
    if (find(asked.span) != null) return MoneyAsked.other;
    if (find(asked.phrase) != null) return MoneyAsked.yes;
    // "It cost me my sleep".
    if (said(_cost)) {
      if (said(sleep)) return MoneyAsked.maybe;
      // Beside "gekostet" the thing may have been tasted.
      return find(asked.howMuchSpent) == null
          ? MoneyAsked.paid
          : MoneyAsked.yes;
    }
    if (said(_spend)) {
      return find(asked.howMuchSpent) == null
          ? MoneyAsked.spent
          : MoneyAsked.howMuchSpent;
    }
    return said(_unclear) || find(asked.howMuch) != null
        ? MoneyAsked.maybe
        : MoneyAsked.no;
  }

  /// Whether [term] only says how one of [measures] is counted.
  bool isBeside(String term, Set<String> measures) =>
      measures.isNotEmpty &&
      (_among(beside, term) ||
          (measures.contains(kSpentMeasure) && _among(money, term)) ||
          (measures.any((m) => m != kSpentMeasure) && _among(units, term)));

  /// Korean writes its many endings onto the verb: the first two syllables
  /// say which one it is. An Arabic word counts with its article too.
  bool _among(Set<String> words, String term) =>
      words.contains(term) ||
      (withoutArticle(term) != null && words.contains(withoutArticle(term))) ||
      (term.length > 2 &&
          isHangul(term.runes.first) &&
          !apart.any(term.startsWith) &&
          words.any((w) => w.length > 1 && term.startsWith(w)));

  /// Verbs of drinking, eating, taking and consuming, beyond the quiet ones.
  /// Where another thing is named they say nothing about which thing is meant
  /// ([termsBesideIntake]). Those of [water] ask for it where no other is.
  final Set<String> intake;

  /// In an unspaced language: such a verb written onto its thing, as a
  /// pattern of the beginning and one of the end of a term.
  final String intakeBefore;
  final String intakeBehind;

  bool isIntake(String term) => _among(intake, term);

  bool isUnit(String term) => _among(units, term);

  /// The verb that asks for water, or null.
  String? get drinkVerb => intake.where(water.contains).firstOrNull;

  /// Written without spaces (Chinese, Japanese).
  final bool unspaced;

  /// What is known of the language of [tag] (`pt_BR`, `zh-Hans`, `tr`); null
  /// for a language the app does not speak.
  static SearchLanguage? of(String? tag) =>
      tag == null ? null : _all[tag.split(RegExp('[-_]')).first.toLowerCase()];

  static final Map<String, SearchLanguage> _all = {
    'tr': SearchLanguage._(
      asked: kMoneyWords['tr']!,
      quiet:
          'almışım vermişim neye yapmışım şimdi nasıl uzun uzak gördüm gördük izledim izledik izlediğim gördüğüm '
          'ne neler neyi nedir neden niye niçin nasıl nasıldı zaman zamandı '
          'kaç kaça kaçta kadar hangi hangisi nerede nereye nereden kim kimi '
          'kiminle mı mi mu mü mıyım miyim mısın misin mıydı miydi muydu müydü '
          'bir ve ile için bu şu_an şu_anda şu_anki o da de ki ben benim bana beni bende biz bizim '
          'ya gibi olan oldu olmuş var yok vardı yoktu en son sonra önce daha '
          'çok az her hiç toplam gün gününde günü tarih tarihte defa kez kere '
          'gittim gittik gittiğim gitmiştim gidiyorum gitmek yaptım yaptık '
          'yaptığım yapmıştım yapıldı ettim ettik ettiğim etmiştim edildi '
          'aldım aldık aldığım almıştım alındı verdim verdik verdiğim '
          'vermiştim ödedim ödedik ödediğim ödemiştim ödeme götürdüm götürdük '
          'getirdim harcadım harcadık harcamışım',
      asWritten: 'şu',
      months:
          'ocak şubat mart nisan mayıs haziran temmuz ağustos eylül ekim '
          'kasım aralık',
      water:
          'su suyu suya sudan içtim içtik içtiğim içmişim içmiştim içiyorum '
          'içerim içmek içilen içme',
      sleep:
          'uyudum uyuduk uyuduğum uyumuşum uyumuştum uyuyorum uyurum '
          'uyumak uyku uykum uykuda uykumu',
      weight:
          'tartım tartıda tartılışımda tartıldığımda kilo kilom kilomu kiloyum kiloydum kilodayım kilodaydım '
          'kilogramım ağırlığım tartıldım tartıldık tartılmıştım '
          'zayıfladım zayıflamışım',
      training:
          'spor sporu spora sporda antrenman antrenmanı antrenmana antrenmanım '
          'idman idmanı idmana egzersiz egzersizi egzersize',
      beside:
          'sıklıkla sık yapıyorum değişimim değişimi değişim güncel kaydı kayıtları kayıtlarım geçmişi fazla ortalamam gündür bugünkü ayırdım yapmıyorum yapmadım durumda ortalama genelde günde günlük haftada haftalık ayda aylık '
          'ayındaki ayında yeterince',
      units:
          'sürem sürdü dakikaydı saatti saat saatte dakika bardak bardağı litre şişe ml mililitre '
          'sürahi gece geceleri süre süresi kg kilogram salonu salona '
          'salonuna salonunda oldum iyi kötü',
      money: 'para paramı parayı lira tl dolar euro kuruş',
      lastNight: '(?:dun|bu) gece',
      intake:
          'içtim içtik içtiğim içtin içmişim içmiştim içiyorum içerim içmek '
          'içilen içme tükettim tükettik tüketmişim tüketmiştim tükettiğim '
          'tüketiyorum tüketirim tüketildi tüketim tüketimi yedim yedik '
          'yediğim yemişim yemiştim yiyorum yerim yenildi yuttum yutmuşum '
          'yuttuğum kullandım kullanmışım kullandığım'
          ' içildi içilmiş içmiş içmeyi yuttun yutuldu miydim mıydım muydum müydüm',
    ),
    'en': SearchLanguage._(
      asked: kMoneyWords['en']!,
      quiet:
          'now current currently far high low big saw see seen watched '
          'what when where which who whom whose why how much many long often '
          'did do does done doing i me my mine we us our you your it its the '
          'a an of for to in on at by from with about into and or that this '
          'these those there was were is are am be been being have has had '
          'last latest time times day date ever already yet any some all total '
          'go goes going gone went get gets got getting take takes took taken '
          'taking buy buys buying bought pay pays paying paid spend spent '
          'spending cost make made',
      months:
          'january february march april - june july august september october '
          'november december',
      monthMark: 'in|of|from|during|since',
      water: 'water drink drinking drank drunk hydration hydrated',
      sleep:
          'go_to_bed get_to_bed went_to_bed got_to_bed sleep sleeping slept asleep',
      weight:
          'kilos_have_i_gained kilos_have_i_lost pounds_have_i_gained pounds_have_i_lost kilos_did_i_lose pounds_did_i_lose kilos_did_i_gain pounds_did_i_gain weight weigh weighed weighing',
      training:
          'workout workouts work_out worked_out working_out exercise '
          'exercised exercising training trained gym i_train i_last_train',
      beside:
          'lot change changes current history record records frequency progress trend so too little less more ok okay fine since averaging s morning evening afternoon tonight average usually normally per week month year enough session '
          'sessions every each',
      units:
          'good bad hour hours minute minutes glass glasses cup cups bottle '
          'bottles liter liters litre litres ounce ounces oz ml night '
          'nights kilo kilos kg pound pounds lbs lose lost gain gained '
          'intake myself well badly',
      money: 'money dollar dollars euro euros bucks cash',
      lastNight: 'last night|yesterday night',
      intake:
          'drink drinks drinking drank drunk eat eats eating ate eaten '
          'consume consumes consumed consuming consumption swallow swallows '
          'swallowed swallowing ingest ingested ingesting',
    ),
    'de': SearchLanguage._(
      asked: kMoneyWords['de']!,
      quiet:
          'jetzt aktuell hoch weit groß gerade gesehen sehen sah '
          'was wann wo wohin woher wer wen wem wie warum welche welcher '
          'welches viel viele oft lange ich mich mir mein meine meinen meinem '
          'meiner wir uns unser unsere du es er sie der die das den dem des '
          'ein eine einen einem einer und oder mit bei beim im in ins am an '
          'auf aus von vom zu zum zur für nach über um bis seit so dass habe '
          'hab hast hat haben hatte hatten bin bist ist sind war waren gewesen '
          'wird wurde wurden werden schon noch zuletzt letzte letzten letztes '
          'letzter letztens mal tag datum insgesamt gesamt ging gehe '
          'gegangen gehen gemacht machen machte gekauft kaufen kaufte bezahlt '
          'bezahlen bezahlte gezahlt zahlen zahlte ausgegeben gekostet kostete '
          'gebracht genommen bekommen',
      months:
          'januar/jänner februar märz april mai juni juli august september '
          'oktober november dezember',
      monthMark: 'im|in|vom|seit',
      yesterday: 'gestern|gestrigen?',
      today: 'heute|heutigen?',
      beforeYesterday: 'vorgestern',
      lastWeek: '(?:letzten?|vorigen?|vergangenen?) woche',
      thisWeek: 'dieser? woche',
      lastMonth: '(?:im )?(?:letzten|vorigen|vergangenen) monat',
      thisMonth: '(?:in )?diesen?m? monat',
      water: 'wasser trinken trinke trank getrunken flüssigkeit',
      sleep: 'ins_bett schlaf schlafen schlafe schlief geschlafen',
      weight:
          'gewichtsverlauf gewichtsveränderung gewicht wiege wiegen wog gewogen abgenommen zugenommen '
          'schwer_bin schwer_war',
      training:
          'sport training trainings trainiert trainieren trainiere '
          'trainierte workout workouts fitnessstudio gym',
      beside:
          'häufig verlauf aktuell aktuelles aktuelle änderung veränderung regelmäßig schnitt wenig mehr kein keinen nicht mach mache alles zusammen gezeigt durchschnitt durchschnittlich normalerweise pro woche monat '
          'jahr genug',
      units:
          'stunde stunden minute minuten glas gläser becher tasse tassen '
          'flasche flaschen liter ml nacht nachts gut schlecht kilo kilos '
          'kg kilogramm pfund getrieben',
      money: 'geld euro euros',
      lastNight: '(?:gestern|heute|letzte|vergangene|vorige) nacht',
      intake:
          'trinken trinke trank getrunken gegessen aß esse einnehmen '
          'einnehme eingenommen einnahm nehme nahm konsumiert konsumieren '
          'konsumierte verzehrt verzehren verzehrte geschluckt schlucken '
          'schluckte',
    ),
    'es': SearchLanguage._(
      asked: kMoneyWords['es']!,
      quiet:
          'hago hacía ahora actual lejos vi ver vimos visto le les nos '
          'qué quién quiénes cuál cuáles cuándo cuánto cuánta cuántos cuántas '
          'dónde adónde cómo por para porque el la lo los las un una unos unas '
          'de del al a en con sin sobre y o u e que se me mi mis yo nos '
          'nuestro nuestra tu su sus es fue fui era son está estaba estuve '
          'estuvo ha he hemos han había hay ya vez veces última último últimas '
          'últimos día fecha total desde hasta ir iba voy fuimos salí salir '
          'salimos hice hacer hizo hicimos hecho tuve tener tuvo compré '
          'comprar compramos comprado pagué pagar pagamos pagado pago gasté '
          'gastar gastamos gastado gasto costó llevé llevar llevado tomé '
          'cogí saqué',
      months:
          'enero febrero marzo abril mayo junio julio agosto '
          'septiembre/setiembre octubre noviembre diciembre',
      monthMark: 'en|de|del|desde',
      yesterday: '(?:de |el dia de )?ayer',
      today: '(?:de )?hoy',
      beforeYesterday: '(?:de )?(?:anteayer|antier|antes de ayer)',
      lastWeek: '(?:de )?la (?:semana pasada|ultima semana)',
      thisWeek: '(?:de )?esta semana',
      lastMonth: '(?:del|el) (?:mes pasado|ultimo mes)',
      thisMonth: '(?:de )?este mes',
      water:
          'tomando_suficiente_agua tomando_agua tomando_poca_agua agua beber bebo bebí bebida bebido bebía hidratación',
      sleep: 'acosté sueño dormir duermo dormí dormido dormía durmiendo',
      weight:
          'kilos_bajé kilos_perdí kilos_subí kilos_gané kilos_he_bajado kilos_he_perdido kilos_he_subido peso pesé pesaba pesar pesado adelgacé adelgazado engordé '
          'engordado',
      training:
          'entrené entreno entrenar entrenado entrenaba entrenamiento '
          'entrenamientos ejercicio ejercicios ejercité deporte gimnasio '
          'gym',
      beside:
          'frecuencia seguido cambio cambios actual historial registro evolución sí no poco poca poquito poquita mucho mucha demasiado más menos tanto muy llevo llevaba estoy estado hace ahorita pasé promedio media normalmente semana mes año suficiente cada',
      units:
          'duró hora horas minuto minutos vaso vasos taza tazas botella '
          'botellas litro litros ml noche noches bien mal tal tiempo kilo '
          'kilos kg libras perdí perdido subí subido bajé bajado gané '
          'ganado',
      money: 'dinero plata pesos euros dólares',
      lastNight:
          'anoche|(?:la )?noche pasada|(?:la )?ultima noche|ayer (?:por|en) la noche|esta noche',
      intake:
          'beber bebo bebí bebida bebido bebía comí comimos comido comer '
          'consumí consumimos consumido consumir consumo tomado tomo tomamos '
          'tomando tragué tragado tragar ingerí ingerido ingerir'
          ' tomada tomaste ingerida',
    ),
    'fr': SearchLanguage._(
      asked: kMoneyWords['fr']!,
      quiet:
          'maintenant actuel actuelle loin vu vue vus voir vois '
          'que qui quoi quand où comment combien pourquoi quel quelle quels '
          'quelles est ce c qu l d j m n s t y a à au aux de du des le la les '
          'un une et ou en dans sur sous par pour avec sans chez je me moi mon '
          'ma mes nous notre nos tu il elle on se son sa ses suis es sommes '
          'sont était étais étaient été ai as avons ont avais avait avoir être '
          'dernière dernier dernières derniers fois jour date total déjà '
          'depuis allé allée allés aller vais va fait faite faire fis acheté '
          'achetée achetés acheter achète payé payée payer paye paie dépensé '
          'dépenser coûté coûte pris prise prendre emmené emmenée emmener',
      months:
          'janvier février mars avril mai juin juillet août septembre octobre '
          'novembre décembre',
      monthMark: "en|de|d'|au mois de|au mois d'|depuis",
      yesterday: "(?:d')?hier",
      today: "(?:d')?aujourd'hui",
      beforeYesterday: "(?:d')?avant[- ]hier",
      lastWeek: '(?:de )?la semaine (?:derniere|passee)',
      thisWeek: '(?:de )?cette semaine',
      lastMonth: '(?:du|le) mois (?:dernier|passe)',
      thisMonth: '(?:de )?ce mois(?:[- ]ci)?',
      water: 'eau boire bois bu bue buvais hydratation je_bus',
      sleep: 'couché couchée sommeil dormir dors dormi dormais',
      weight:
          'pris_combien_de_kilos perdu_combien_de_kilos kilos_ai_je_perdu kilos_ai_je_perdus kilos_ai_je_pris kilos_j_ai_perdu kilos_j_ai_perdus kilos_j_ai_pris perdu_des_kilos pris_des_kilos poids pèse pesé pesée pesais peser maigri grossi',
      training:
          'séance séances sport entraîné entraînée entraîner entraîne entraînement '
          'entraînements exercice exercices musculation muscu',
      beside:
          'tous souvent évolution changement actuel historique fréquence beaucoup trop peu beaucoup pas ça affichait affiche moyenne normalement semaine mois an assez quoi',
      units:
          'duré soir courte heure heures minute minutes temps verre verres tasse tasses '
          'bouteille bouteilles litre litres ml nuit nuits bien mal kilo '
          'kilos kg perdu perdus pris salle eu eus',
      money: 'argent euro euros dollars',
      lastNight:
          'cette nuit|(?:la )?nuit (?:derniere|passee)|hier (?:dans )?la nuit',
      intake:
          'boire bois bu bue buvais mangé mangée mange manger mangeais '
          'consommé consommée consommés consommer consomme consommais '
          'consommation avalé avalée avaler avalais ingéré ingérée ingérer',
    ),
    'it': SearchLanguage._(
      asked: kMoneyWords['it']!,
      quiet:
          'quand qual adesso ora attuale lontano visto vista visti vedere com '
          'che chi cosa cos quando quanto quanta quanti quante dove come '
          'perché quale quali è era erano sono stato stata stati state sei '
          'siamo ho hai ha abbiamo hanno avevo aveva avere essere il lo la i '
          'gli le l un uno una e o di d del dello della dell dei degli delle a '
          'ad al allo alla all ai agli alle da dal dallo dalla dall dai dagli '
          'in nel nello nella nell nei con su sul sulla per tra fra mi me mio '
          'mia miei mie io noi nostro si ci ne già ultima ultimo ultime ultimi '
          'volta volte giorno data totale andato andata andati andare vado '
          'fatto fatta fare feci comprato comprata comprati comprare pagato '
          'pagata pagare speso spesi spendere costato costa preso presa '
          'prendere portato portata portare',
      months:
          'gennaio febbraio marzo aprile maggio giugno luglio agosto '
          'settembre ottobre novembre dicembre',
      monthMark: "a|ad|in|di|da|nel mese di",
      yesterday: '(?:di )?ieri',
      today: "(?:di )?oggi",
      beforeYesterday: "(?:dell'|l')?(?:altro ieri|altroieri|avantieri)",
      lastWeek: "(?:del)?la (?:settimana scorsa|scorsa settimana)",
      thisWeek: '(?:di )?questa settimana',
      lastMonth: '(?:del|il|lo) (?:mese scorso|scorso mese)',
      thisMonth: '(?:di )?questo mese',
      water: 'bevendo acqua bere bevo bevuto bevuta bevevo idratazione',
      sleep: 'dormendo a_letto sonno dormire dormo dormito dormivo',
      weight:
          'chili_ho_perso chili_ho_persi chili_ho_preso chili_ho_presi peso pesato pesata pesavo pesare dimagrito dimagrita '
          'ingrassato ingrassata',
      training:
          'allenato allenata allenarmi alleno allenavo allenamento '
          'allenamenti palestra sport esercizio esercizi',
      beside:
          'ogni tanto spesso andamento variazione cambiamento attuale storico frequenza non troppo poco poca molto molta meno più sto media normalmente settimana mese anno abbastanza',
      units:
          'durato sera ora ore minuto minuti tempo bicchiere bicchieri tazza tazze '
          'bottiglia bottiglie litro litri ml notte notti bene male chilo '
          'chili kg perso persi preso presi',
      money: 'soldi denaro euro dollari',
      lastNight:
          'stanotte|ieri notte|(?:la )?(?:notte scorsa|scorsa notte)|questa notte',
      intake:
          'bere bevo bevuto bevuta bevevo bevendo mangiato mangiata mangiare '
          'mangio mangiavo consumato consumata consumare consumo ingerito '
          'ingerita ingerire assunto assunta assumere assumo ingoiato '
          'ingoiata',
    ),
    'pt': SearchLanguage._(
      asked: kMoneyWords['pt']!,
      quiet:
          'agora atual longe vi ver vimos visto viu lhe '
          'que quem qual quais quando quanto quanta quantos quantas onde como '
          'porque porquê por para pra o a os as um uma uns umas de do da dos '
          'das em no na nos nas ao à aos às pelo pela pelos pelas num numa com sem sobre e ou se me mim meu '
          'minha meus minhas eu nós nosso nossa ele ela seu sua é foi fui era '
          'são estava esteve estive está há já última último últimas últimos '
          'vez vezes dia data total desde até ir vou fomos fiz fazer fez '
          'fizemos feito tive ter teve tenho tinha comprei comprar comprou '
          'compramos comprado paguei pagar pagou pagamos pago gastei gastar '
          'gastou gastamos gasto custou levei levar levou tomei peguei',
      months:
          'janeiro fevereiro março abril maio junho julho agosto setembro '
          'outubro novembro dezembro',
      monthMark: 'em|de|desde|no mes de',
      yesterday: '(?:de )?ontem',
      today: '(?:de )?hoje',
      beforeYesterday: '(?:de )?(?:anteontem|antes de ontem)',
      lastWeek: '(?:da |na |a )?(?:semana passada|ultima semana)',
      thisWeek: '(?:d|n)?esta semana|(?:d|n)?essa semana',
      lastMonth: '(?:do |no |o )?(?:mes passado|ultimo mes)',
      thisMonth: '(?:d|n)?(?:este|esse) mes',
      water: 'bebendo água beber bebo bebi bebeu bebido hidratação',
      sleep: 'dormindo deitar deitei sono dormir durmo dormi dormido dormia',
      weight:
          'pesando pesagem quilos_perdi quilos_eu_perdi quilos_ganhei quilos_eu_ganhei peso pesei pesava pesar pesado emagreci emagrecido engordei '
          'engordado',
      training:
          'malhei malhar malho exercito treinei treino treinos treinar treinado treinava treinamento '
          'exercício exercícios exercitei academia ginásio musculação',
      beside:
          'frequência sempre mudança evolução atual histórico registro não tô estou pouco pouca muito muita demais faz deu mais menos média normalmente semana mês ano suficiente cada',
      units:
          'durou hora horas minuto minutos tempo copo copos xícara xícaras '
          'garrafa garrafas litro litros ml noite noites bem mal quilo '
          'quilos kg perdi perdido ganhei ganhado',
      money: 'grana dinheiro reais euros dólares',
      lastNight:
          '(?:ontem|essa|esta) (?:a |de )?noite|(?:a |na )?(?:noite passada|ultima noite)',
      intake:
          'beber bebo bebi bebeu bebido bebendo comi comemos comeu comido '
          'comer consumi consumiu consumimos consumido consumir consumo '
          'ingeri ingerido ingerir engoli engolido engolir tomado tomo '
          'tomando'
          ' tomou você',
    ),
    'pl': SearchLanguage._(
      asked: kMoneyWords['pl']!,
      quiet:
          'teraz obecnie daleko widziałem widziałam oglądałem oglądałam '
          'co kto kogo kiedy gdzie dokąd jak jaki jaka jakie który która które '
          'ile dlaczego czy i a oraz lub w we z ze na do od u o po za dla przy '
          'przez pod nad ja mnie mi mój moja moje moją my nas nasz to ten ta '
          'te tego tej się jest są był była było byłem byłam byliśmy być mam '
          'miałem miałam miał miała mieć już jeszcze ostatnio ostatni ostatnia '
          'ostatnie ostatniego raz razy dzień data razem łącznie poszedłem '
          'poszłam idę iść robiłem robiłam zrobiłem zrobiłam kupiłem kupiłam '
          'kupić kupiliśmy zapłaciłem zapłaciłam zapłacić płaciłem płaciłam '
          'wydałem wydałam kosztował kosztowała kosztowało wziąłem wzięłam '
          'zabrałem zabrałam',
      months:
          'styczeń/stycznia/styczniu luty/lutego/lutym marzec/marca/marcu '
          'kwiecień/kwietnia/kwietniu maj/maja/maju czerwiec/czerwca/czerwcu '
          'lipiec/lipca/lipcu sierpień/sierpnia/sierpniu '
          'wrzesień/września/wrześniu październik/października/październiku '
          'listopad/listopada/listopadzie grudzień/grudnia/grudniu',
      monthMark: 'w|we|z|ze|od|za',
      yesterday: '(?:z )?(?:wczoraj|wczorajsz\\w+)',
      today: '(?:z )?(?:dzisiaj|dzis|dzisiejsz\\w+)',
      beforeYesterday: '(?:z )?przedwczoraj',
      lastWeek: '(?:w |z )?(?:zeszlym|zeszlego|ubieglym|ostatnim) tygodni[ua]',
      thisWeek: '(?:w )?tym tygodniu|(?:z )?tego tygodnia',
      lastMonth: '(?:w |z )?(?:zeszlym|zeszlego|ubieglym|ostatnim) miesiac[ua]',
      thisMonth: '(?:w )?tym miesiacu|(?:z )?tego miesiaca',
      water:
          'woda wody wodę wodą pić piję piłem piłam wypiłem wypiłam wypić '
          'nawodnienie',
      sleep:
          'spało wyspałem wyspałam położyłem położyłam sen snu spać śpię spałem spałam przespałem przespałam',
      weight:
          'ważenie waga wagę wagi ważę ważyłem ważyłam ważyć schudłem schudłam '
          'przytyłem przytyłam',
      training:
          'ćwiczyłem ćwiczyłam ćwiczę ćwiczyć ćwiczenia ćwiczeń trening '
          'treningu treningi treningów trenowałem trenowałam trenuję '
          'siłownia siłowni siłownię',
      beside:
          'często częstotliwość aktualna aktualny zmiana zmiany historia ostatnim suma której nie mało dużo pokazała pokazuje średnio przeciętnie zwykle tygodniu miesiącu roku dziennie '
          'dość wystarczająco są jaki',
      units:
          'godzin godzina godziny godzinę minut minuty minutę szklanek '
          'szklanki szklankę kubków butelek butelki litr litra litry '
          'litrów ml noc nocy dobrze źle długo kilo kilogramów kilogramy '
          'kg',
      money: 'kasy kasa kasę pieniędzy pieniądze złotych złote zł euro',
      lastNight:
          '(?:zeszlej|ostatniej|minionej|tej) nocy|(?:wczoraj|dzis|dzisiaj) w nocy',
      intake:
          'pić piję piłem piłam wypiłem wypiłam wypić jeść jem jadłem jadłam '
          'zjadłem zjadłam zjeść spożyłem spożyłam spożyć spożywałem '
          'spożywałam spożywam spożycie brałem brałam biorę brać połknąłem '
          'połknęłam łyknąłem łyknęłam zażyłem zażyłam zażywałem zażywałam '
          'zażywam zażyć'
          ' wzięty brany przyjąłem przyjęłam zażyty zażyta',
    ),
    'id': SearchLanguage._(
      asked: kMoneyWords['id']!,
      quiet:
          'sekarang jauh lihat melihat nonton menonton '
          'apa apakah siapa kapan dimana mana kemana berapa bagaimana kenapa '
          'mengapa saya aku ku kami kita kamu ini itu yang di ke dari dan atau '
          'dengan untuk pada oleh dalam ada adalah sudah belum pernah akan '
          'telah lagi terakhir kali hari tanggal total banyak pergi beli '
          'membeli dibeli bayar membayar dibayar dibayarkan ambil mengambil '
          'bawa membawa dibawa buat membuat melakukan dilakukan habis '
          'menghabiskan',
      months:
          'januari februari maret april mei juni juli agustus september '
          'oktober november/nopember desember',
      monthMark: 'pada bulan|di bulan|bulan|pada|di',
      yesterday: '(?:hari )?kemarin',
      today: 'hari ini',
      beforeYesterday: 'kemarin (?:lusa|dulu)',
      lastWeek: 'minggu (?:lalu|kemarin)',
      thisWeek: 'minggu ini',
      lastMonth: 'bulan (?:lalu|kemarin)',
      thisMonth: 'bulan ini',
      water: 'minumnya air minum meminum diminum kuminum hidrasi',
      sleep: 'tidur tidurku tertidur ketiduran',
      weight:
          'naik_berapa_kilo turun_berapa_kilo bb nimbang berat beratku timbang timbangan menimbang ditimbang',
      training:
          'olahraganya latihannya olahraga berolahraga latihan berlatih gym fitnes fitness '
          'workout',
      beside:
          'seberapa sering perubahan riwayat catatan terkini udah belum gak ga nggak enggak ya sih kurang sering lebih rata cukup minggu bulan tahun setiap per',
      units:
          'nyenyak durasi jam menit lama gelas cangkir botol liter ml putih malam kilo '
          'kg kilogram turun naik badan badanku',
      money: 'duitku uangku uang duit rupiah',
      lastNight: '(?:tadi malam|semalam|malam tadi|kemarin malam)',
      intake:
          'minum meminum diminum kuminum minumnya makan memakan dimakan '
          'kumakan konsumsi mengonsumsi mengkonsumsi dikonsumsi kukonsumsi '
          'telan menelan ditelan kutelan'
          ' sudahkah udah',
    ),
    'ar': SearchLanguage._(
      asked: kMoneyWords['ar']!,
      quiet:
          'بكم قديش أديش اللي الآن حاليا شاهدت شاهدنا شاهدته رأيت '
          'ما ماذا من متى أين كيف كم لماذا هل أي أية إلى على في عن مع قبل بعد '
          'منذ حتى و أو ثم أن إن التي الذي هذا هذه ذلك تلك أنا لي لدي عندي كان '
          'كانت كنت يكون تم قد لقد آخر أخر الأخيرة الأخير مرة مرات يوم تاريخ '
          'مجموع كله ذهبت أذهب ذهبنا فعلت عملت اشتريت اشتري اشترينا شراء دفعت '
          'دفعنا أدفع دفع أنفقت صرفت كلف كلفني أخذت أخذنا',
      months:
          'يناير فبراير مارس أبريل/إبريل مايو يونيو يوليو أغسطس سبتمبر أكتوبر '
          'نوفمبر ديسمبر',
      monthMark: 'في شهر|شهر|في|من',
      yesterday: '(?:يوم )?ا?مبارح|(?:يوم |ب)?(?:امس|البارحه)',
      today: '(?:هذا )?اليوم',
      beforeYesterday: '(?:يوم )?(?:اول امس|قبل امس)',
      lastWeek: '(?:في )?الاسبوع (?:الماضي|الفايت)',
      thisWeek: 'هالاسبوع|(?:في )?هذا الاسبوع',
      lastMonth: '(?:في )?الشهر (?:الماضي|الفايت)',
      thisMonth: 'هالشهر|(?:في )?هذا الشهر',
      water: 'موية المي مي بشرب ماء الماء مياه شربت شربنا أشرب شرب ترطيب',
      sleep: 'نمت نمنا أنام نوم نومي النوم',
      weight: 'كيلو_زدت كيلو_نقصت كيلو_خسرت نحفت سمنت وزن وزني الوزن وزنت',
      training:
          'أتمرن لعبت_رياضة تمرنت تمرين تمارين التمرين التمارين تدربت أتدرب تدريب التدريب '
          'رياضة الرياضة رياضي الرياضي النادي الجيم',
      beside:
          'كمية جيدا كثيرا كل الحالي تغير تغيرات سجل سجلات غالبا منيح كتير كثير قليل كفاية معدل مجموع مدة سجلته ما عدد المتوسط متوسط كافيا يوميا أسبوع شهر ماذا هو',
      units:
          'طلع نزل زدت ساعة ساعات دقيقة دقائق كوب كوبا أكواب كأس كأسا كؤوس قارورة '
          'زجاجة لتر لترا مل ليلة الليلة ليل كيلو كيلوغرام كجم نقص زاد '
          'قست مارست',
      money: 'فلوس فلوسي المال مال مبلغ المبلغ ريال درهم جنيه دينار دولار',
      lastNight: '(?:في )?(?:الليله الماضيه|ليله امس|ليله البارحه|امس ليلا)',
      intake:
          'شربت شربنا أشرب شرب بشرب تناولت تناولنا أتناول تناول أكلت أكلنا '
          'آكل أكل استهلكت استهلكنا أستهلك استهلاك بلعت ابتلعت'
          ' تناولته تناولتها شربته شربتها أكلته أكلتها بلعته استهلكته',
    ),
    'hi': SearchLanguage._(
      asked: kMoneyWords['hi']!,
      quiet:
          'अब अभी कौनसी कौनसा सी सा देखा देखी देखे '
          'क्या कब कहाँ कहां कौन किस किसे किसने कैसे कितना कितनी कितने क्यों '
          'मैं मैंने मुझे मेरा मेरी मेरे हम हमने हमारा यह वह ये वे इस उस का '
          'की के को से में पर ने तक और या भी ही तो है हैं था थी थे हूँ हुआ '
          'हुई हुए हो आखिरी पिछली पिछला बार दिन तारीख कुल साथ पास लिए गया '
          'गयी गई गए जाना किया की किए करना दिया दी दिए देना लिया ली लिये लेना '
          'खरीदा खरीदी खरीदे खरीदना भरा भुगतान खर्च चुकाया',
      months:
          'जनवरी फरवरी मार्च अप्रैल मई जून जुलाई अगस्त सितंबर/सितम्बर '
          'अक्टूबर/अक्तूबर नवंबर/नवम्बर दिसंबर/दिसम्बर',
      yesterday: 'कल',
      today: 'आज',
      beforeYesterday: 'परसों',
      lastWeek: 'पिछले (?:हफ्ते|सप्ताह)',
      thisWeek: 'इस (?:हफ्ते|सप्ताह)',
      lastMonth: 'पिछले (?:महीने|माह)',
      thisMonth: 'इस (?:महीने|माह)',
      water: 'पानी पिया पिए पी पीना पीता पीती',
      sleep: 'नींद सोया सोई सोए सोता सोती',
      weight: 'तौलने तौल वजन वेट',
      training: 'कसरत व्यायाम एक्सरसाइज वर्कआउट जिम',
      beside:
          'कैसी कैसा रही रहा करता करती बदलाव रिकॉर्ड अक्सर गया जा आई पूरी नहीं कर अब औसत औसतन रोज हर हफ्ते महीने काफी',
      units:
          'घंटे घंटा घंटों मिनट गिलास ग्लास बोतल लीटर कप देर रात रातों '
          'अच्छे अच्छी किलो किलोग्राम कम ज्यादा घटा बढ़ा नापा',
      money: 'पैसे पैसा रुपये रुपए रूपये',
      lastNight: 'कल रात|पिछली रात|बीती रात',
      intake:
          'पिया पिए पी पीना पीता पीती खाया खाई खाए खायी खाता खाती सेवन निगला '
          'निगली निगले'
          ' खा',
    ),
    'ko': SearchLanguage._(
      asked: kMoneyWords['ko']!,
      quiet:
          '지금 현재 무슨 어떤 게 언제야 본 봤지 봤나 봤어 봤다 줬지 줬나 줬어 어디였지 '
          '무엇 무엇을 뭐 뭘 뭐를 언제 언제였지 어디 어디서 어디에 누구 누구와 '
          '왜 어떻게 얼마 얼마나 얼마를 몇 몇번 번 나 나는 내 내가 저 저는 제 '
          '제가 우리 그 이 것 거 마지막 마지막으로 최근 최근에 지난번 날 날짜 '
          '총 모두 갔지 갔나 갔어 갔더라 간 갔다 했지 했나 했어 했더라 했다 한 '
          '하다 샀지 샀나 샀어 샀더라 산 샀다 냈지 냈나 냈어 냈더라 낸 냈다 '
          '썼지 썼나 썼어 쓴 썼다 있었지 있나 있어 였지 데려갔나 데려갔지',
      yesterday: '어제',
      today: '오늘',
      beforeYesterday: '그저께|그제|엊그제',
      lastWeek: '지난 ?주',
      thisWeek: '이번 ?주',
      lastMonth: '지난 ?달',
      thisMonth: '이번 ?달',
      dayEnding: '에는|에도|에|엔|은|는|의|도|부터|까지|이',
      water: '물 물을 물에 물은 물도 물이 마셨 마신 마시 마셔 수분',
      sleep: '누웠 잤어 잤나 잤니 잤지 잤는 잤습 자 잠 잠을 잠은 수면',
      weight: '키로 살_빠졌어 살_빠졌나 살_쪘어 살_쪘나 몸무게 체중 킬로',
      training: '운동 헬스 헬스장 트레이닝',
      beside:
          '자주 섭취량 어땠 변화 기록 언제지 때 시에 너무 많이 조금 안 못 지 며칠 됐어 부족 시간을 시간이 하루에 하루 평균 보통 충분히 정도 매일 어디에 돼 되나 얼마야 얼마지 이야 얼마 얼마나',
      units: '시간 분 분을 잔 컵 병 리터 밤 밤에 잘 푹 kg kg이야 빠졌어 빠졌지 쪘어 쪘지 잰 쟀어 쟀지',
      money: '돈 돈을 돈은 원 만원',
      apart: '운동화 운동회 운동장 수면제 체중계 수분크림',
      lastNight: '어젯밤|지난 ?밤|간밤|어제 ?밤',
      intake:
          '마셨 마신 마셔 마시 먹었 먹은 먹을 먹는 먹였 섭취 복용 삼켰 드셨'
          ' 적',
    ),
    'ja': SearchLanguage._(
      asked: kMoneyWords['ja']!,
      unspaced: true,
      quiet:
          '何時間 今 現在 見 観 '
          '最後 最近 前回 今回 何回 何時 何日 何 誰 時 日 月 回 私 僕 俺 合計 '
          '全部 金額 行 買 払 支払 使 連 取 '
          // Written in kana, where they stand between other words.
          'どれくらい どのくらい どれぐらい どのぐらい どれだけ '
          'いつ いくら どこ だれ どれ どの どう なに なん なぜ いくつ から まで '
          'より について です でした だった だっけ ました ます ですか した '
          'して する しました は が を に で と の も へ や か ね よ わ',
      yesterday: '昨日|きのう',
      today: '今日|きょう',
      beforeYesterday: '一昨日|おととい',
      lastWeek: '先週',
      thisWeek: '今週',
      lastMonth: '先月',
      thisMonth: '今月',
      water: '水 飲 水分',
      sleep: '寝不足 寝 眠 睡眠 睡眠時間',
      weight: '体重 痩 太',
      training: '運動 筋 トレ トレーニング ワークアウト ジム 鍛',
      beside: '頻度 記録 最新 変化 足 前 ぐっすり 推移 ちゃんと はよく サボ 最近 平均 毎日 教 一日 十分',
      units: '杯 リットル ミリリットル ml コップ 分 分間 時間 夜 晩 毎晩 キロ キログラム kg 摂 測 量 よく',
      money: '円 金 お金',
      lastNight: '昨夜|昨晩|ゆうべ|夕べ',
      intake: '飲 呑 食 食べ 摂 摂取 服用',
      intakeBehind: '飲|呑|(?<![和洋夕朝昼定軽夜間外給主副飲])食べ?|摂取?|服用',
    ),
    'zh': SearchLanguage._(
      asked: kMoneyWords['zh']!,
      unspaced: true,
      quiet:
          '几天 是不是 现在 目前 看了 看过 '
          '多长时间 多久 几个小时 几个 几 '
          '什么时候 什么 时候 哪一天 哪天 哪里 哪儿 哪个 哪 谁 怎么 为什么 多少钱 '
          '多少 几次 几 上一次 上次 最后一次 最近 最后 一次 我们 我的 我 你 他 她 '
          '它 这 那 的 了 吗 呢 吧 啊 过 着 地 得 是 在 有 没有 没 和 跟 与 给 '
          '把 被 从 到 为 对 用 也 都 就 还 又 去 去了 来 买 付 付了 花 花了 '
          '交 交了 做 做了 带 总共 一共',
      yesterday: '昨天|昨日',
      today: '今天|今日',
      beforeYesterday: '前天',
      lastWeek: '上(?:个)?(?:星期|周|礼拜)',
      thisWeek: '(?:这个?|本)(?:星期|周|礼拜)',
      lastMonth: '上(?:个)?月',
      thisMonth: '(?:这个|本)月',
      water: '水 喝 喝水 饮水 飲水 补水',
      sleep: '上床 睡 睡觉 睡覺 睡眠',
      weight: '称是多少 上秤 体重 體重 重 瘦 胖 多重 称重',
      training: '练 运动 锻炼 健身 健身房 训练 運動 鍛煉 訓練',
      beside: '记录 当前 变化 经常 频率 多 情况 太少 太多 太 少 好不好 不好 没 总 第 个小时 平均 每天 够 怎么样 个',
      units: '杯 升 瓶 毫升 小时 小時 分钟 分鐘 时间 時間 晚上 夜里 好 得 样 公斤 斤 千克 称',
      money: '钱 块钱 块 元',
      lastNight: '昨晚|昨夜|昨天晚上|昨天夜里',
      intake:
          '喝 吃 服用 摄入 摄取 食用 消耗 吞 吞服 攝入 攝取'
          ' 已经 已經 嗎',
      intakeBefore:
          '(?:我|今天|昨天)?(?:已经|已經)?'
          '(?:喝|吃|服用|摄入|摄取|食用|攝入|攝取|服(?=过?药|過?藥))[过過]?',
      intakeBehind:
          '(?:已经|已經|有)?'
          '(?:(?<![小好零])吃|喝|服用|摄入|摄取|攝入|攝取|(?<=[药藥])服)[过過]?'
          '|(?<![所没拥只还])有',
    ),
  };
}
