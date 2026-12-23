/// Hızlı kayıtta cümle GERÇEKLEŞMİŞ, kullanıcının kendi kaydını mı söylüyor
/// (TR + EN)?
///
/// Sayı ve birim tek başına yetmez: "yarın 100 dolar göndereceğim", "su
/// içmedim", "annem 50 TL harcadı", "bütçe 5.000 TL" kayıt değildir. Emin
/// olunmayan parça hazır kayıt sayılmaz; kullanıcıya sorulur.
library;

import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureFold;

enum CaptureClaim {
  /// Kullanıcının olmuş kaydı.
  made,

  /// Kaydedilecek bir şey olabilir; onaydan önce sorulur.
  ask,

  /// Plan ya da istek: olmuş değil.
  planned,

  /// Soru, olumsuz cümle ya da başkasının kaydı.
  notMine,
}

RegExp _re(String alts) =>
    RegExp('(?<![\\p{L}\\p{M}])(?:$alts)(?![\\p{L}\\p{M}])', unicode: true);

// Olacak, istenen, koşullu.
final _plan = _re(
  r"\p{L}+(?:acag|eceg)(?:im|iz|ini|imi)|\p{L}+(?:acak|ecek)(?:sin|ler|lar|tim|tik)?|"
  r'\p{L}+(?:mali|meli)(?:yim|yiz)?|(?!aksam|ragmen)\p{L}{2,}(?:sam|sem|sak|sek)|'
  r'istiyorum|isterdim|planliyorum|dusunuyorum|lazim|gerek|gerekiyor|gerekir|ihtiyac\p{L}*|belki|'
  r'hedef\p{L}*|niyet\p{L}*|'
  r"will|won't|going to|gonna|want to|wanna|plan(?:ning)? to|needs?|"
  r"have to|should|would|could|might|maybe|if|i'll|we'll|let's|goal|target|"
  r'aim(?:ing)?|hope to|hoping|supposed to|wish|trying to|thinking (?:of|about)|considering|olsa|remind(?:er)?',
);
final _negated = _re(
  r'\p{L}*(?:ma|me)(?:dim|dik|di|dilar|diler|mis|misim)|\p{L}*[iu]yorum degil|'
  r'\p{L}+(?:mi|mu)yorum|\p{L}+(?:amadim|emedim)|degil|hic|yok|olmadan|'
  r"didn't|didnt|don't|dont|doesn't|haven't|havent|hasn't|wasn't|isn't|"
  r"couldn't|can't|cannot|not(?! even)|never|no(?!\.?\s*\d)|without|nothing|skipped|forgot|"
  r'unuttum|atladim|iptal\p{L}*|cancell?ed',
);
// "yemek", "ekmek": -me/-ma ile biten ad olumsuz değildir; ekler yukarıda
// yalnız geçmiş zamanla aranır. Bu geçmiş zamanlar olumlu köklerdir.
final _notNegated = _re(
  r'(?:bekle|izle|ele|hisse|topla|yika|de|be)?(?:deme|kapama|tarama)dim',
);
const _relative =
    r'annem|babam|esim|kardesim|ablam|abim|agabeyim|kocam|karim|oglum|kizim|'
    r'arkadasim|sevgilim|dedem|anneannem|babaannem|teyzem|halam|amcam|dayim|'
    r'kuzenim|patronum|komsum|kedim|kopegim|bebegim|bebek|cocuk(?:lar)?|'
    r'ev arkadasim';
// Özne olarak başkası: Türkçede yalın hâl, İngilizcede fiilden önce.
final _otherTr = _re(
  '(?:$_relative)(?!\\s+(?:icin|ile|gibi|birlikte))(?=\\s)(?!.*\\p{L}(?:dim|tim|dum|tum|dik|tik|duk|tuk)(?!\\p{L}))|'
  r'onlar|kendisi',
);
const _personEn =
    r'(?:mom|mum|dad|wife|husband|son|daughter|brother|sister|boss|roommate)'
    r'(?!\s+and\s+(?:me|i)(?!\p{L}))|'
    r'(?:my|our|his|her)\s+(?:\p{L}+\s+)?(?:mom|mum|mother|dad|father|wife|husband|'
    r'partner|girlfriend|boyfriend|friend|brother|sister|son|daughter|kids?|'
    r'boss|roommate|flatmate|neighbou?r|cousin|uncle|aunt|grandma|grandpa|'
    r'colleague|coworker|cat|dog|baby)|he|she|they|mom|mum|dad|the (?:baby|dog|cat|kids)';
final _otherEn = RegExp(
  r'(?:^|[.;,]\s*|(?:yesterday|today|tonight|this morning|last night),?\s+)'
  '(?:$_personEn)\\s+(?!and\\s+i(?!\\p{L}))\\p{L}+',
  unicode: true,
);
final _question = RegExp(
  r'\?|(?<!\p{L})(?:m[iu](?:yim|yiz|sin|ydi|dir)?|ne kadar|kac|nasil|'
  r'how (?:much|many|long)|what|when|did i|do i|should i)(?!\p{L})',
  unicode: true,
);
final _othersVerb = _re(
  r"\p{L}{2,}(?:mis|mus)(?:ler|lar)?|"
  r'(?:harca|kazan|iste|gonder|yuru)(?:di|du)|ode(?:di|mis)|ic(?:ti|tiler)|'
  r'uyu(?:du|dular)|kos(?:tu|tular)|yatir(?:di|dilar)|'
  r'(?:harca|kazan|gonder)(?:dilar|diler)',
);

/// Kayıt mı, plan / olumsuz / başkasınınki mi?
CaptureClaim captureClaimOf(String raw) {
  final f = captureFold(raw);
  if (_question.hasMatch(f) || _otherEn.hasMatch(f) || _otherTr.hasMatch(f)) {
    return CaptureClaim.notMine;
  }
  if (_negated.hasMatch(f) && !_notNegated.hasMatch(f)) {
    return CaptureClaim.notMine;
  }
  if (_plan.hasMatch(f)) return CaptureClaim.planned;
  return _othersVerb.hasMatch(f) ? CaptureClaim.ask : CaptureClaim.made;
}

// ── Para ─────────────────────────────────────────────────────────────────

/// Kullanıcının parası çıktı.
final _paidVerb = _re(
  r'harca(?:dim|dik)|ode(?:dim|dik|ndi|me yaptim)|aldim|aldik|ver(?:dim|dik)|'
  r'tuttu|gitti|yatir(?:dim|dik)|gonder(?:dim|dik)|yedim|yedik|ictim|ictik|'
  r'bayil(?:dim|dik)|ismarla(?:dim|dik)|doldur(?:dum|duk)|bagisla(?:dim|dik)|'
  r'yukle(?:dim|dik)|yolla(?:dim|dik)|dagit(?:tim|tik)|(?!bitir)\p{L}+t[iu]r(?:dim|dum|ttim|ttum)|ran me|set me back|all in|yaptir(?:dim|dik)|satin aldim|(?:alisveris|odeme|masraf|harcama)\p{L}*\s+yap(?:tim|tik)|biraktim|'
  r'spent|paid|bought|cost|gave|sent|ordered|donated|tipped|grabbed|'
  r'purchased|dropped|blew|splurged|topped up|filled up|'
  r'had|ate|went on|picked up|was|were|came to',
);
final _earnedVerb = _re(
  r'kazan(?:dim|dik)|elime(?=.*gec(?:ti|mis))|\p{L}{2,}[dt][ae]n(?=.*geldi)|earned|made|received|sold|sattim|sattik|'
  r'(?:got|been|was) paid|paid me|gave me|sent me',
);
final _cameIn = _re(
  r'yatti|geldi|aldim|yatirildi|gecti|(?:lira|dolar|euro)y?[dt][iu]|'
  r'came in|arrived|landed|hit|got|received|deposited|in|today',
);
// Yönü ya da anlamı belli olmayan para.
final _moneyDoubt = _re(
  r'iade\p{L}*|refund\p{L}*|eksi|minus|transfer\p{L}*|havale\p{L}*|eft|'
  r'adjust\p{L}*|duzeltme|cektim|cektik|withdrew|withdrawal|atm|birik\p{L}*|'
  r'saved|save|saving\p{L}*|kenara|put aside|set aside|invest\p{L}*|yatirim\p{L}*|'
  r'borc\p{L}*|debt|owe[sd]?|lent|loan\p{L}*|borrow\p{L}*|kredi|'
  r'depozito|deposit|limit\p{L}*|bu (?:ay|hafta|yil)|this (?:month|week|year)|'
  r'indirim\p{L}*|discount|kampanya\p{L}*|worth|'
  r'deger\p{L}*|zam|ceza\p{L}*|fine|fined|per|monthly|yearly|weekly|aylik|yillik|'
  r'haftalik|raised|bakiye\p{L}*|balance|hesap\p{L}*|account|dustu|'
  r'each|tanesi|kilosu|litresi|around|about|roughly|yaklasik|civari|falan|'
  r'or|ya da|veya',
);
// Prim, burs, bahşiş: alındıysa gelirdir, verildiyse gider.
final _incomeThing = _re(
  r'prim|ikramiye|burs|harclik|bahsis|yevmiye|temettu|komisyon|bonus|tips?|allowance|'
  r'dividends?|scholarship|commission',
);
final _gotIt = _re(r'aldim|aldik|geldi|yatti|got|received|came in|in');
// Yönü listede olmayan fiil ("put aside", "moved", "kaydırdım"): sorulur.
final _otherMoneyVerb = _re(
  // "eğitim", "yardım", "lastik" ad: fiil değil.
  r'(?!(?:egi|ogre|ure|yone|yar|ta)[dt]im)\p{L}{2,}(?:[dt][iu]m|d[iu]k)|'
  r'put|kept|moved|took|lent|won|lost|found|stashed|'
  r'shifted|swapped|exchanged|converted|returned|cashed|pulled|added|charged|'
  r'collected|split',
);
// "babamın maaşı", "my wife's salary": kimin parası belli değil.
final _someones = _re(
  "(?:$_relative)[iu]?n|(?:my|our|his|her) \\p{L}+'s|"
  "(?:mom|mum|dad|wife|husband|son|daughter|brother|sister|boss|friend)'s",
);
final _salary = _re(r'maas\p{L}*|salary|salaries|wages?');
// "4.500 lira aldım": neyin alındığı değil, paranın alındığı söylenir.
final _tookOnly = _re(r'aldim|aldik');

// Bütçe ve fiyat bilgisi: kimse bir şey ödemedi.
final _priceFact = _re(
  r'butce\p{L}*|budget\p{L}*|fiyat\p{L}*|price[sd]?|costs|rate|olmus',
);
// Toplam: ödendiği söyleniyorsa tutardır ("toplam 615 lira tuttu").
final _sum = _re(r'toplam\p{L}*|total');
// "2025'te", "in 2025": gün belli değil.
final _states = RegExp(
  r"(?<!\p{L})(?:is|are|its|it's|isn't|aren't|that's)(?!\p{L})|\p{L}'s\s+(?:at\s+)?[$€₺£]?\d|"
  r'(?<!\p{L})(?:yukseldi|pahali|expensive|too much|bitcoin|btc|'
  r'borsa|(?:dolar|euro|doviz) kuru|hisse|waiting|expecting|\p{L}{2,}[iu]yorum)(?!\p{L})',
  unicode: true,
);
// "80 dolar aldım": alınan şey paranın kendisi.
final _tookMoney = RegExp(
  r'(?:(?:tl|lira|try|usd|eur|dolar|euro|avro)|[$€₺£]\s*\d[\d.,]*)\s+aldi[mk](?!\p{L})',
  unicode: true,
);
final _wholeYear = RegExp(
  r"(?<!\p{L})(?:in|during|since)\s+(?:19|20)\d{2}(?![\d.,]*\d)"
  r"(?!\s*(?:tl|lira|usd|eur|dollars?))|"
  r"(?<!\d)(?:19|20)\d{2}(?:'?[dt][ae](?!\p{L})|\s+(?:yilinda|senesinde))",
  unicode: true,
);
final _unitPrice = RegExp(
  r'(?<!\p{L})(?:bir|1|a|one|per)\s+(?:kilo|kg|litre|lt|liter|paket|tane|adet|dozen|gallon|pound)(?!\p{L})',
  unicode: true,
);
final _signedMoney = RegExp(
  r'^\s*[-−]|[-−]\s*(?:[$€₺£]|(?:usd|eur|try|tl)\s?)\d|[-−]\d',
);
final _dash = RegExp(r'(?<=\p{L})\s+[-−]\s+(?=[$€₺£]?\s?\d)', unicode: true);

/// Bir parçadaki para sözünün anlamı.
enum MoneyMeaning { out, income, ask, none }

/// [raw] para içeriyor; gider mi, gelir mi, sorulmalı mı? [incomeWord]:
/// gelir sözcüğü ("maaş", "income") geçiyor.
MoneyMeaning captureMoneyMeaning(String raw, {required bool incomeWord}) {
  final f = captureFold(raw);
  if (_signedMoney.hasMatch(f)) return MoneyMeaning.ask;
  final earned = _earnedVerb.hasMatch(f);
  final paid = _paidVerb.hasMatch(f);
  if (_priceFact.hasMatch(f)) {
    return earned || paid ? MoneyMeaning.ask : MoneyMeaning.none;
  }
  if (_moneyDoubt.hasMatch(f) || _wholeYear.hasMatch(f)) {
    return MoneyMeaning.ask;
  }
  if (_sum.hasMatch(f) && !paid) return MoneyMeaning.ask;
  if (_states.hasMatch(f) && !paid && !earned) return MoneyMeaning.ask;
  if (_someones.hasMatch(f) && !paid && !earned) return MoneyMeaning.ask;
  if (_incomeThing.hasMatch(f) && !earned) {
    if (_gotIt.hasMatch(f)) return MoneyMeaning.income;
    if (!paid) return MoneyMeaning.ask;
  }
  if (_tookMoney.hasMatch(f) && !earned && !incomeWord) {
    return MoneyMeaning.ask;
  }
  if (_salary.hasMatch(f) && !incomeWord && !earned && !paid) {
    return MoneyMeaning.ask;
  }
  if (incomeWord || earned) {
    if (earned) return MoneyMeaning.income;
    // "maaşım 32.500 TL" bir bilgidir; "maaş 85000" ve "maaşım yattı" kayıttır.
    final about = _re(
      r'maasim\p{L}*|my (?:salary|income|wage)|salary is',
    ).hasMatch(f);
    if (about && !_cameIn.hasMatch(f)) return MoneyMeaning.ask;
    return MoneyMeaning.income;
  }
  if (_re(r'got|geldi|yatti').hasMatch(f)) return MoneyMeaning.ask;
  if (paid) {
    final took = _tookOnly.hasMatch(f) && _things(f) <= 1;
    return took ? MoneyMeaning.ask : MoneyMeaning.out;
  }
  if (_otherMoneyVerb.hasMatch(f)) return MoneyMeaning.ask;
  if (_unitPrice.hasMatch(f)) return MoneyMeaning.ask;
  // Fiilsiz kısa söz ("market 850 tl"): en çok dört sözcük.
  final words = _things(f);
  // Neye verildiği söylenmeyen çıplak tutar ("350 TL") yön de söylemez.
  if (words == 0) return MoneyMeaning.ask;
  return words <= 4 ? MoneyMeaning.out : MoneyMeaning.ask;
}

/// Para sözleri dışındaki sözcük sayısı.
int _things(String f) => RegExp(
  r'\p{L}+',
  unicode: true,
).allMatches(f).where((m) => !_moneyWords.contains(m[0])).length;

const _moneyWords = {
  'tl',
  'lira',
  'try',
  'usd',
  'eur',
  'dolar',
  'euro',
  'dollars',
  'for',
  'at',
  'the',
  'on',
  'icin',
};

/// "Yemek - 250 TL": tire eksi değil, ayırıcıdır.
String captureDashAsSpace(String raw) =>
    raw.replaceAllMapped(_dash, (m) => ' ' * (m.end - m.start));

/// Ödendiği söylenen fatura bir giderdir, bekleyen fatura değil.
final _billPaid = _re(
  r'ode(?:dim|dik|ndi)|yatir(?:dim|dik)|paid|(?:has|have) been paid',
);
bool capturePaid(String raw) => _billPaid.hasMatch(captureFold(raw));

/// Olmuş bir toplantı/randevu ("90 dakika toplantı yaptım", "the meeting
/// lasted 90 min") gelecek randevu değildir.
final _met = _re(
  r'yaptim|yaptik|vardi|gittim|gittik|gectim|gecti|surdu|bitti|ciktim|katildim|'
  r'lasted|went|was|were|had|finished|attended|took|ended|ran',
);
bool captureMeetingOver(String raw) => _met.hasMatch(captureFold(raw));

/// Ödeme günü söylenen, henüz ödenmemiş para: fatura gibi izlenir.
final _due = _re(
  r'odeme(?:m|miz|si)? var|(?:kira|aidat|taksit|kredi|abonelik|fatura)\p{L}*'
  r'(?:(?!\s*[;.])[^;]){0,24}\s(?:odeyecegim|odenecek|odemem gerek|var)|'
  r'(?:rent|payment|instal?lment|subscription)\s+(?:is\s+)?due',
);
bool capturePaymentDue(String raw) => _due.hasMatch(captureFold(raw));

// ── Ölçümler ─────────────────────────────────────────────────────────────

final _drank = _re(
  r'ic(?:tim|tik|misim|iyorum)|bitirdim|devirdim|yuvarladim|'
  r'drank|drunk|drinking|had|finished|downed|chugged',
);
bool captureDrank(String raw) => _drank.hasMatch(captureFold(raw));

final _otherDrink = _re(
  r'sut|ayran|kola|soda|meyve suyu|suyu|corba|bira|sarap|hap|ilac|'
  r'milk|juice|soda|beer|wine|soup|cola|coke|pills?|bottle of wine',
);
bool captureOtherDrink(String raw) => _otherDrink.hasMatch(captureFold(raw));

final _didSport = _re(
  r'yuru(?:dum|duk|yus\p{L}*)|kos(?:tum|tuk|u\p{L}*)|yuz(?:dum|duk|me)|'
  r'yap(?:tim|tik)|git(?:tim|tik)|calis(?:tim|tik)|sur(?:dum|duk)|bitirdim|'
  r'ran|walked|swam|bindim|oynadim|atladim|played|did|biked|cycled|jogged|hiked|rowed|trained|lifted|'
  r'worked out|worked on|exercised|went|finished|had|completed|got in|done',
);
bool captureDidSport(String raw) => _didSport.hasMatch(captureFold(raw));

/// Uykunun kişinin kendi uykusu olduğu söyleniyor ("adults need 8 hours of
/// sleep" değil).
final _slept = _re(
  r'uyudum|uyuduk|uyuyabildim|uyumus(?:um|tum)|uyuyakal\p{L}*|uyku (?:cektim|aldim)|uyuyup|managed|slept|asleep|got|had|(?:managed|able) to sleep',
);
bool captureSlept(String raw) => _slept.hasMatch(captureFold(raw));

/// Adımları atan söyleniyor ("the recipe has 5 steps" değil).
final _stepped = _re(
  r'at(?:tim|tik|mis|misim)|yurudum|yuruduk|yaptim|tamamladim|ulastim|bitirdim|'
  r'gectim|cikardim|did|done|walked|took|hit|got|reached|made|logged|clocked|'
  r'managed|finished|completed',
);
bool captureStepped(String raw) => _stepped.hasMatch(captureFold(raw));

/// "The class is 60 minutes", "10 minutes away": bilgi, yapılan spor değil.
final _stated = _re(
  r"is|are|isn't|takes?|away|uzaklikta|mesafede|sonra|later|starts?|basliyor|"
  r'surer|suruyor|until|kala|kaldi|left|every|each|her|yerine|instead',
);
bool captureStates(String raw) => _stated.hasMatch(captureFold(raw));

final _watched = _re(
  r'izle(?:dim|dik)|baktim|dinledim|watched|watching|read|about|video\p{L}*',
);
bool captureOnlyWatched(String raw) => _watched.hasMatch(captureFold(raw));
