/// A subscription told in the quick entry ("Netflix aboneliğim aylık 229 TL",
/// "gym membership, $40 a month, paid"): its name, sum, currency and rhythm,
/// in the 14 languages of the app.
///
/// The sentence is read whole or not at all. What is left of it without the
/// sum, one named period, the word "subscription", the day of the month and
/// closed lists of small words must be the name in one piece. The name is a
/// well-known service, or up to three words right beside the word
/// "subscription". Everything else (no currency, no period, two sums, a price
/// that somebody quotes, a wish, a refusal, another person's) gives null and
/// stays what it was: an expense or a question. Nothing is written from here;
/// the person confirms the card first. No native speaker read the words.
library;

import 'package:lifeos/domain/compute/quick_capture_claim.dart';
import 'package:lifeos/domain/compute/quick_capture_in_words.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_spelled.dart';
import 'package:lifeos/domain/text/circumflex_mark.dart';

/// What the sentence says; [period] is a period of the subscriptions table,
/// [day] the day of the month on which it is charged.
typedef CaptureSubscription = ({
  String name,
  double amount,
  String currency,
  String period,
  int? day,
});

const _b = r'(?<![\p{L}\p{M}\d])';
const _e = r'(?![\p{L}\p{M}])';
RegExp _re(String s) => RegExp('$_b(?:$s)$_e', unicode: true);
RegExp _glued(String s) => RegExp(s, unicode: true);

// Folded as captureFold does it: ı is i, ü is u, ö is o, ğ is g, ş is s, ç is c,
// â î û are a i u; é, á, ã, ê, ł, ś stay.
final _periods = <String, List<RegExp>>{
  'monthly': [
    _re(
      'aylik|aylig[iı]|ayda|her ay(?:in)?|'
      r'monthly|(?:once )?(?:a|per|each|every) month|for the month|'
      'monatlich(?:e|er|es|en)?|im monat|pro monat|jeden monat|'
      'mensuel(?:le)?s?|mensuellement|par mois|(?:de )?chaque mois|tous les mois|'
      'mensual(?:es|mente)?|al mes|por mes|(?:de )?cada mes|todos los meses|'
      'mensile|mensili|mensilmente|al mese|(?:di )?ogni mese|'
      'mensal|mensais|mensalmente|por mês|ao mês|(?:de )?(?:todo|cada) mês|'
      'todos os meses|'
      r'miesięczn\p{L}*|na miesiąc|(?:co|każdego) miesiąca?|za miesiąc|'
      '(?:per|se|tiap|setiap) ?bulan(?:nya)?|bulanan|'
      'हर महीने|हर माह|प्रति माह|प्रति महीना|महीने (?:का|के|की|में|पर)|(?:एक )?महीना|मासिक|'
      'شهريا|شهرياً|شهريًا|كل شهر|في الشهر|بالشهر|(?:ال)?شهري[ةه]?',
    ),
    _glued(
      r'/\s?(?:ay|mo|month|monat|mois|mes|mese|mês|mies|miesiąc|bln|bulan)(?!\p{L})|'
      '月額|毎月|月々|月会費|(?:1|一|ひと)[かヶケ]?月(?:に)?|매달|매월|달마다|월정액|한 달에|월(?= ?¤)|'
      '每个月|每個月|每月|包月|月费|月費|一个月|一個月|按月',
    ),
  ],
  'yearly': [
    _re(
      'yillik|yillig[iı]|yilda(?: bir)?|her yil|senelik|'
      r'yearly|annual(?:ly)?|(?:once )?(?:a|per|each|every) year|'
      'j[aä]hrlich(?:e|er|es|en)?|im jahr|pro jahr|jedes jahr|'
      'annuel(?:le)?s?|par an|l\'année|(?:de )?chaque année|tous les ans|'
      'anual(?:es|mente)?|al año|por año|cada año|'
      "annuale|annuali|annualmente|all'anno|(?:di )?ogni anno|"
      'anuais|por ano|ao ano|todo ano|todos os anos|'
      r'roczn\p{L}*|na rok|co rok(?:u)?|'
      '(?:per|se|tiap|setiap) ?tahun(?:nya)?|tahunan|'
      'सालाना|हर साल|प्रति वर्ष|साल (?:का|के|की|में)|वार्षिक|'
      'سنويا|سنوياً|سنويًا|كل سنة|في السنة|بالسنة|(?:ال)?سنوي[ةه]?',
    ),
    _glued(
      r'/\s?(?:yil|yr|year|jahr|an|año|anno|ano|rok|thn|tahun)(?!\p{L})|'
      '年額|毎年|年会費|매년|해마다|연간|1년에|일 년에|每年|包年|年费|年費|一年|按年',
    ),
  ],
  'weekly': [
    _re(
      'haftalik|haftada|her hafta|weekly|(?:once )?(?:a|per|each|every) week|'
      'wochentlich(?:e|er|es|en)?|pro woche|jede woche|in der woche|'
      'hebdomadaire|par semaine|chaque semaine|toutes les semaines|'
      'semanal(?:es|mente)?|a la semana|por semana|cada semana|'
      'settimanale|a settimana|alla settimana|ogni settimana|'
      'semanais|toda semana|'
      r'tygodniow\p{L}*|na tydzień|co tydzień|'
      '(?:per|se|tiap|setiap) ?minggu(?:nya)?|mingguan|'
      'हर हफ्ते|हर सप्ताह|प्रति सप्ताह|साप्ताहिक|'
      'أسبوعيا|أسبوعياً|أسبوعيًا|كل أسبوع|في الأسبوع|بالأسبوع',
    ),
    _glued(r'/\s?(?:hafta|wk|week|woche)(?!\p{L})|毎週|매주|每周|每週|每星期'),
  ],
};

/// "Subscription" or "membership". A plan, a fee or a sticker of that name is
/// none.
final _sub = _glued(
  '(?<![\\p{L}\\p{M}\\d])(?:'
  r'abonelik(?!siz)\p{L}*|abonelig\p{L}*|uyelik(?!siz)\p{L}*|uyelig\p{L}*|'
  'subscription|membership|abo|abonnement|mitgliedschaft|'
  'adhésion|suscripción|subscripción|membresía|abbonamento|'
  r'assinatura|subscrição|subskrypcj\p{L}*|abonament\p{L}*|karnet|'
  'langganan(?:ku|nya)?|keanggotaan(?:ku)?|'
  'सब्सक्रिप्शन|सदस्यता|मेंबरशिप|'
  r'(?:ال)?اشتراك\p{L}*|(?:ال)?عضوي[ةه]\p{L}*|عضويتي'
  ')(?![\\p{L}\\p{M}])|'
  'サブスク(?:リプション)?|定期購読|メンバーシップ|구독료?|멤버십|정기결제|회원권|订阅|訂閱|会员|會員|会員',
);

/// It is the person's own: then a price told with "costs" is no quote.
final _mine = _glued(
  r'(?<!\p{L})(?:my|our|mein|meine|unser|unsere|mon|ma|notre|mi|nuestr[ao]|'
  r'mio|mia|nostr[ao]|meu|minha|nosso|nossa|mój|moja|moje|nasz\p{L}?|मेरा|मेरी|'
  r'हमारा|हमारी|benim|bizim|saya|aku)(?!\p{L})|'
  r'(?<=\p{L})(?:ligim|ligimiz|ganku)(?!\p{L})|اشتراكي|عضويتي|私の|내 |제 |我的',
);
final _costs = _re(
  "c'est|"
  'costs?|is|are|kostet|ist|coûte|coute|est|cuesta|es|costa|[eèé]|kosztuje|'
  'wynosi|harganya|biayanya|है|تكلفة',
);

/// "A gym membership is $45 a month": a price, unless a service is named.
final _one = _re('an?|eine?|einen|une?|una|uma|bir|एक');

final _small = _re(
  // Turkish
  'icin|oduyor(?:um|uz)|ode(?:di[mk]|ndi|mem)|veriyo(?:rum|ruz)|tutuyor|tek cekim|benim|bizim|'
  'bugun|dun|yine|gene|de|da|cekil(?:di|iyor)|cek(?:ti|iyor|tiler|iyorlar)|'
  'kesil(?:di|iyor)|kes(?:ti|mis|iyor)|gidiyor|gitti|yenilen(?:di|iyor)|'
  'kart(?:tan|imdan)|hesab(?:im)?dan|ucret[iı]|odemesi|'
  // English
  "my|our|i|we|pay|paying|paid|pays|for|at|to|of|on|in|the|it's|it|its|just|"
  'today|yesterday|again|charged|billed|renew(?:ed|s)|went|out|through|took|gets|got|'
  'me|us|have|and|auto|'
  'takes|off|comes|running|renewing|'
  // German
  'mich|mir|uns|bucht|ab|verl[aä]ngert|sich|l[aä]uft|hab|olarak|ce|l|مساحة|'
  'mein|meine|meinen|unser|unsere|ich|wir|zahle|zahlen|bezahle|bezahlen|habe|'
  'fur|das|die|der|den|bei|von|zum|abgebucht|wird|wurde|werden|heute|gestern|'
  'jeweils|immer|nur|'
  // French
  'mon|ma|notre|je|on|nous|paie|paye|payons|pour|à|a|chez|du|des|le|la|les|'
  "prélevé|prélevés|débité|débités|aujourd'hui|hier|suis|abonnée?|sont|renouvelle|prélève|me|coûte|"
  // Spanish, Portuguese, Italian
  'mi|nuestro|nuestra|pago|pagamos|por|para|del|el|al|en|se|me|cobran|cobraron|'
  'cobró|cobra|hoy|ayer|renueva|renovó|tengo|cuesta|tenho|ho|scala|'
  'meu|minha|nossa|nosso|o|os|as|do|dos|no|na|nos|em|pra|hoje|ontem|cobrad[ao]|'
  'debitad[ao]|renova|renovou|'
  'mio|mia|nostro|nostra|il|lo|per|di|dello|della|dell|paghiamo|oggi|ieri|'
  'addebitat[oi]|si|rinnova|rinnovato|'
  // Polish
  'mój|moja|moje|nasz|nasza|za|płacę|płacimy|do|w|dziś|dzisiaj|wczoraj|pobrano|'
  'pobrali|odnowił[ao]?|się|mam|odnawia|ściąga|pobiera|mi|chodzę|'
  // Indonesian
  'saya|aku|kami|bayar|untuk|buat|ke|di|hari ini|kemarin|dipotong|kepotong|'
  'berlangganan|diperpanjang|diperpanjang|'
  // Hindi, Arabic
  'मेरा|मेरी|मेरे|हमारा|हमारी|का|की|के|लिए|में|पर|मैं|देता|देती|भरता|भरती|हूँ|हूं|कटते|'
  'कटता|कट|गए|गया|आज|कल|हैं|रिन्यू|होता|होती|चालू|'
  'ب|في|على|أدفع|ادفع|ندفع|ل|هو|هي|بقيمة|قيمة|بسعر|دفعت|تم|خصم|اليوم|أمس|من|يتجدد|عندي|لي|بـ',
);
final _smallJa = _glued(
  'を|の|に|は|が|で|へ|と|も|代|料金|利用料|払って(?:い)?(?:る|ます)|払った|払いました|'
  '支払って(?:い)?(?:る|ます)|支払い|契約(?:中|して(?:い)?(?:る|ます))?|'
  '引き落とし|引き落とされた|更新(?:された|しました|した)?|今日|昨日|です|だ|私',
);
final _smallKo = _glued(
  r'(?<=[\p{L}\d+#])(?:을|를|은|는|이|가|에|의)(?![\p{L}])|(?<![\p{L}])(?:내|제|나는|저는|'
  r'내고 있어요?|내는 중|나가요?|빠져나가요?|빠져나감|쓰고 있음|쓰는 중|자동결제|내고 있습니다|내요|냈어요?|나갔어요?|빠져나갔어요?|결제(?:돼|됐어|됐다|했어|해)?요?|'
  r'이용료|이용권|요금|오늘|어제|씩|자동이체|갱신(?:됐어|됨)?)(?![\p{L}])|이용료|요금',
);
final _smallZh = _glued(
  '我的|我|的|是|付了|付|交了|交|花了|花|要|续费了?|續費了?|扣了|扣|自动|自動|今天|昨天|了|费|費|给|给了',
);

// Letters of the scripts that put spaces between words: "Spotifyに" ends the
// name at the kana.
const _spaced = r'\p{Script=Latin}\p{Script=Arabic}\p{Script=Devanagari}';

/// Services that are paid for again and again.
final _service = _glued(
  '(?<![$_spaced\\p{M}\\d])(?:'
  'netflix|spotify|icloud|youtube|yt|disney|amazon prime|prime|hbo|max|hulu|'
  'chatgpt|openai|claude|gemini|copilot|midjourney|perplexity|'
  'adobe|photoshop|lightroom|canva|figma|notion|evernote|dropbox|onedrive|'
  'google one|google|microsoft|office|apple|audible|kindle|storytel|scribd|'
  'deezer|tidal|soundcloud|anghami|boomplay|gaana|jiosaavn|'
  'playstation|ps|xbox|nintendo|steam|geforce now|ea play|discord|twitch|'
  'patreon|substack|medium|nyt|nytimes|linkedin|tinder|bumble|strava|'
  'headspace|calm|duolingo|babbel|nordvpn|expressvpn|protonvpn|1password|'
  'paramount|peacock|dazn|crunchyroll|mubi|exxen|blutv|gain|tod|bein|puhutv|'
  'tabii|fizy|digiturk|canal|molotov|salto|sky|now|raiplay|timvision|globoplay|'
  'telecine|movistar|filmin|legimi|empik go|player|vidio|wetv|viu|iqiyi|'
  'hotstar|jiohotstar|zee5|sonyliv|shahid|osn|watchit|'
  'नेटफ्लिक्स|स्पॉटिफाई|स्पॉटिफ़ाई|यूट्यूब|हॉटस्टार|अमेज़न प्राइम|'
  'نتفليكس|نتفلكس|سبوتيفاي|يوتيوب|شاهد|انغامي|أنغامي'
  ')(?![$_spaced\\p{M}])|'
  'u-next|ネットフリックス|ネトフリ|スポティファイ|アマプラ|アマゾンプライム|ユーチューブ|ディズニープラス|'
  '넷플릭스|유튜브|스포티파이|멜론|네이버플러스|쿠팡|왓챠|웨이브|티빙|디즈니플러스|'
  '网飞|奈飞|爱奇艺|愛奇藝|腾讯视频|騰訊視頻|优酷|優酷|哔哩哔哩|网易云音乐|qq音乐',
);

/// What may follow a service and belongs to its name.
final _ofService = _re(
  r'premium|plus|family|familie|famille|familiar|familiale|pro|duo|student|'
  'basic|standard|one|music|tv|video|unlimited|gold|ultimate|pass|game|games|'
  'store|lite|storage|speicher|depolama|स्टोरेज|drive|cloud|creative|365|vpn|go|ai|aile|bireysel|'
  r'sports?|4k|hd|प्रीमियम|म्यूज़िक|بريميوم|بلس|عائلي',
);
final _ofServiceCjk = _glued(
  'プレミアム|ファミリー|ミュージック|프리미엄|패밀리|뮤직|플러스|高级|高級|家庭版?|空间|の?ストレージ|용량',
);

/// What no name of a subscription has: a rent, a bill, a person, a count, a
/// refusal, a wish, an end.
final _notAName = _glued(
  r'(?<!\p{L})(?:rent|loan|mortgage|insurance|bills?|salary|tax|tuition|lessons?|'
  'kira|kredi|sigorta|fatura|maas|vergi|taksit|ders|'
  'miete|kredit|versicherung|rechnung|gehalt|steuer|'
  'loyer|assurance|facture|salaire|impôts?|alquiler|seguro|factura|nómina|'
  'affitto|assicurazione|bolletta|stipendio|aluguel|aluguer|renda|fatura|salário|'
  r'czynsz|kredyt|ubezpieczeni\p{L}*|rachunek|pensja|sewa|asuransi|tagihan|gaji|'
  'किराया|बीमा|बिल|वेतन|إيجار|الإيجار|تأمين|فاتورة|راتب|'
  'got paid|twice|once(?! a )|two|three|four|six|iki|uc|dort|alti|zwei|drei|deux|trois|dos|tres|'
  'due|tre|dwa|trzy|dua|tiga|'
  r"no (?:longer|more|need)|not|never|without|cancel\p{L}*|refund\p{L}*|stopped|quit|cheaper|cheap|"
  r'if|when|would|should|want|maybe|new|free|sold|gift|iptal\p{L}*|iade|yok|degil|'
  'belki|bedava|hediye|nicht|kein\\p{L}*|ohne|gek[uü]ndigt|k[uü]ndige|vielleicht|wenn|'
  'neu\\p{L}*|pas|sans|résilié\\p{L}*|annulé\\p{L}*|peut-être|si(?! rinnova)|sin|cancel[éóa]\\p{L}*|'
  'quizás|non|senza|disdett\\p{L}*|forse|se(?! (?:me |mi |renou|renuev|renov|cobr|debit))|não|sem|talvez|nie|bez|anulowa\\p{L}*|'
  'może|tidak|bukan|tanpa|batal\\p{L}*|mungkin|नहीं|रद्द|शायद|अगर|لا|ليس|بدون|'
  r'ألغيت|إلغاء|ربما|لو|his|her(?! (?:ay|yil|hafta))|their|onun|sein\p{L}*|ihr\p{L}*|son(?! \d)|sa|su|sus|suo|'
  r'sua|seu|jego|jej|उसका|उसकी)(?!\p{L})|'
  '解約|無料|家賃|保険|なし|やめ|해지|취소|무료|월세|보험|안 |取消|退|房租|保险|免费|不|没|说|說|听说',
);

/// The day of the month on which it is charged.
final _day = _glued(
  r"(?<!\p{L})(?:ayin )?(?<a>\d{1,2})['’]?(?:[iı]nde|[uü]nde|sinde|s[iı]nda|unda|[iı]nda|'s[iı])(?!\p{L})|"
  r'(?<!\p{L})(?:on|every) (?:the )?(?<b>\d{1,2})(?:st|nd|rd|th)(?: of)?(?!\p{L})|'
  r'(?<!\p{L})am (?<c>\d{1,2})\.(?! ?[\p{L}\d])|'
  r'(?<!\p{L})(?:le|el|il|el día|día|(?:todo |cada |no )?dia|cada|tanggal|tgl|يوم) '
  r'(?<d>\d{1,2})(?![\p{L}\d.,/:])|'
  r'(?<!\p{L})(?<e>\d{1,2})\.? dni(?:a|u)(?!\p{L})|'
  '(?<f>\\d{1,2}) ?(?:日|号|號|일|तारीख)(?:に|에)?(?: को)?',
);

// "Netflix'e", "Spotify's": an ending; "l'abonnement", "d'Adobe": an article.
final _ending = RegExp(
  r"(?<=[\p{L}\d+])['’](?:\p{L}{1,4})(?!\p{L})",
  unicode: true,
);
final _article = RegExp(
  r"(?<!\p{L})(?:l|d|j|c|s|all|dell|nell)['’](?=\p{L})",
  unicode: true,
);

// "salle de sport", "club de lectura": inside a name.
final _inName = RegExp(r'^(?:de|du|des|del|di|da|do|of|the|la|and|&)$');
// "لسبوتيفاي", "بنتفليكس": "for" and "with", joined to the service.
final _joined = RegExp(
  r'(?<!\p{L})[لب](?=(?:نتفليكس|نتفلكس|سبوتيفاي|يوتيوب|شاهد|انغامي|أنغامي))',
  unicode: true,
);

final _edge = RegExp(r'^[\s,.!:·–-]+|[\s,.!:·–-]+$');
final _oddMark = RegExp(r'[?;\n\r"“”„«»¿]');
final _word = RegExp(r'[\p{L}\p{M}\d#+&\-]+', unicode: true);

/// The subscription that [raw], a whole sentence, tells; null when one of its
/// parts is missing or open, or a word is left over.
CaptureSubscription? captureSubscriptionOf(
  String raw, {
  String? languageCode,
  String? profileCurrency,
}) {
  if (_oddMark.hasMatch(raw)) return null;
  // "Six hundred dollars a month for Netflix" is read as in digits.
  final typed = raw;
  raw = joinedCircumflex(raw);
  raw = captureSumInWordsOf(raw)?.digits ?? raw;
  final spans = captureMoneySpans(raw);
  if (spans.length != 1) return null;
  final sum = raw.substring(spans.single.start, spans.single.end);
  final currency = captureExplicitCurrencyCode(
    sum,
    profileCurrency: profileCurrency,
  );
  if (currency == null || !RegExp(r'^[A-Z]{3}$').hasMatch(currency)) {
    return null;
  }
  final paid = parseCaptureSegment(sum, languageCode: languageCode);
  final amount = paid.amount;
  if (paid.type != CaptureType.expense || amount == null || amount <= 0) {
    return null;
  }
  switch (captureClaimOf(raw, languageCode: languageCode)) {
    case CaptureClaim.notMine || CaptureClaim.planned:
      return null;
    case CaptureClaim.made || CaptureClaim.ask:
      break;
  }

  // The same length as [raw], so a place here is a place there.
  var f = captureFold(raw);
  if (f.length != raw.length || _notAName.hasMatch(f)) return null;
  final mine = _mine.hasMatch(f);
  void blank(RegExp r, {String by = ' '}) =>
      f = f.replaceAllMapped(r, (m) => by * (m.end - m.start));
  // "월 ¤": the mark keeps the place of the sum for the periods.
  f = f.replaceRange(
    spans.single.start,
    spans.single.end,
    '¤'.padRight(spans.single.end - spans.single.start),
  );
  int? day;
  final days = _day.allMatches(f).toList();
  if (days.length > 1) return null;
  if (days.length == 1) {
    final m = days.single;
    day = int.parse(
      [for (final g in 'abcdef'.split('')) m.namedGroup(g)].nonNulls.first,
    );
    if (day < 1 || day > 31) return null;
    blank(_day);
  }
  if (readSpelledNumbers(f).unclear) return null;
  String? period;
  for (final MapEntry(:key, :value) in _periods.entries) {
    for (final r in value) {
      if (!r.hasMatch(f)) continue;
      if (period != null && period != key) return null;
      period = key;
      blank(r);
    }
  }
  if (period == null || (day != null && period != 'monthly')) return null;
  f = f.replaceAll('¤', ' ');

  blank(_joined);
  final service = _service.firstMatch(f);
  // The word itself holds the place of the name beside it.
  final sub = _sub.firstMatch(f);
  if (service == null && sub == null) return null;
  if (_one.hasMatch(f)) {
    if (service == null) return null;
    blank(_one);
  }
  if (_costs.hasMatch(f)) {
    if (!mine && _costs.firstMatch(f)![0]!.startsWith('cost')) return null;
    blank(_costs);
  }
  blank(_sub, by: '§');
  blank(_article);
  blank(_ending);
  // Of a service: everything behind it is either its own or a small word.
  if (service != null) {
    f = f.replaceRange(service.start, service.end, '#' * service[0]!.length);
    blank(_ofService, by: '#');
    blank(_ofServiceCjk, by: '#');
  }
  blank(_small);
  blank(_smallJa);
  blank(_smallKo);
  blank(_smallZh);
  if (service != null) blank(_re('plan'));
  f = f.replaceAll('§', ' ');
  final left = _word
      .allMatches(f)
      .where((m) => RegExp(r'[\p{L}\d#]', unicode: true).hasMatch(m[0]!))
      .toList();
  if (left.isEmpty || left.length > 4) return null;
  final from = left.first.start;
  final to = left.last.end;
  // One piece: nothing but spaces was blanked between its words.
  if (RegExp('[,.:]').hasMatch(raw.substring(from, to))) return null;
  for (var i = 1; i < left.length; i++) {
    final between = raw.substring(left[i - 1].end, left[i].start).trim();
    if (between.isNotEmpty && !_inName.hasMatch(between)) return null;
  }
  if (service != null) {
    // "Ayşe'nin Netflix aboneliği": somebody else's, or another matter.
    if (from != service.start ||
        left.any((m) => !RegExp(r'^#[#+\-]*$').hasMatch(m[0]!))) {
      return null;
    }
  } else if (left.length > 3 || RegExp(r'\d').hasMatch(f.substring(from, to))) {
    return null;
  } else {
    // Right beside the word "subscription", small words aside.
    final between = sub!.start >= to
        ? raw.substring(to, sub.start)
        : raw.substring(sub.end, from);
    if (_word.allMatches(between).length > 2 || between.contains(',')) {
      return null;
    }
  }
  final name = raw.substring(from, to).replaceAll(_edge, '');
  if (name.length < 2 || name.length > 60) return null;
  if (captureSomeoneElses(raw)) return null;
  return (
    name: circumflexAsTyped(name, typed),
    amount: amount,
    currency: currency,
    period: period,
    day: day,
  );
}

/// A payment whose words name a month or a year as its rhythm, in any language
/// of the app, and no rent, loan, bill or end: it comes back, so it is no sure
/// single expense ("kostet mich monatlich 29 Euro").
bool captureNamesRhythm(String raw) {
  final f = captureFold(joinedCircumflex(raw));
  return !_notAName.hasMatch(f) &&
      [
        ..._periods['monthly']!,
        ..._periods['yearly']!,
      ].any((r) => r.hasMatch(f));
}

/// The next time [day] of the month comes, on or after [today]; null when the
/// month that is meant has no such day.
DateTime? captureNextMonthDay(int day, DateTime today) {
  final month = day < today.day ? today.month + 1 : today.month;
  final d = DateTime(today.year, month, day);
  return d.day == day ? d : null;
}
