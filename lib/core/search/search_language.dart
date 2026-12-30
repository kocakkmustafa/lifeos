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

class SearchLanguage {
  SearchLanguage._({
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
    this.dayEnding = '',
    this.unspaced = false,
  }) : quiet = _words(quiet),
       water = _words(water),
       sleep = _words(sleep),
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
      if (w.isNotEmpty) plainLetters(w),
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

  /// What a person says of water and of sleep besides the name the screens
  /// show: the forms of the verb ("drank", "slept") and the other noun.
  /// Folded with [plainLetters]; in Japanese the stems a question leaves.
  final Set<String> water;
  final Set<String> sleep;

  /// The stored metrics that [term], a word of a question, is said of.
  List<String> measuresOf(String term) => [
    if (_among(water, term)) ...['water', 'water_ml'],
    if (_among(sleep, term)) ...['sleep', 'sleep_hours'],
  ];

  /// Korean writes its many endings onto the verb: the first two syllables
  /// say which one it is.
  static bool _among(Set<String> words, String term) =>
      words.contains(term) ||
      (term.length > 2 &&
          isHangul(term.runes.first) &&
          words.any((w) => w.length > 1 && term.startsWith(w)));

  /// Written without spaces (Chinese, Japanese).
  final bool unspaced;

  /// What is known of the language of [tag] (`pt_BR`, `zh-Hans`, `tr`); null
  /// for a language the app does not speak.
  static SearchLanguage? of(String? tag) =>
      tag == null ? null : _all[tag.split(RegExp('[-_]')).first.toLowerCase()];

  static final Map<String, SearchLanguage> _all = {
    'tr': SearchLanguage._(
      quiet:
          'şimdi nasıl uzun uzak gördüm gördük izledim izledik izlediğim gördüğüm '
          'ne neler neyi nedir neden niye niçin nasıl nasıldı zaman zamandı '
          'kaç kaça kaçta kadar hangi hangisi nerede nereye nereden kim kimi '
          'kiminle mı mi mu mü mıyım miyim mısın misin mıydı miydi muydu müydü '
          'bir ve ile için bu şu o da de ki ben benim bana beni bende biz bizim '
          'ya gibi olan oldu olmuş var yok vardı yoktu en son sonra önce daha '
          'çok az her hiç toplam gün gününde günü tarih tarihte defa kez kere '
          'gittim gittik gittiğim gitmiştim gidiyorum gitmek yaptım yaptık '
          'yaptığım yapmıştım yapıldı ettim ettik ettiğim etmiştim edildi '
          'aldım aldık aldığım almıştım alındı verdim verdik verdiğim '
          'vermiştim ödedim ödedik ödediğim ödemiştim ödeme götürdüm götürdük '
          'getirdim harcadım harcadık harcamışım',
      months:
          'ocak şubat mart nisan mayıs haziran temmuz ağustos eylül ekim '
          'kasım aralık',
      water: 'içtim içtik içtiğim içmişim içmiştim içiyorum içmek içilen içme',
      sleep:
          'uyudum uyuduk uyuduğum uyumuşum uyumuştum uyuyorum uyumak uykum uykuda',
    ),
    'en': SearchLanguage._(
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
      water: 'drink drinking drank drunk hydration hydrated',
      sleep: 'sleep sleeping slept asleep',
    ),
    'de': SearchLanguage._(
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
      water: 'trinken trinke trank getrunken flüssigkeit',
      sleep: 'schlafen schlafe schlief geschlafen',
    ),
    'es': SearchLanguage._(
      quiet:
          'ahora actual lejos vi ver vimos visto le les nos '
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
      water: 'beber bebo bebí bebida bebido hidratación',
      sleep: 'dormir duermo dormí dormido durmiendo',
    ),
    'fr': SearchLanguage._(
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
      water: 'boire bu buvais hydratation',
      sleep: 'dormir dors dormi dormais',
    ),
    'it': SearchLanguage._(
      quiet:
          'adesso ora attuale lontano visto vista visti vedere com '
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
      water: 'bere bevo bevuto bevevo idratazione',
      sleep: 'dormire dormo dormito dormivo',
    ),
    'pt': SearchLanguage._(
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
      water: 'beber bebo bebi bebido hidratação',
      sleep: 'dormir durmo dormi dormido',
    ),
    'pl': SearchLanguage._(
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
      water: 'pić piję piłem piłam wypiłem wypiłam wypić nawodnienie',
      sleep: 'spać śpię spałem spałam przespałem przespałam',
    ),
    'id': SearchLanguage._(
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
      water: 'minum meminum diminum hidrasi',
      sleep: 'tidur tertidur ketiduran',
    ),
    'ar': SearchLanguage._(
      quiet:
          'الآن حاليا شاهدت شاهدنا شاهدته رأيت '
          'ما ماذا من متى أين كيف كم لماذا هل أي أية إلى على في عن مع قبل بعد '
          'منذ حتى و أو ثم أن إن التي الذي هذا هذه ذلك تلك أنا لي لدي عندي كان '
          'كانت كنت يكون تم قد لقد آخر أخر الأخيرة الأخير مرة مرات يوم تاريخ '
          'مجموع كله ذهبت أذهب ذهبنا فعلت عملت اشتريت اشتري اشترينا شراء دفعت '
          'دفعنا أدفع دفع أنفقت صرفت كلف كلفني أخذت أخذنا',
      months:
          'يناير فبراير مارس أبريل/إبريل مايو يونيو يوليو أغسطس سبتمبر أكتوبر '
          'نوفمبر ديسمبر',
      monthMark: 'في شهر|شهر|في|من',
      yesterday: '(?:يوم |ب)?(?:امس|البارحه)',
      today: '(?:هذا )?اليوم',
      beforeYesterday: '(?:يوم )?(?:اول امس|قبل امس)',
      lastWeek: '(?:في )?الاسبوع (?:الماضي|الفايت)',
      thisWeek: '(?:في )?هذا الاسبوع',
      lastMonth: '(?:في )?الشهر (?:الماضي|الفايت)',
      thisMonth: '(?:في )?هذا الشهر',
      water: 'شربت شربنا أشرب شرب ترطيب',
      sleep: 'نمت نمنا أنام نوم',
    ),
    'hi': SearchLanguage._(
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
      water: 'पिया पिए पीना पीता पीती',
      sleep: 'सोया सोई सोता सोती',
    ),
    'ko': SearchLanguage._(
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
      water: '마셨 마신 마시 마셔 수분',
      sleep: '잤어 잤나 잤니 잤지 잤는 잤습 수면',
    ),
    'ja': SearchLanguage._(
      unspaced: true,
      quiet:
          '何時間 今 現在 見 観 '
          '最後 最近 前回 今回 何回 何時 何日 何 誰 時 日 月 回 私 僕 俺 合計 '
          '全部 金額 行 買 払 支払 使 連 取 '
          // Written in kana, where they stand between other words.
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
      water: '飲 水分',
      sleep: '寝 眠 睡眠',
    ),
    'zh': SearchLanguage._(
      unspaced: true,
      quiet:
          '现在 目前 看了 看过 '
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
      water: '喝 喝水 饮水 飲水 补水',
      sleep: '睡 睡觉 睡覺 睡眠',
    ),
  };
}
