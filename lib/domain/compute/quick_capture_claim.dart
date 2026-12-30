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
  // "içecek", "yiyecek" ad; "kıymalı", "elmalı" sıfat; "sarımsak" ad.
  r"\p{L}+(?:acag|eceg)(?:im|iz|ini|imi)|"
  r'(?!(?:icecek|yiyecek|giyecek|yakacak|bacak)(?:ler)?(?!\p{L}))\p{L}+(?:acak|ecek)(?:sin|ler|lar|tim|tik)?|'
  r'\p{L}+(?:mali|meli)(?:yim|yiz)|'
  r'(?:al|ver|git|yap|ode|et|ol|ic|ye|kos|yuru|uyu|\p{L}+n|edil|yapil|veril)(?:mali|meli)|'
  // "alsam", "koşarsam", "gelmezsek"; "sarımsak", "yüksek" ad.
  r'(?:al|ver|git|yap|ode|et|ol|harca|ic|ye|kos|yuru|uyu|bul|kazan|gonder|cik|gel|kal|bil|gor)'
  r'(?:abil|ebil)?(?:sa|se)[mk]|(?!(?:bagirsak|dirsek|kursak)(?!\p{L}))\p{L}+(?:r|maz|mez|[dt][iu]y)(?:sa|se)[mk]|'
  r'istiyorum|isterdim|planliyorum|dusunuyorum|lazim|gerek|gerekiyor|gerekir|ihtiyac\p{L}*|belki|'
  r'hedef\p{L}*|niyet\p{L}*|'
  r"will|won't|going to|gonna|want to|wanna|plan(?:ning)? to|needs?|"
  r"(?:have|has|need|needs|(?:have|has|'ve|'s) got) to|gotta|must|ought to|to be paid|should|would|could|might|maybe|if|i'll|we'll|let's|goal|"
  // "Target $45" mağazadır; "my target", "target: 8" hedeftir.
  r'(?:my|our|the|daily|weekly|monthly|step|water|sleep|savings?|sales) targets?|'
  r'targets?(?=\s*(?:is|of|:|\d[\d.,]*k?\s*(?:steps?|glass|cups?|hours?|min|l(?!\p{L})|ml|km|miles?)))|'
  r'aim(?:ing)?|hope to|hoping|supposed to|wish|trying to|thinking (?:of|about)|considering|olsa|remind(?:er)?',
);
final _negated = _re(
  r'\p{L}*(?:ma|me)(?:dim|dik|di|dilar|diler|mis|misim)|\p{L}*[iu]yorum degil|'
  r'\p{L}+(?:mi|mu)yorum|\p{L}+(?:amadim|emedim)|degil|hic|yok|olmadan|'
  r"didn't|didnt|don't|dont|doesn't|haven't|havent|hasn't|wasn't|isn't|"
  r"couldn't|can't|cannot|not(?! even)|never|no(?!\.?\s*\d)|without|nothing|skipped|forgot|"
  r'(?:almost|nearly) (?:bought|paid|spent|ordered|got)|az kalsin|az daha|'
  r'unuttum|(?<!ip )atladim|iptal\p{L}*|cancell?ed',
);
// "yemek", "ekmek": -me/-ma ile biten ad olumsuz değildir; ekler yukarıda
// yalnız geçmiş zamanla aranır. Bu geçmiş zamanlar olumlu köklerdir.
final _notNegated = _re(
  r'(?:bekle|izle|ele|hisse|topla|yika|de|be)?(?:deme|kapama|tarama)dim',
);
const _relative =
    r'annem|babam|esim|kardesim|ablam|abim|agabeyim|kocam|karim|oglum|kizim|'
    r'arkadasim|sevgilim|dedem|anneannem|babaannem|teyzem|halam|amcam|dayim|'
    r'kuzenim|patronum|komsum|kedim|kopegim|bebegim|'
    // "bebek bezi 250 TL" bir alışveriştir; "çocuk 50 TL harcadı" değil.
    r'(?:bebek|cocuk)(?=(?!.*(?:(?<!\p{L})(?:tl|lira|dolar|euro|avro|randevu|toplanti|garanti|fatura|makbuz|fis)|[$€₺£]))|'
    r'.*(?:harca|al|ver|iste|kaybet|kazan|bul)[dt][iu](?!\p{L}))|cocuklar|'
    r'ev arkadasim';
const _toMeTr =
    r'(?:bana|hesabima|cebime|elime|harcligi?m?|dogum gunum)(?!\p{L})';
// Özne olarak başkası: Türkçede yalın hâl, İngilizcede fiilden önce.
final _otherTr = _re(
  // "dedem bana 500 lira harçlık verdi": para kullanıcıya geldi.
  '(?:$_relative)(?!\\s+(?:icin|ile|gibi|birlikte))(?=\\s)(?!.*\\p{L}(?:dim|tim|dum|tum|dik|tik|duk|tuk)(?!\\p{L}))(?!.*(?<!\\p{L})$_toMeTr)|'
  r'onlar|kendisi',
);
const _personEn =
    r'(?:mom|mum|dad|wife|husband|son|daughter|brother|sister|boss|roommate)'
    r'(?!\s+and\s+(?:me|i)(?!\p{L}))|'
    r'(?:my|our|his|her)\s+(?:\p{L}+\s+)?(?:mom|mum|mother|dad|father|wife|husband|'
    r'partner|girlfriend|boyfriend|friend|brother|sister|son|daughter|kids?|'
    r'boss|roommate|flatmate|neighbou?r|cousin|uncle|aunt|grandma|grandpa|'
    r'colleague|coworker|cat|dog|baby)|he|she|they|mom|mum|dad|the (?:baby|dog|cat|kids)';
// "neighbor's kid ran 5 km", "Tom's sister paid $40": her sahip adıyla, ama
// yalnız bir iş yaptıysa ("Joe's cat food $12" alışveriştir) ve kullanıcıya
// değilse ("Sam's mom paid me").
final _othersKin = _re(
  r"(?:(?:my|our|the)\s+)?\p{L}+'s\s+(?:mom|mum|mother|dad|father|wife|husband|partner|girlfriend|boyfriend|friend|brother|sister|son|daughter|kids?|boss|roommate|neighbou?r|cousin|uncle|aunt|grandma|grandpa|cat|dog|baby)\s+"
  r'(?:\p{L}+ly\s+)?(?:\p{L}{2,}(?<!e)ed|spent|paid|bought|ran|walked|slept|drank|ate|had|got|made|took|went|gave|sent|won|lost|swam|did|is|was|has|needs|wants)(?!\s+(?:me|us|my))',
);
final _otherEn = RegExp(
  r'(?:^|[.;,]\s*|(?:yesterday|today|tonight|this morning|last night),?\s+)'
  '(?:$_personEn)\\s+(?!and\\s+i(?!\\p{L}))'
  // "my dad sent me $200": para kullanıcıya geldi.
  '(?!(?:sent|gave|paid|tipped|handed|transferred|wired|slipped)\\s+me\\s+(?:back\\s+)?[\$€£]?\\d)\\p{L}+',
  unicode: true,
);
final _question = RegExp(
  r'\?|(?<!\p{L})(?:m[iu](?:yim|yiz|sin|ydi|dir)?|ne kadar|kac|nasil|'
  r'how (?:much|many|long)|what|when|did i|do i|should i)(?!\p{L})',
  unicode: true,
);
final _othersVerb = _re(
  r"(?!(?:gumus|hummus|humus|altmis|yetmis|dolmus|\p{L}*yemis)(?!\p{L}))\p{L}{2,}(?:mis|mus)(?:ler|lar)?|"
  r'(?:harca|kazan|iste|gonder|yuru)(?:di|du)|ode(?:di|mis)|ic(?:ti|tiler)|'
  r'uyu(?:du|dular)|kos(?:tu|tular)|yatir(?:di|dilar)|'
  r'(?:harca|kazan|gonder)(?:dilar|diler)|'
  // "günde 15 bin adım atıyor": the third person, now.
  r'(?:at|yuru|kos|ic|uyu|harci|harca|kazan|ode|yi|yuz|tart)[iu]?yor(?:lar|mus)?',
);

// A person named by whose they are ("komşunun oğlu", "Ayşe'nin kızı") or by
// the verb ("the neighbour walks 12000 steps").
final _thirdPerson = _re(
  r"\p{L}+[^\s\p{L}\d]?[iu]n\s+(?:oglu|kizi|karisi|kocasi|esi|kardesi|ablasi|"
  r'abisi|annesi|babasi|arkadasi|cocugu|torunu|kedisi|kopegi)'
  r'(?!\s+(?:icin|ile|gibi|birlikte))|'
  r'(?<=\p{L}\s)(?<!(?<!\p{L})(?:my|of|few|long|short|and|two|three)\s)'
  r'(?:walks|sleeps|spends|earns|drinks|runs|swims|weighs|burns)'
  r'(?=\s+(?:about\s+|around\s+|over\s+|almost\s+)?[$€£₺]?\d)',
);
// Söyleyen de emin değil ya da başkasının sözü.
final _hedged = _re(
  r'somewhere(?= (?:between|around))|between \d[\d.,]* and|(?:ile|ila) \d[\d.,]* arasi\p{L}*|'
  r'galiba|sanirim|saniyorum|herhalde|muhtemelen|hatirlamiyorum|emin degil\p{L}*|'
  r"i think|i guess|i believe|not sure|probably|don't remember|"
  r'dedi|dediler|istedi|istediler|quoted|asked for|wanted',
);

// Söylenen fiyat ödenen para değildir: "tag said $40", "etiketi 800 lira".
// Tutar sözün hemen ardından gelir; "said yes and bought a jacket for $80" değil.
final _shownPrice = _re(
  r'(?:(?:price )?tag|sticker|listed (?:at|for)|register|etiket(?:i|inde|te)|said|says)'
  r'(?=(?:\s+(?!(?:pack|printer|sheet|i|we)(?!\p{L}))\p{L}+){0,2}\s+[$€₺£]?\d)',
);
bool _foreign(String? languageCode) =>
    languageCode != null && languageCode != 'tr' && languageCode != 'en';

// İngilizcede fiilin öznesi: "the staff meeting ran 2 hours", "Tom walked
// 9000 steps" kişinin kendisi değildir. Fiilden hemen önce kişi, bağlaç,
// zaman ya da zarf yoksa özne başkasıdır; sorulur.
final _enDeed = RegExp(
  r"(?<![\p{L}'])(\p{L}+)\s+(?:did|walked|ran|slept|drank|swam|hiked|biked|cycled|"
  // "the shop paid out $87": to whom is not said.
  r'jogged|rowed|lifted|napped|spent|paid(?! (?:me|my|our)(?!\p{L}))'
  r'(?! out(?=.*(?<!\p{L})(?:to me|to us|into (?:my|our))(?!\p{L})))|'
  // "shoes bought for $80": alınan şey, alan değil.
  r'bought(?!\s+(?:for\s+)?[$€₺£]?\d)|earned|ate|lasted|went on)'
  r'(?!\p{L})',
  unicode: true,
);
final _enSelf = _re(r"i|i've|i'd|we|we've|we'd|myself|ourselves");
final _enBeforeDeed = _re(
  r"i|we|and|then|just|also|so|but|now|again|later|first|even|still|once|"
  r'today|yesterday|tonight|morning|afternoon|evening|night|noon|midday|'
  r'(?:mon|tues|wednes|thurs|fri|satur|sun)day|week|weekend|month|day|days|'
  r'ago|earlier|already|only|almost|half|am|pm|together|alone|outside|inside|'
  r'outdoors|indoors|groceries|wash|parking|gas|gym|'
  // "got paid", "rent paid": özne değil, edilgen ya da ödenen şey.
  r'got|get|was|were|been|be|have|all|bills?|rent|tax(?:es)?|tuition|fees?|'
  r'fines?|dues|insurance|mortgage|loan|invoice|tickets?|lunch|dinner|taxi|cab|'
  r'dollars?|bucks|euros?|pounds?|quid|pesos?|yen|cash|money|hours?|minutes?|mins|'
  r'steps?|km|miles?',
);
final _enAdverb = RegExp(
  r'(?:(?<=\p{L}\s)(?:just|also|already|even|only|\p{L}{2,}ly)|'
  // Cümle başında "Emily", "Kelly" ad olabilir: kapalı liste.
  r'^(?:just|also|already|only|quickly|slowly|barely|finally|really|nearly|easily|briefly|hardly|mostly|actually|roughly))\s+(?=(?:did|walked|ran|'
  r'slept|drank|swam|spent|paid|bought|earned|ate)(?!\p{L}))',
  unicode: true,
);
final _enPlace = _re(
  r'(?:after|before|at|in|on|with|during|from|to|for|around)(?=(?:\s+\p{L}+){1,3}$)',
);

bool _someoneElseDid(String f) {
  if (_enSelf.hasMatch(f)) return false;
  // Araya giren zarf özneyi saklamaz: "client finally paid".
  f = f.replaceAll(_enAdverb, '');
  final m = _enDeed.firstMatch(f);
  if (m == null) return false;
  final word = m[1]!;
  if (_enBeforeDeed.stringMatch(word) == word) return false;
  // "after lunch walked 30 minutes": yer ya da zaman, özne değil.
  return !_enPlace.hasMatch(f.substring(0, m.start + word.length));
}

// Türkçe ve İngilizcede soru, olumsuzluk ya da kişi olan bu sözcükler başka
// dillerde sıradandır: "mi salario", "no restaurante", "per due".
final _foreignWords = _re('mi|no|per|son|or|hic|due|avans');

String _foldFor(String raw, String? languageCode) {
  final f = captureFold(raw);
  return _foreign(languageCode) ? f.replaceAll(_foreignWords, ' ') : f;
}

/// Kayıt mı, plan / olumsuz / başkasınınki mi?
CaptureClaim captureClaimOf(String raw, {String? languageCode}) {
  final f = _foldFor(raw, languageCode);
  if (_question.hasMatch(f) ||
      // "they already paid my invoice": the money is one's own.
      (_otherEn.hasMatch(f) &&
          (_paidMineMeaning(f, raw) != MoneyMeaning.income ||
              _notToMe.hasMatch(f))) ||
      _othersKin.hasMatch(f) ||
      _otherTr.hasMatch(f)) {
    return CaptureClaim.notMine;
  }
  if (_negated.hasMatch(f) && !_notNegated.hasMatch(f)) {
    return CaptureClaim.notMine;
  }
  if (_plan.hasMatch(f)) return CaptureClaim.planned;
  final foreign = _foreign(languageCode);
  if (_hedged.hasMatch(f) ||
      (!foreign && (_shownPrice.hasMatch(f) || _thirdPerson.hasMatch(f)))) {
    return CaptureClaim.ask;
  }
  // "kiracı kirayı gönderdi", "patron prim verdi": fiil başkasının, para
  // kullanıcının.
  final others =
      _othersVerb.hasMatch(f) &&
      !_moneyToMe(f, raw) &&
      _payerMeaningTr(f) != MoneyMeaning.income;
  return others || (!foreign && _someoneElseDid(f))
      ? CaptureClaim.ask
      : CaptureClaim.made;
}

// ── Para ─────────────────────────────────────────────────────────────────

const _payThing =
    r'(?:payment|donation|purchase|contribution|deposit)s?(?!\p{L})';

/// Kullanıcının parası çıktı.
final _paidVerb = _re(
  r'harca(?:dim|dik)|ode(?:dim|dik|ndi|me yaptim)|aldim|aldik|ver(?:dim|dik)|'
  r'tuttu|gitti|(?:harca|ode|ver|gonder|yatir|al|yolla|birak)m[iu]s(?:tim|tik)|'
  r'(?:lira|tl|dolar|euro)\p{L}{0,4} (?:saydim|taktim|uzattim|sokuldum|bastim)|takdim ettim|'
  r'(?:cebimden|benden|cuzdanimdan)(?=.*(?:cikti|gitti|goturdu|aldi))|cikti (?:benden|cebimden)|'
  r'(?:siparis|bagis) (?:ettim|verdim|yaptim)|bagisi yaptim|yenile(?:dim|ttim)|bana (?:mal oldu|patladi)|'
  r'(?:lira|dolar|euro)y?[ae] (?:geldi|mal oldu|patladi)|(?:banka|kart\p{L}*)(?=.*kesti)|pesin aldi|'
  r'yatir(?:dim|dik)|gonder(?:dim|dik)|yedim|yedik|ictim|ictik|'
  r'bayil(?:dim|dik)|ismarla(?:dim|dik)|doldur(?:dum|duk)|bagisla(?:dim|dik)|'
  r'yukle(?:dim|dik)|yolla(?:dim|dik)|dagit(?:tim|tik)|(?!bitir)\p{L}+t[iu]r(?:dim|dum|ttim|ttum)|ran me|set me back|all in|'
  'made(?=.*(?<!\\p{L})$_payThing)|'
  r'left(?=.*(?<!\p{L})tips?(?!\p{L}))|yaptir(?:dim|dik)|satin aldim|(?:alisveris|odeme|masraf|harcama)\p{L}*\s+yap(?:tim|tik)|biraktim|'
  r'spent|paid|payed|bought|cost|gave|sent|ordered|donated|tipped|grabbed|'
  r'purchased|dropped|blew|splurged|topped up|filled up|'
  r'wired|handed(?! me)(?: over)?|(?:shelled|forked) out|coughed up|chipped in|'
  r'(?:threw|put|chucked)(?!.*(?<!\p{L})(?:bank|savings?|account|aside)(?!\p{L}))(?=.*(?<!\p{L})(?:into|in the|towards?)(?!\p{L}))|robbed me of|'
  r'charged (?:me|my)|(?:took|ate|swallowed)(?=.*(?<!\p{L})(?:off me|of mine|from me)(?!\p{L}))|'
  r'got (?:(?:my|the|an?|our) )?(?:\p{L}+ ){0,3}(?!reimburs|refund|compensat|reward|tipp|paid)\p{L}+(?<!e)ed(?= for )|'
  r'got (?:lunch|dinner|breakfast|groceries|gas|takeout|snacks|coffee)|'
  r'had|ate|went on|picked up|was|were|came to|got to|'
  r'took (?:(?:an?|the) )?(?:cab|taxi|uber|bus|train|ferry|flight|metro|tram)',
);
// Kullanıcıya gelen: "client paid my invoice", "Etsy paid out … to me",
// "patron prim verdi", "hesabıma 1200 euro yolladı".
// "patron için çiçek yolladı", "müşteri hizmetleri": someone else acts.
const _notTheOne = r'(?:icin|ile|adina|hizmet\p{L}*|temsilci\p{L}*)(?!\p{L})';
const _toMe =
    r'paid(?=.*(?<!\p{L})to me(?!\p{L}))|paid out(?=.*(?<!\p{L})into my(?!\p{L}))|'
    r'brought me(?: in)?(?=\s+(?:about\s+)?[$€£]?\d)|(?:made|earned|netted|handed|mailed|gave|sent|tipped|wired|transferred|slipped) me(?: in)?|'
    r'(?<!rent )(?:pay|check|cheque|refund|money|salary|dividend|commission|bonus|'
    r'paycheck|royalty|royaltie|tip|deposit)s?(?: \p{L}+)? (?:came in|came through|landed|arrived|cleared|hit my)|'
    // "my car payment cleared": çıkan para da olabilir.
    r'(?<!(?:car|loan|mortgage|house|card|bill|my rent) )(?:rent|payment|invoice)s?(?: \p{L}+)? (?:came in|landed|arrived|hit my)|'
    r'(?:ucret(?:im|imi|i)?|para(?:m|mi|yi)?|odeme(?:m|mi|yi)?|alacag(?:i|im|imi)|alacak|yevmiye(?:m|mi|yi)?|hakedis(?:i|im|imi)?) aldi[mk]|'
    r'(?:piyango|loto|sayisal|iddaa|kazi kazan)\p{L}*(?=.*(?<!\p{L})cikti(?!\p{L}))|'
    r'won(?= (?:[$€£]\s?)?\d)|'
    r'tahsil et(?:tim|tik)|kazancim|'
    r'(?:bana|hesabima|cebime)(?=.*(?<!\p{L})(?:geldi|yatti|ulasti|gonderdi|yolladi|verdi|atti|gecti|aktardi|odedi|yatirdi|girdi)(?!\p{L}))|'
    r'(?:geldi|yatti|ulasti|cikti|gonderdi|yolladi|verdi|girdi) (?:bana|hesabima|cebime)|'
    r'(?:odemem|alacagim|hakedisim|ucretim|telifim)(?=.*(?:geldi|ulasti|yatti|gecti|odendi))|'
    r'(?:mesaim|ucretim|yevmiyem) odendi|'
    r'kiraci\p{L}*(?=.*kira\p{L}*\s.*(?<!\p{L})odedi(?!\p{L}))|'
    r'(?:dollars?|bucks|euros?|pounds?|\d) came in';
final _cameToMe = _re(_toMe);
// Gelen şey para değil hesap, ceza ya da siparişse, para bir fiyatsa ("bana
// 500 liraya verdi") ya da kişi ödediğini söylüyorsa gelir değildir.
final _notToMe = _re(
  r"(?:elektrik|dogalgaz|su|internet|telefon)(?=\s+(?:bana|faturasi|odeme\p{L}*))|(?!\p{L}*(?:lira|tl)y)\p{L}{3,}(?:'?y[ae]|'[ae])(?=\s+[$€₺£]?\d)|bilet\p{L}* aldi[mk]|bos cikti|fatura\p{L}*|ceza\p{L}*|"
  r'hesa(?:p|bi)|hesap(?:lik)?|siparis\p{L}*|kargo\p{L}*|paket\p{L}*|vergi\p{L}*|borc(?:u|umu|unu)? cikardi|'
  r'(?:\d\s*)(?:lira|tl|dolar|euro)[^\s\p{L}\d]?y?[ae]|'
  r'the (?:bill|check|tab)|a (?:bill|fine|ticket)|(?:dollars?|euros?|pounds?|\d) (?:bill|fine|ticket)|'
  r'ode(?:dim|dik)|harca(?:dim|dik)|satin aldi[mk]|i paid|spent|bought',
);
bool _moneyToMe(String f, String raw) =>
    (_cameToMe.hasMatch(f) ||
        _paidMineMeaning(f, raw) == MoneyMeaning.income) &&
    !_notToMe.hasMatch(f);
final _earnedVerb = _re(
  r'kazan(?:dim|dik)|elime(?=.*gec(?:ti|mis))|(?!(?:\p{L}*market|elektrik|dogalgaz|su|internet|telefon|magaza|restoran|kasap|manav|firin)(?:lar|ler)?[dt][ae]n)\p{L}{2,}[^\s\p{L}\d]?[dt][ae]n(?=\s+geldi|.*(?:tl|lira|dolar|euro|avro|usd|eur|[$€₺]|para|odeme|kira|maas|havale|\d)\s+geldi)|earned|'
  // "made $200" kazançtır; "made a $200 payment", "made 20 cakes" değil.
  '(?<!\\p{L})made(?!.*$_payThing)(?=\\s+(?:(?:an?|extra|another|about|over|around|some|like)\\s+)*'
  r'(?:money|cash|profit|usd|eur|[$€₺£]|\d[\d.,]*k?\s*(?:tl|lira|usd|eur|dollars?|bucks|euros?|pounds?(?!\p{L}|\s+of)|quid)))|received|sold(?! (?:me|us|by|out)(?!\p{L}))|sattim|sattik|paid me|'
  // "a quarter of a million dollars landed".
  r'(?:dollars|euros|pounds|bucks|quid) (?:have |has )?(?:landed|came in|arrived)',
);
// ── Whose money: who acts and who receives ────────────────────────────────
//
// "my tenant sent the rent" is income, "saw my tenant and sent the rent" is
// an expense. The clause decides, not the words alone: the person in front of
// the payment verb acts, unless the sentence shows another subject. What is
// given or received has to be money. Where the words leave it open: asked.

final _amountAt = RegExp(r'[$€£₺]\s?\d|(?<![\p{L}\d])\d', unicode: true);

/// The words of [s] up to its first number; null without one.
String? _untilAmount(String s) {
  final at = s.indexOf(_amountAt);
  return at < 0 ? null : s.substring(0, at);
}

List<String> _wordsOf(String s) => [
  for (final m in RegExp(r"[\p{L}']+", unicode: true).allMatches(s)) m[0]!,
];

/// Every word of [s] is matched by [all] from end to end.
bool _onlyWords(String s, RegExp all) =>
    _wordsOf(s).every((w) => all.stringMatch(w) == w);

final _payer = _re(r'tenants?|clients?|customers?|employer|buyers?');
final _payerActs = _re(
  r'sent(?! (?:back|me back|(?:(?:me|the|an?|his|her|their) )*(?:invoice|bill)))|'
  r'transferred|wired|deposited|'
  r'paid (?:the |his |her |their )?(?:rent|invoice|bill|deposit)',
);
const _det =
    r'(?:my|our|the|an?|his|her|their|this|that|another|some|one|two|three)';
// "finally", "quickly"; not "Emily" or "family".
const _manner =
    r'(?!(?:family|assembly|emily|kelly|sally|billy|molly|polly|holly|lily|carly|ally|elly|willy|italy)(?!\p{L}))\p{L}+ly';
// "yesterday", "on monday", "2 days ago", "finally", in front of a clause.
final _whenBefore = RegExp(
  r'^\s*(?:(?:and|so|then|also|but|just|'
  '$_manner|'
  r'today|yesterday|tonight|'
  r'(?:(?:on|in|this|last|early|late)\s+)*(?:(?:mon|tues|wednes|thurs|fri|satur|sun)day|'
  r'morning|afternoon|evening|night|noon|week|weekend|month|year|january|february|'
  r'march|april|may|june|july|august|september|october|november|december)(?:\s+\d+(?:st|nd|rd|th)?)?|'
  r'\d+\s+(?:days?|weeks?|months?)\s+ago)(?:\s+|$))+',
  unicode: true,
);
final _adverbs = _re(
  r'has|have|had|just|also|already|then|again|even|now|today|yesterday|upstairs|'
  r'downstairs|abroad|\p{L}+ly',
);
// "in Berlin", "from Spain", "of mine", between the person and the verb.
final _placeWords = RegExp(
  r'(?<!\p{L})(?:(?:in|from|at)\s+(?:(?:the|last|this|my)\s+)?\p{L}+|of (?:mine|ours))(?!\p{L})',
  unicode: true,
);
// "I" or "we" in front of the verb: one's own payment.
final _selfActs = RegExp(
  r"(?<![\p{L}'])(?:i|we|i've|we've)\s+(?:(?:\p{L}+ly|just|also|already|then)\s+)?$",
  unicode: true,
);
// "client dinner paid the bill": what was paid for.
final _mealBetween = RegExp(
  r'^\s+(?:dinner|lunch|breakfast|brunch|drinks?|coffee|meal)\s+$',
);
final _meal = _re(r'dinner|lunch|breakfast|brunch|drinks?|coffee|meal');
// The end of a clause that names a person as its object or its company.
final _objectOf = RegExp(
  r"(?<!\p{L})(?:with|for|to|from|of|at|as|by|about|via|like|\p{L}{2,}ed|"
  r'saw|see|met|meet|took|take|told|had|got|gave|sent|paid|bought|brought|'
  r'drove|left|found|spoke|fed|taught|let|put|lent|sold|heard|knew|made|'
  r'into|onto|near|without|against|behind|beside|towards?|between|than|'
  r'rang|wrote|held|caught|beat|lost|forgot|chose|won)$|'
  r'^(?:thank|visit|call|email|text|help|remind)$',
  unicode: true,
);
// "after seeing", "ran into": the person that follows is its object. "after
// the meeting" is a time.
final _doingAtEnd = RegExp(
  r'(?<!(?<!\p{L})(?:the|an?|my|our|this|that|good) )(?<!\p{L})(?!(?:morning|evening|thing|nothing|something)$)\p{L}+ing$',
  unicode: true,
);
// "returning customer", "satisfied client": says which one, not what was done.
final _whichOne = _re(
  r'returning|existing|paying|recurring|ongoing|longstanding|wedding|consulting|coaching|'
  r'training|catering|cleaning|marketing|satisfied|retired|valued|delighted|married|red',
);
final _joins = _re('and|but|so|then|while|because');

/// Money a tenant, a client, an employer or a buyer sends: [income] when that
/// person is the one who acts, [ask] when the words leave it open, null when
/// the payment is not theirs. [raw] has the letters as written.
MoneyMeaning? _payerMeaning(String f, String raw) {
  MoneyMeaning? found;
  for (final act in _payerActs.allMatches(f)) {
    final named = _payer.allMatches(f.substring(0, act.start)).lastOrNull;
    if (named == null) continue;
    var one = _whoActs(
      f.substring(0, named.start).split(RegExp('[.,;:!]')).last,
      f.substring(named.end, act.start),
      raw.length == f.length ? raw.substring(named.end, act.start) : '',
    );
    // "my tenant sent the rent and lunch was 90 dollars": the amount belongs
    // to what comes after "and".
    final rest = _untilAmount(f.substring(act.end));
    if (one == MoneyMeaning.income &&
        rest != null &&
        (_joins.hasMatch(rest) || _namesThing(rest)) &&
        !_amountAt.hasMatch(f.substring(named.end, act.start))) {
      one = MoneyMeaning.ask;
    }
    if (one == MoneyMeaning.ask || (one == null && found != null)) {
      return MoneyMeaning.ask;
    }
    found = one ?? found;
  }
  return found;
}

/// What follows [clause] is the object of a verb or a preposition, not the one
/// who acts: "lunch with", "ran into", "after seeing".
bool _namesObject(String clause) =>
    _objectOf.hasMatch(clause) || _doingAtEnd.hasMatch(clause);

/// [before] stands in front of the named person, [between] in front of the
/// verb ([written]: the same words with their capitals).
MoneyMeaning? _whoActs(String before, String between, String written) {
  if (_selfActs.hasMatch(between)) return null;
  // What stands in front of the noun phrase of the person.
  final clause = before.replaceFirst(_whenBefore, '').trim();
  final dets = RegExp(
    '(?<!\\p{L})$_det(?!\\p{L})',
    unicode: true,
  ).allMatches(clause);
  final words = clause.split(' ');
  // Without "my" or "the" one word may belong to the person ("german client").
  // In "a call with client" the "a" belongs to the call.
  final outer =
      dets.isNotEmpty && !_prep.hasMatch(clause.substring(dets.last.end))
      ? clause.substring(0, dets.last.start).trim()
      : _namesObject(clause) && _whichOne.stringMatch(words.last) != words.last
      ? clause
      : words.take(words.length - 1).join(' ');
  final gap = between.replaceAll(_adverbs, ' ').replaceAll(_placeWords, ' ');

  final and = RegExp(r'^(.*)\sand\s(.*)$').firstMatch(' $gap ');
  if (and != null) {
    // "met my client and sent": the same "I" goes on; "my tenant called and
    // sent": open.
    return outer.isNotEmpty &&
            and[2]!.trim().isEmpty &&
            (and[1]!.trim().isEmpty ||
                RegExp(
                  r'^\s*(?:out|(?:to|for) (?:an? )?\p{L}+)\s*$',
                  unicode: true,
                ).hasMatch(and[1]!))
        ? null
        : MoneyMeaning.ask;
  }
  if (_mealBetween.hasMatch(between)) return null;
  if (gap.trim().isNotEmpty) {
    // "my client Maria sent": the person's name.
    final name = RegExp(
      r"^\s*\p{Lu}\p{Ll}+(?:\s+\p{Lu}\p{Ll}+)?\s*$",
      unicode: true,
    );
    final said = written
        .replaceAll(RegExp(_adverbs.pattern, unicode: true), ' ')
        .replaceAll(_placeWords, ' ');
    if (!name.hasMatch(said)) return MoneyMeaning.ask;
  }
  if (outer.isEmpty) {
    // "for my client", "to my tenant" at the start: "I" is left out.
    return MoneyMeaning.income;
  }
  if (RegExp(r'^(?:for|to)$').hasMatch(outer)) return null;
  final with_ = RegExp(
    r'^(?:(?:after|at|during|over) )?(?:an? |the )?(\p{L}+) with$',
    unicode: true,
  ).firstMatch(outer);
  if (with_ != null && _meal.hasMatch(with_[1]!)) return null;
  // "one of my clients".
  if (RegExp(r'^(?:one|some|two|three|both|all|another) of$').hasMatch(outer)) {
    return MoneyMeaning.income;
  }
  return _namesObject(outer) ||
          RegExp(
            r'(?<!\p{L})(?:with|between)(?!\p{L})',
            unicode: true,
          ).hasMatch(outer)
      ? MoneyMeaning.ask
      : MoneyMeaning.income;
}

// ── "got paid" ───────────────────────────────────────────────────────────

final _gotPaid = RegExp(
  r'(?<!\p{L})(?:got|been|was|were) paid(?! (?:for )?by me)(?!\p{L})',
  unicode: true,
);
final _selfBefore = RegExp(
  r"(?:^|(?<![\p{L}'])(?:i|we|i've|we've|have|and|then))$",
  unicode: true,
);
// Pay for one's work: its owner is the person unless named.
final _payHead = RegExp(
  r"(?<!'s (?:\p{L}+ )?)(?<!\p{L})(?:salary|wages?|paycheck|commission|bonus|"
  r'(?:my|our|(?:client|customer|tenant|freelance|last|first) )\s*(?:\p{L}+ )?(?:invoices?|fees?|work|job|gig))$',
  unicode: true,
);
final _billHead = RegExp(
  r'(?<!\p{L})(?:bills?|rent|tax(?:es)?|fees?|fines?|dues|insurance|mortgage|loan|tuition|tickets?)$',
  unicode: true,
);

/// Who got paid: the person, somebody else, or a bill (null).
MoneyMeaning? _paidMeaning(String f) {
  final m = _gotPaid.firstMatch(f);
  if (m == null) return null;
  // "the rent was paid by my tenant".
  final by = RegExp(
    '^\\s+by (?:$_det\\s+)?(?:\\p{L}+\\s+)?(\\p{L}+)',
    unicode: true,
  ).firstMatch(f.substring(m.end));
  if (by != null && _selfBefore.hasMatch(f.substring(0, m.start).trim())) {
    return MoneyMeaning.income;
  }
  if (by != null) {
    return _payer.hasMatch(by[0]!) ? MoneyMeaning.income : MoneyMeaning.ask;
  }
  final subject = f
      .substring(0, m.start)
      .split(RegExp('[.,;:!]'))
      .last
      .replaceFirst(_whenBefore, '')
      .replaceFirst(
        RegExp(
          r'^\s*(?:after|at|before|for|in|on)\s+(?:(?:my|the)\s+)?\p{L}+(?=\s*$|\s+(?:i|we)\s)',
          unicode: true,
        ),
        '',
      )
      .replaceFirst(
        RegExp(
          r'(?:\s+(?:has|just|finally|already|also|\p{L}+ly))+\s*$',
          unicode: true,
        ),
        '',
      )
      .trim();
  if (_selfBefore.hasMatch(subject) || _payHead.hasMatch(subject)) {
    final rest = _untilAmount(f.substring(m.end));
    return rest != null && _joins.hasMatch(rest)
        ? MoneyMeaning.ask
        : MoneyMeaning.income;
  }
  return _billHead.hasMatch(subject) && !_payer.hasMatch(subject)
      ? null
      : MoneyMeaning.ask;
}

// "client finally paid my invoice": the subject has to name somebody else.
final _paidMine = _re(
  r'paid (?:my|our) (?:invoice|salary|wages?|fee|commission)',
);
// Words that say nothing about who acts: "have", "already", "online".
final _notWho = _re(
  r"has|have|had|having|will|would|did|do|am|be|been|"
  r'just|also|already|then|again|even|now|still|soon|once|twice|always|both|all|too|well|instead|'
  r'yet|maybe|later|earlier|early|late|first|next|last|ago|online|offline|here|there|home|abroad|'
  r'outside|inside|upstairs|downstairs|myself|ourselves|themselves|himself|herself|'
  r'today|yesterday|tonight|tomorrow|good|hi|hey|hello|ok|okay|yes|yep|oh|done|'
  r'morning|afternoon|evening|night|noon|midday|midnight|lunchtime|weekend|'
  r'(?:mon|tues|wednes|thurs|fri|satur|sun)days?|january|february|march|april|may|june|july|'
  r'august|september|october|november|december|'
  '$_manner',
);
final _self = _re(r"i|we|i've|we've|ive|i'd|we'd|i'll|we'll");
final _selfAndOther = RegExp(
  r"^(?:me|myself|us) and (?:\p{L}+ ?){1,3}$|(?<!\p{L})and (?:me|i|myself|us)$",
  unicode: true,
);
final _prep = _re(
  r'at|in|on|with|by|via|from|for|to|after|before|during|over|through|near|without|of|into|'
  r'between|until|since|about|using|around|while',
);
final _detWord = _re(
  r'my|our|the|an?|his|her|their|this|that|another|some|one|two|three|your|its',
);
const _someoneWord = 'they|he|she|who|someone|somebody|everyone|everybody';
// Who pays for work, also without "my" or "the".
final _payingParty = _re(
  '$_someoneWord|'
  r'(?:tenant|client|customer|employer|buyer|boss|manager|landlord|publisher|sponsor|patient|student|'
  r'agency|company|studio|insurer|insurance|payroll|accounting|government|firm|office|brand)s?',
);
// "this time", "the other day".
final _timeNoun = _re(
  r'(?:time|day|moment|while|minute|hour|week|month|year|second|turn)s?',
);
// What one pays with or from, and people one shares a purse with: they are
// named in front of the verb without paying for work.
final _notAPayer = _re(
  r'(?:card|phone|app|account|wallet|savings?|money|cash|laptop|autopay|paypal|half|share|rest|amount|'
  r'wife|husband|partner|spouse|mom|mum|mother|dad|father|parents?|brother|sister|son|daughter|'
  r'family|grandma|grandpa|uncle|aunt|friend|roommate|flatmate|girlfriend|boyfriend)s?',
);

/// "paid my invoice": [income] when the subject names another person or a
/// company, [out] when it is one's own payment, [ask] when it stays open.
/// [raw] has the letters as written.
MoneyMeaning? _paidMineMeaning(String f, String raw) {
  final m = _paidMine.firstMatch(f);
  if (m == null) return null;
  var from = f.substring(0, m.start).lastIndexOf(RegExp('[.,;:!]')) + 1;
  from += _whenBefore.firstMatch(f.substring(from, m.start))?.end ?? 0;
  // "as agreed", "as promised".
  from +=
      RegExp(
        r'^\s*as [a-z]+ed(?=\s)',
      ).stringMatch(f.substring(from, m.start))?.length ??
      0;
  final clause = f.substring(from, m.start);
  bool isAll(RegExp r, String w) => r.stringMatch(w) == w;
  if (_selfAndOther.hasMatch(clause.replaceAll(_notWho, ' ').trim())) {
    return MoneyMeaning.out;
  }

  final said = [
    for (final w in RegExp(r"[\p{L}'’]+", unicode: true).allMatches(clause))
      (
        word: w[0]!,
        // A capital: a name, unless the sentence starts here.
        name:
            raw.length == f.length &&
            RegExp(r'^\p{Lu}', unicode: true).hasMatch(raw[from + w.start]),
        first: from + w.start == f.indexOf(RegExp(r'\S')),
      ),
  ];
  var join = said.lastIndexWhere((w) => isAll(_joins, w.word));
  // "heard that the client paid".
  final that = said.lastIndexWhere((w) => w.word == 'that');
  if (that > join && that > 0 && !isAll(_prep, said[that - 1].word)) {
    join = that;
  }
  final tail = said.take(0).toList();
  for (final w in said.skip(join + 1)) {
    if (!isAll(_notWho, w.word)) {
      tail.add(w);
    } else if (tail.isNotEmpty && isAll(_prep, tail.last.word)) {
      tail.removeLast(); // "at last", "before noon"
    }
  }
  if (tail.isEmpty) {
    // "went to the gym and paid": one's own; "my client called and paid": open.
    final earlier = said.take(join < 0 ? 0 : join);
    return earlier.any((w) => isAll(_payingParty, w.word)) &&
            !earlier.any((w) => isAll(_self, w.word))
        ? MoneyMeaning.ask
        : MoneyMeaning.out;
  }
  final words = [for (final w in tail) w.word];
  if (isAll(_self, words.last) ||
      (isAll(_self, words.first) && isAll(_prep, words[1]))) {
    return MoneyMeaning.out;
  }

  // The noun phrase in front of the verb and what stands before it.
  final det = words.lastIndexWhere((w) => isAll(_detWord, w));
  final prep = words.indexWhere((w) => isAll(_prep, w));
  // "before lunch"; "after Acme" is open.
  if (det < 0 && prep == 0 && words.length == 2) {
    return tail.last.name && _re('after|before|since|until').hasMatch(words[0])
        ? MoneyMeaning.ask
        : MoneyMeaning.out;
  }
  final start = det >= 0
      ? det
      : prep > 0 && isAll(_payingParty, words[prep - 1])
      ? prep -
            1 // "client from Berlin"
      : prep >= 0
      ? words.length -
            1 // "after lunch Acme"
      : 0; // "new client", "Studio North"
  final outer = words.take(start).toList();
  var phrase = tail.skip(det >= 0 ? det + 1 : start).toList();
  final inner = phrase.indexWhere((w) => isAll(_prep, w.word));
  if (inner > 0) {
    phrase = phrase.take(inner).toList();
    // "a call with Tom": not the call pays.
    if (!isAll(_payingParty, phrase.last.word)) return MoneyMeaning.ask;
  }
  if (phrase.isEmpty || inner == 0 || phrase.length > 3) {
    return MoneyMeaning.ask;
  }
  final head = phrase.last;

  if (outer.isNotEmpty) {
    if (outer.length == 1 && isAll(_prep, outer.first)) {
      // "at the gym", "with my card"; "at the gym Tom" is open.
      return phrase.length > 1 && (head.name || isAll(_payingParty, head.word))
          ? MoneyMeaning.ask
          : MoneyMeaning.out;
    }
    final some = RegExp(r'^(?:one|some|two|three|another) of$');
    // "after lunch", "before the meeting": when it was.
    final when =
        isAll(_prep, outer.first) &&
        outer.length <= 3 &&
        !isAll(_prep, outer.last) &&
        !_namesObject(outer.join(' ')) &&
        (outer.length == 2 || isAll(_detWord, outer[1]));
    if (!when && !some.hasMatch(outer.join(' '))) return MoneyMeaning.ask;
  }
  if (isAll(_timeNoun, head.word)) return MoneyMeaning.out;
  if (isAll(_notAPayer, head.word)) return MoneyMeaning.ask;
  if (det >= 0) return MoneyMeaning.income;
  final before = [for (final w in phrase.take(phrase.length - 1)) w.word];
  // "he paid my fee": as a favour or for work.
  if (_re(_someoneWord).hasMatch(head.word) && m[0]!.endsWith('fee')) {
    return MoneyMeaning.ask;
  }
  if (isAll(_payingParty, head.word)) {
    return !_namesObject(before.join(' ')) || isAll(_whichOne, before.last)
        ? MoneyMeaning.income
        : MoneyMeaning.ask;
  }
  // "Acme", "Studio North". The capital of the first word proves little: a
  // fee is mostly paid, an invoice is mostly received.
  return phrase.every((w) => w.name && !_namesObject(w.word)) &&
          (!head.first || !m[0]!.endsWith('fee'))
      ? MoneyMeaning.income
      : MoneyMeaning.ask;
}

// ── What is given: money, or a thing with a price ────────────────────────

final _moneyNoun = _re(
  r'money|cash|payments?|payouts?|checks?|cheques?|deposits?|refunds?|rebate|rent|salary|pay|'
  r'wages?|paycheck|allowance|bonus(?:es)?|tips?|dividends?|commissions?|royalt\p{L}+|'
  r'grants?|scholarship|stipend|pension|reimbursement|compensation|settlement|'
  r'prize|winnings|advance|transfer|income|interest|cashback|fees?|donations?|'
  r'inheritance|profit|share|price|amount|half|balance|remainder|earnings|dollars|bucks|euros|pounds|usd|eur|gbp',
);
final _received = _re(
  r'received|(?:made|handed|mailed|gave|sent|tipped|wired|transferred|slipped|brought) me(?: in)?',
);
final _beforeSum = _re(
  r'an?|the|my|our|his|her|their|about|around|over|almost|nearly|another|extra|back|'
  r'me|us|total|just|only|exactly|some|like|today|yesterday|tonight|now|again|\p{L}+ly',
);

/// "received groceries 80 dollars", "gave me a haircut 30 dollars": the thing
/// received is named and is no money, so the number is a price as well.
bool _receivedThing(String f) {
  final m = _received.firstMatch(f);
  if (m == null) return false;
  final rest = _untilAmount(f.substring(m.end));
  return rest != null && _namesThing(rest);
}

/// The words between a verb of giving and the amount name what was given, and
/// it is no money: "groceries", "me to a course".
bool _namesThing(String rest) {
  if (RegExp(r'^\s*me to(?!\p{L})', unicode: true).hasMatch(rest)) return true;
  final thing = rest
      .split(
        RegExp(
          r'[.,;:!]|(?<!\p{L})(?:from|for|on|in|at|by|as|after|with|to|through|via|this|last)(?!\p{L})',
          unicode: true,
        ),
      )
      .first
      .replaceAll(_beforeSum, ' ')
      .trim();
  return thing.isNotEmpty && !_moneyNoun.hasMatch(_wordsOf(thing).last);
}

// "salary for the nanny": paid to somebody; "salary for december" is not.
final _payFor = _re(
  r'(?:salary|wages?|paycheck) (?:for|to|of) (?!(?:(?:the|my|this|last|a|new|\d+) )*(?:\p{L}+ )?(?:job|work|shift|gig|month|week|year|weeks|days|hours|'
  r'january|february|march|april|may|june|july|august|september|october|november|december)(?!\p{L}))\p{L}+',
);
// "bakıcıya maaş", "bakıcı için maaş"; not "kasım için maaş".
final _payForTr = _re(
  r"(?:(?!(?:bankaya|hesabina|kartina)(?!\p{L}))\p{L}{3,}'?[yn][ae]|"
  r'(?!(?:ay|ayi|is|isim|hafta|yil|ocak|subat|mart|nisan|mayis|haziran|temmuz|agustos|eylul|ekim|kasim|aralik) )\p{L}+ icin) '
  r'maas\p{L}*',
);
// "made me 200 dollars poorer".
final _poorer = _re(
  r'\d (?:\p{L}+ )?(?:poorer|short|down|lighter|in the hole)',
);

// ── Turkish: the verb stands at the end, its object right before it ───────

const _payerNames =
    r'(?:kiraci|musteri|alici|isveren|patron|sirket)(?:m|im|miz|imiz|si|ler|lar|leri|lari)?';
final _payerTr = _re(
  '$_payerNames(?= .*(?<!\\p{L})(?<!fatura |faturayi |faturasini )'
  '(?:gonderdi|yatirdi|yolladi|havale etti|verdi)(?!\\p{L}))',
);
final _givesTr = _re('gonderdi|yatirdi|yolladi|havale etti|verdi');
const _moneyTr =
    r'(?:para|kira|odeme|maas|avans|prim|ikramiye|harcli|ucret|depozito|kapora|aidat|'
    r'havale|eft|komisyon|bahsis|faiz|temettu|iade|burs|tazminat|nafaka|destek|yardim|'
    r'alaca[kg]|hakedis|mesai|kazanc|gelir|telif|taksit|bakiye|borc|kar pay|odul|yevmiye|kalan|yari|pesinat|tutar|bedel)\p{L}*|cek|ceki';
const _smallTr =
    r"(?:tl|lira|dolar|euro|avro|sterlin|usd|eur|gbp|try)\p{L}*|bana|bize|hesabima|hesabimiza|"
    r'cebime|kartima|bankaya|bankadan|bugun|dun|simdi|sabah|aksam|ogle\p{L}*|gece|bu|gecen|hafta|ay|yil|ayi|ayin|'
    r'nihayet|sonunda|hemen|yine|gene|de|da|ve|tam|toplam|yaklasik|net|bin|milyon|yarim|'
    r'pazartesi|sali|carsamba|persembe|cuma|cumartesi|pazar|geldi|yatti|gecti|'
    r'ocak|subat|mart|nisan|mayis|haziran|temmuz|agustos|eylul|ekim|kasim|aralik';
final _moneyWordsTr = _re('$_moneyTr|$_smallTr');
final _smallWordsTr = _re(_smallTr);
// "kuryeye", "çaycıya": given to somebody else.
final _toOtherTr = _re(
  r"(?!(?:bankaya|hesabina|nihayet|kartina)(?!\p{L}))\p{L}{3,}'?[yn][ae]",
);

/// The same for "müşteri 850 euro gönderdi", "patron arabayı servise
/// yolladı".
MoneyMeaning? _payerMeaningTr(String f) {
  final who = _payerTr.firstMatch(f);
  if (who == null) return null;
  final act = _givesTr.allMatches(f, who.end).first;
  final between = f.substring(who.end, act.start);
  final objects = [
    for (final w in _wordsOf(between))
      if (_smallWordsTr.stringMatch(w) != w) w,
  ];
  final sumBefore = _amountAt.hasMatch(between);
  if (_re(_notTheOne).hasMatch(between) ||
      objects.any(
        (w) =>
            _toOtherTr.stringMatch(w) == w && _re(_moneyTr).stringMatch(w) != w,
      )) {
    return MoneyMeaning.ask;
  }
  // The last word that says something is the object.
  final money =
      sumBefore ||
      objects.isEmpty ||
      _re(_moneyTr).stringMatch(objects.last) == objects.last;
  final after = sumBefore ? '' : _untilAmount(f.substring(act.end)) ?? '';
  return money && _onlyWords(after, _moneyWordsTr)
      ? MoneyMeaning.income
      : MoneyMeaning.ask;
}

// "eczaneden ilaç 300 lira geldi", "yemek bana 500 lira geldi": a price as
// well as money that came in.
final _cameTr = RegExp(
  r"(?<!\p{L})(\p{L}{2,}?)('?[dt][ae]n)\s+((?:[\p{L}']+\s+)*?)(?=[$€₺]?\s?\d.*\sgeldi(?!\p{L}))",
  unicode: true,
);
final _gaveMeTr = _re(
  r'(?:bana|bize)(?<what>(?:\s+\p{L}+)+)\s+(?:verdi|gonderdi|yolladi)',
);
final _toMeTrSum = RegExp(
  r'(?<!\p{L})((?:\p{L}+\s+)*)bana\s+(?=[$€₺]?\s?\d.*\s(?:geldi|girdi)(?!\p{L}))',
  unicode: true,
);
// "annemden", "arkadaşımdan", "Ayşe'den", "devletten": who gives money, not
// who sells.
final _giverTr = _re(
  '(?:$_relative|$_payerNames|devlet|banka|okul|universite|belediye|sgk|is|'
  r'kurum|vakif|sigorta|borsa|icra|mahkeme|\p{L}{3,}[iu]m(?:iz)?)',
);
final _costTr = _re(
  r'masraf\p{L}*|hesap|fatura\p{L}*|gider\p{L}*|ceza\p{L}*|borc\p{L}*|tamir\p{L}*|vergi\p{L}*|aidat\p{L}*|taksit\p{L}*',
);
bool _pricedThing(String f) {
  final from = _cameTr.firstMatch(f);
  if (from != null) {
    final payer = _re(_payerNames).stringMatch(from[1]!) == from[1];
    final things = [
      for (final w in _wordsOf(from[3]!))
        if (_smallWordsTr.stringMatch(w) != w) w,
    ];
    if (things.isEmpty) return false;
    if (!payer && _costTr.hasMatch(things.last)) return true;
    return _re(_moneyTr).stringMatch(things.last) != things.last &&
        _giverTr.stringMatch(from[1]!) != from[1];
  }
  // "babam bana kazak gönderdi 200 lira": what was given stands before the
  // verb.
  final gave = _gaveMeTr.firstMatch(f);
  if (gave != null) {
    final what = [
      for (final w in _wordsOf(gave.namedGroup('what')!))
        if (_smallWordsTr.stringMatch(w) != w) w,
    ];
    return what.isNotEmpty && _re(_moneyTr).stringMatch(what.last) != what.last;
  }
  final me = _toMeTrSum.firstMatch(f);
  if (me == null) return false;
  final what = [
    for (final w in _wordsOf(me[1]!))
      if (_moneyWordsTr.stringMatch(w) != w) w,
  ];
  return what.isNotEmpty &&
      !what.last.endsWith('den') &&
      !what.last.endsWith('dan') &&
      !what.last.endsWith('ten') &&
      !what.last.endsWith('tan') &&
      _re('(?:$_relative|$_payerNames)').stringMatch(what.last) != what.last;
}

// ── One's own payment beside money that came in ──────────────────────────

// "got paid and spent 80 dollars", "paid the nanny her salary": whose the
// amount is, is open.
final _ownSpend = _re(
  r'spent|bought|(?:(?<=^\s*)|(?<=(?<![\p{L}])(?:i|we|and|then) (?:\p{L}+ly |just |also |already )?))paid(?! (?:me|off|out|back)(?!\p{L}))|'
  r'harca(?:dim|dik)|ode(?:dim|dik)|satin aldi[mk]|(?:maas|ucret)\p{L}* verdi[mk]|income tax|gelir vergi\p{L}*',
);
// "got my cleaner a bonus": given, not received.
final _gotFor = _re(
  r'got (?:my|the|our|his|her) \p{L}+ (?:an?|the|some)(?= (?:\p{L}+ )?(?:bonus|tip|refund|allowance))',
);

final _cameIn = _re(
  r'yatti|geldi|aldim|yatirildi|gecti|(?:lira|dolar|euro)y?[dt][iu]|'
  r'came in|arrived|landed|hit|got|received|deposited|in(?=\s*(?:[.!,]|$))|today',
);
// Bahşişi veren: "got a haircut and left a tip".
final _gave = _re(
  r'left|tipped|gave(?! me)|paid(?! me)|ver(?:dim|dik)|birak(?:tim|tik)',
);
final _paymentMoved = _re(
  r'(?:rent|payment|invoice)s? (?:cleared|came through|came in|arrived|landed)',
);
final _orderCame = _re(r'(?:siparis|kargo|paket)\p{L}*(?=.*geldi)');
// Açıkça ödendiği söylenen parada anlamı değiştirmeyen sözler:
// "trafik cezasını ödedim", "kirayı yatırdım bu ay".
final _mildDoubt = _re(
  r'ceza\p{L}*|fines?|hesa[pb]\p{L}*|account|'
  r'indirim\p{L}*|discount|kampanya\p{L}*|aylik|yillik|haftalik|monthly|yearly|weekly',
);
final _thisPeriod = _re(r'bu (?:ay|hafta)|this (?:month|week)');
final _owed = _re(_owedThing);
// Kendi hesabına yatırdığı para harcama da gelir de sayılmaz.
final _ownAccount = _re(r'hesabima|into my (?:\p{L}+ )?account');
// Ödenmiş parada sınır değil yer, zaman ya da neden: "eve kadar taksi 180 lira
// ödedim", "paid $15 for parking until 6pm". "500 lira kadar" ise yaklaşıktır.
final _paidLimit = _re(
  r'(?<!(?:lira|tl|dolar|euro|\d)\p{L}*\s)kadar|until|due|islem\p{L}*|vade\p{L}*',
);
final _clearlyPaid = _re(
  r'harca(?:dim|dik)|ode(?:dim|dik|ndi)|yatirdim|cebimden|benden|'
  r'spent|bought|(?<!(?:got|been|was|get) )paid(?! (?:me|off|out))',
);
final _refund = _re(r'iade\p{L}*|refund\p{L}*');
final _refundCame = _re(
  r'iade\p{L}*(?=.*(?:geldi|yatti|aldim))|(?:received|got)(?=.*refund)|'
  r'refund\p{L}*(?=.*(?:came|landed|arrived|hit))',
);
// "deterjan şampuan falan 390₺": sayılan şeylerin sonu, tutarın değil.
final _listEnd = RegExp(
  r'(?<=\p{L}\s)(?:falan|filan)(?=\s+[$€₺£]?\d)',
  unicode: true,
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
  r'haftalik|raised|bakiye\p{L}*|balance|hesa[pb]\p{L}*|islem\p{L}*|account|dustu|'
  // Son gün: ödenmiş para değil, sınırdır ("ayın 28'ine kadar").
  r'kadar|until|due|son odeme\p{L}*|son gun\p{L}*|vade\p{L}*|deadline|'
  r'each|tanesi|kilosu|litresi|around|about|roughly|yaklasik|civari|falan|'
  r'or|ya da|veya',
);
// Prim, burs, bahşiş: alındıysa gelirdir, verildiyse gider.
final _incomeThing = _re(
  r'prim|ikramiye|avans|hakedis|gelir(?:im|i|imiz|ler|leri)?|(?:cash |salary )?advance|burs|harclik|bahsis|yevmiye|temettu|komisyon|bonus|tips?|allowance|'
  r'dividends?|scholarship|commission|pensions?|emekli\s+maas\p{L}*',
);
final _gotIt = _re(
  r'aldim|aldik|geldi|yatti|got|received|came in|landed|arrived|'
  r'in(?=\s*(?:[.!,]|today|$))',
);
// Para gönderme uygulaması tek başına yön söylemez: "venmo 45 dollars Jess".
final _payApp = _re(r"venmo\p{L}*|zelle\p{L}*|paypal|cash ?app|papara|revolut");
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
// "saw a couch for $900": seen, not bought. A film or a doctor is seen for
// money.
final _onlySeen = _re(
  r'(?:saw|spotted|noticed|(?:was |were )?look(?:ed|ing) at|gordum|gorduk|goz attim)'
  r'(?!.*(?<!\p{L})(?:movie|film|show|play|concert|musical|game|match|doctor|dentist|vet|therapist|'
  r'physio|opera|ballet|exhibit\p{L}*|specialist|filmi?|mac|konser\p{L}*|tiyatro\p{L}*|oyun\p{L}*|doktor\p{L}*|disci\p{L}*)(?!\p{L}))',
);
final _usual = _re(
  r'averag(?:e|es|ed|ing)|typically|usually|normally|ortalama\p{L}*|genelde|genellikle',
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

// Alma planı: "we need to buy", "almamız lazım", "almayı düşünüyoruz".
final _buyPlan = _re(
  r'(?:need|needs|have|has|want|wants|going|plan|planning|hoping|hope|would like) to '
  r'(?:\p{L}+ )?(?:buy|get|order|replace|paint|repair|fix|book|renew)|'
  r"(?:should|must|will|might|gonna|i'll|we'll) (?:\p{L}+ )?(?:buy|order|replace|book|renew)|"
  r'(?:al|yaptir|degistir|yenile)(?:mam|mamiz|mem|memiz) (?:lazim|gerek|gerekiyor)|'
  r'(?:al|yaptir|degistir|yenile)(?:acag|eceg)\p{L}+|(?:al|yaptir)mali(?:yim|yiz)?|'
  r'(?:al|yaptir|degistir|yenile)m[ae]yi (?:dusunuyor|planliyor|istiyor)\p{L}*',
);

// Tahmini ya da planlanan şeyi ("a good one", "iyisi") söyleyen, yeni bir şey
// adı vermeyen sözler.
final _guessWords = _re(
  'about|around|probably|maybe|perhaps|roughly|approximately|like|some|or so|'
  'at least|at most|up to|it|will|would|should|might|be|cost|for|'
  'yaklasik|asagi yukari|belki|herhalde|tahminen|muhtemelen|civari\\p{L}*|'
  'falan|filan|kadar|gibi|en az|en fazla|tutar|eder|olur|bin|milyon|'
  'the|a|an|is|are|they|new|good|decent|nice|cheap\\p{L}*|ones?|quote|'
  'estimate|price|bir|yeni\\p{L}*|iyi\\p{L}*|guzel\\p{L}*|ucuz\\p{L}*|fiyati',
);

/// Tutardan ÖNCE söylenen alma planı ("we need to buy a fridge, … 800
/// dollars") tahmini tutarı harcama olmaktan çıkarır. Neye verildiğini kendi
/// söyleyen tutar ("need to buy milk, lunch 12 dollars") ayrı bir harcamadır:
/// plan onu silmez.
bool capturePlanDenies(String before, String moneyPart) {
  final plan = captureFold(before);
  if (!_buyPlan.hasMatch(plan)) return false;
  var rest = captureFold(moneyPart).replaceAll(_guessWords, ' ');
  // Planda adı geçen şeyin fiyatı da plandır: "tires …, new tires 600".
  for (final word in RegExp(r'\p{L}{4,}', unicode: true).allMatches(plan)) {
    rest = rest.replaceAll(_re(RegExp.escape(word[0]!)), ' ');
  }
  return _things(rest) == 0;
}

/// Alma planından hemen sonra ödendiği söylenmeyen tutar ("need to buy milk,
/// lunch \$12"): harcama olabilir, planın fiyatı da. Silinmez, sorulur.
bool capturePlanClouds(String before, String moneyPart) =>
    (_buyPlan.hasMatch(captureFold(before)) ||
        // "Venmo, me and Rachel, \$25": yönü önceki parça da söylemiyor.
        _payApp.hasMatch(captureFold(before))) &&
    !_paidVerb.hasMatch(captureFold(moneyPart));

/// Bir parçadaki para sözünün anlamı.
enum MoneyMeaning { out, income, ask, none }

/// [raw] para içeriyor; gider mi, gelir mi, sorulmalı mı? [incomeWord]:
/// gelir sözcüğü ("maaş", "income") geçiyor.
MoneyMeaning captureMoneyMeaning(
  String raw, {
  required bool incomeWord,
  String? languageCode,
}) {
  final f = _foldFor(raw, languageCode);
  if (_signedMoney.hasMatch(f)) return MoneyMeaning.ask;
  if (_onlySeen.hasMatch(f) && !_paidVerb.hasMatch(f)) return MoneyMeaning.ask;
  final payer = _payerMeaning(f, raw) ?? _payerMeaningTr(f);
  final gotPaid = _paidMeaning(f);
  final earned =
      _earnedVerb.hasMatch(f) ||
      _moneyToMe(f, raw) ||
      payer == MoneyMeaning.income ||
      gotPaid == MoneyMeaning.income;
  if (payer == MoneyMeaning.ask ||
      _paidMineMeaning(f, raw) == MoneyMeaning.ask ||
      (!earned && gotPaid == MoneyMeaning.ask) ||
      ((earned || incomeWord) &&
          (_ownSpend.hasMatch(f) ||
              _pricedThing(f) ||
              _receivedThing(f) ||
              _poorer.hasMatch(f) ||
              _payFor.hasMatch(f) ||
              _payForTr.hasMatch(f))) ||
      // "a friend sent me 50 dollars for the tickets I bought".
      (_ownSpend.hasMatch(f) && _re('(?:gave|sent) me').hasMatch(f)) ||
      _gotFor.hasMatch(f)) {
    return MoneyMeaning.ask;
  }
  final paid = _paidVerb.hasMatch(f);
  if (_priceFact.hasMatch(f)) {
    return earned || paid ? MoneyMeaning.ask : MoneyMeaning.none;
  }
  if (_usual.hasMatch(f) && (languageCode == null || !_foreign(languageCode))) {
    // "average rent is $2000" bilgidir; "average burger $9" bir alışveriş olabilir.
    return _states.hasMatch(f) && !earned && !paid
        ? MoneyMeaning.none
        : MoneyMeaning.ask;
  }
  final clearly = _clearlyPaid.hasMatch(f);
  var doubt = f.replaceAll(_listEnd, ' ');
  if ((clearly && !_ownAccount.hasMatch(f)) || earned) {
    doubt = doubt.replaceAll(_mildDoubt, ' ');
    // "bu ay kirayı yatırdım" bugündür; "bu ay toplam 5000 harcadım" bir ayın
    // toplamı: gün açık.
    if (_owed.hasMatch(f) && !_sum.hasMatch(f)) {
      doubt = doubt.replaceAll(_thisPeriod, ' ');
    }
  }
  if (clearly || _re('verdim|aldim').hasMatch(f)) {
    doubt = doubt.replaceAll(_paidLimit, ' ');
  }
  if (_refundCame.hasMatch(f) &&
      !clearly &&
      !_moneyDoubt.hasMatch(doubt.replaceAll(_refund, ' '))) {
    return MoneyMeaning.income;
  }
  if (_moneyDoubt.hasMatch(doubt) || _wholeYear.hasMatch(f)) {
    return MoneyMeaning.ask;
  }
  if (_sum.hasMatch(f) && !paid) return MoneyMeaning.ask;
  if (_payApp.hasMatch(f) && !paid && !earned) return MoneyMeaning.ask;
  if (_states.hasMatch(f) && !paid && !earned) return MoneyMeaning.ask;
  if (_someones.hasMatch(f) && !paid && !earned) return MoneyMeaning.ask;
  if (_incomeThing.hasMatch(f) && !earned) {
    if (_gotIt.hasMatch(f) && !_gave.hasMatch(f)) return MoneyMeaning.income;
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
  if (_orderCame.hasMatch(f)) return MoneyMeaning.out;
  // "garson bana 450 liralık hesap verdi", "my car payment cleared": sorulur.
  if (!paid && (_cameToMe.hasMatch(f) || _paymentMoved.hasMatch(f))) {
    return MoneyMeaning.ask;
  }
  if (!paid && _re(r'got|geldi|yatti').hasMatch(f)) return MoneyMeaning.ask;
  if (paid) {
    final took = _tookOnly.hasMatch(f) && _things(f) <= 1;
    return took ? MoneyMeaning.ask : MoneyMeaning.out;
  }
  if (_otherMoneyVerb.hasMatch(f) || _re('made').hasMatch(f)) {
    return MoneyMeaning.ask;
  }
  if (_unitPrice.hasMatch(f)) return MoneyMeaning.ask;
  // Fiilsiz kısa söz ("market 850 tl"): en çok dört sözcük.
  final words = _things(f);
  // Neye verildiği söylenmeyen çıplak tutar ("350 TL") yön de söylemez.
  if (words == 0) return MoneyMeaning.ask;
  // Fiiller TR/EN: başka dilde uzun cümle bilinmeyen fiil sayılmaz.
  final foreign = _foreign(languageCode);
  return words <= 4 || foreign ? MoneyMeaning.out : MoneyMeaning.ask;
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
  'dollar',
  'bucks',
  'euros',
  'pounds',
  'quid',
  'kurus',
  'and',
  've',
  'with',
  'of',
  'to',
  'in',
  'from',
  'my',
  'a',
  'an',
  'new',
  'bir',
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
  r'ode(?:dim|dik|ndi)|yatir(?:dim|dik)|kapat(?:tim|tik)|hallet(?:tim|tik)|'
  r'paid|payed|settled|cleared|took care of|charged',
);

/// "settled the electricity bill", "faturayı hallettim": yapılmış iş.
bool captureBillSettled(String raw) => _billSettled.hasMatch(
  captureFold(raw).replaceAll(RegExp(r'\bto be paid\b|\bunpaid\b'), ' '),
);
final _billSettled = _re(
  r'ode(?:dim|dik|ndi)|yatir(?:dim|dik)|kapat(?:tim|tik)|hallet(?:tim|tik)|'
  r'paid|payed|settled|cleared|took care of|charged|sorted|handled|dealt with|'
  r'cancel(?:led|ed)|disputed|called|aradim|sordum|itiraz ettim',
);

/// "has to be paid", "not paid yet": fatura hâlâ bekliyor.
bool capturePaid(String raw) {
  final f = captureFold(raw);
  return _billPaid.hasMatch(f) && !_plan.hasMatch(f) && !_negated.hasMatch(f);
}

/// Olmuş bir toplantı/randevu ("90 dakika toplantı yaptım", "the meeting
/// lasted 90 min") gelecek randevu değildir.
final _met = _re(
  r'yaptim|yaptik|vardi|gittim|gittik|gectim|gecti|surdu|bitti|ciktim|katildim|'
  r'lasted|went|(?:was|were)(?! (?:moved|rescheduled|changed|postponed|pushed|set|scheduled|booked))|had(?! to)|finished|attended|took|ended|ran',
);
bool captureMeetingOver(String raw) => _met.hasMatch(captureFold(raw));

/// Ödeme günü söylenen, henüz ödenmemiş para: fatura gibi izlenir.
final _due = _re(
  r'odeme(?:m|miz|si)? var|(?:kira|aidat|taksit|kredi|abonelik|fatura)\p{L}*'
  r'(?:(?!\s*[;.])[^;]){0,24}\s(?:odeyecegim|odenecek|odemem gerek|var)|'
  r'(?:rent|payment|instal?lment|subscription)\s+(?:is\s+)?due|'
  // "council tax £120 due 31 December", "aidat 1500 lira ayın 28'ine kadar".
  '(?:$_owedThing)(?=.*(?<!\\p{L})(?:$_lastDay)(?!\\p{L}))|'
  '(?:$_lastDay)(?=.*(?<!\\p{L})(?:$_owedThing)(?!\\p{L}))',
);
const _lastDay =
    r'due|deadline|payable|last day|(?:must|has to|needs? to) be paid|'
    r'son odeme|son gun\p{L}*|son tarih\p{L}*|vade\p{L}*|en gec|'
    // "20 Aralık'a kadar" son gündür, "100 lira kadar" yaklaşık.
    r'(?<!(?:lira|tl|dolar|euro|kilo|saat|\d)\p{L}*\s)kadar|doluyor|'
    r'dolacak|yatmali|odenmeli';
const _owedThing =
    r'bills?|fatura\p{L}*|rent|tax(?:es)?(?! returns?)|mortgage|insurance|premium|tuition|loan|dues|fees?|'
    r'(?:car|loan|card|credit card|house) payment|credit card|membership|'
    r'kira(?:m|mi|miz|si|sini|yi|ya|nin|lar)?|aidat\p{L}*|taksi(?:t|d)\p{L}*|vergi\p{L}*|sigorta\p{L}*|prim(?:i|im|imi|ini)?|'
    r'borc\p{L}*|kredi\p{L}*|abonelik\p{L}*|harc(?:i|im|imi|ini)?|okul ucreti|'
    r'ekstre\p{L}*|kasko\p{L}*|dogalgaz\p{L}*|elektrik(?! supurge)|electricity|utilities';
bool capturePaymentDue(String raw, {String? languageCode}) =>
    _due.hasMatch(_foldFor(raw, languageCode));

// ── Ölçümler ─────────────────────────────────────────────────────────────

final _drank = _re(
  r'ic(?:tim|tik|misim|iyorum)|icip(?=\s*(?:[.,!]|$|(?:cik|git|gel|uyu|yat|otur|kalk|devam)))|icildi(?=\s+bugun)|bitirdim|devirdim|yuvarladim|yudumladim|(?:bardak|sise|surahi|fincan|kafaya)\p{L}*(?=.*(?<!\p{L})diktim)|'
  r'down(?=\s*(?:[.,!]|$|since|so far|today|already))|in me|'
  r'sipped|gulped|knocked back|(?:emptied|drained)(?!.* from )(?=.*(?:glass|bottle|cup|mug))|'
  r'drank|drunk|drinking|had|finished|downed|chugged',
);
bool captureDrank(String raw) => _drank.hasMatch(captureFold(raw));

final _otherDrink = _re(
  r'sut|ayran|kola|soda|meyve suyu|(?<!(?:litre|lt|ml|bardak|sise)\s)suyu|corba|bira|sarap|hap|ilac|'
  r'milk|juice|soda|beer|wine|soup|cola|coke|pills?|bottle of wine',
);
// "a glass of water with my pills": içilen yine sudur.
final _withPills = _re(
  r'with (?:my |the |some )?(?:\p{L}+ )?(?:pills?|meds?|medicine|vitamins?)|'
  r'(?:hap|ilac)\p{L}* (?:ile|birlikte)|(?:hap|ilac)\p{L}*l[ae]',
);
bool captureOtherDrink(String raw) =>
    _otherDrink.hasMatch(captureFold(raw).replaceAll(_withPills, ' '));

final _didSport = _re(
  r'yuru(?:dum|duk|yus\p{L}*)|kos(?:tum|tuk|u\p{L}*)|yuz(?:dum|duk|me)|'
  r'yap(?:tim|tik)|git(?:tim|tik)|calis(?:tim|tik)|sur(?:dum|duk)|bitirdim|'
  r'ter doktum|zipla(?:dim|dik)|kulac attim|dayandim|devirdim|dans et(?:tim|tik)|cek(?:tim|tik)|oynadik|'
  r'danced|skated|climbed|stretched|strolled|paddled|surfed|skied|logged|clocked|'
  r'ran|walked|swam|bindim|oynadim|atladim|played|did|biked|cycled|jogged|hiked|rowed|trained|lifted|'
  r'worked out|worked on|exercised|went|finished|had|completed|got in|done',
);
bool captureDidSport(String raw) => _didSport.hasMatch(captureFold(raw));

/// Süre spora değil yola ya da beklemeye ait: "drove 30 minutes to the gym".
/// "gittim" ve "went" burada sporu kanıtlamaz.
final _onTheWay = _re(
  r'drove|drive|driving|commut\p{L}*|waited|waiting|traffic|bus|uber|taxi|'
  r'took me|to get to|got to|to reach|'
  r'arabayla|otobusle|taksiyle|metroyla|bekledim|trafik\p{L}*|yolda|yol|'
  r'vardim|ulastim|talked|spoke|konustum|gitmek',
);
final _surelySport = _re(
  r'yuru(?:dum|duk)|kos(?:tum|tuk)|yuz(?:dum|duk)|yap(?:tim|tik)|calis(?:tim|tik)|'
  r'ran|walked|swam|played|biked|cycled|jogged|hiked|rowed|trained|lifted|'
  r'worked out|exercised|danced|skated|climbed|stretched|strolled',
);
bool captureSurelySport(String raw) => _surelySport.hasMatch(captureFold(raw));
bool captureOnTheWay(String raw) => _onTheWay.hasMatch(captureFold(raw));

/// Uykunun kişinin kendi uykusu olduğu söyleniyor ("adults need 8 hours of
/// sleep" değil).
final _slept = _re(
  r'kestir(?:dim|dik)|sizdim|napped|dozed|snoozed|overslept|out cold|caught|'
  r'uyudum|uyuduk|uyuyabildim|uyumus(?:um|tum)|uyuyakal\p{L}*|uyku (?:cektim|aldim)|uyuyup|managed|slept|asleep|got|had|(?:managed|able) to sleep',
);
bool captureSlept(String raw) => _slept.hasMatch(captureFold(raw));

/// Adımları atan söyleniyor ("the recipe has 5 steps" değil).
final _stepped = _re(
  r'at(?:tim|tik|mis|misim)|yurudum|yuruduk|yaptim|tamamladim|ulastim|bitirdim|'
  r'gectim|cikardim|cikti|devirdim|saymis|saydi|gave me|counted|did|done|walked|took|hit|got|reached|made|logged|clocked|'
  r'managed|finished|completed',
);

/// Adımı kullanıcının kendi aygıtı saydı ("telefon 2.940 adım saymış").
final _device = _re(
  r'telefon\p{L}*|saat(?:im|e|in)|bileklik\p{L}*|adimsayar\p{L}*|'
  r'phone|watch|fitbit|pedometer|tracker|garmin',
);
bool captureDeviceCounted(String raw) {
  final f = captureFold(raw);
  // "kardeşimin telefonu", "Tom's phone", "sanırım telefonum …": sayılmaz.
  return _device.hasMatch(f) &&
      !_hedged.hasMatch(f) &&
      !_someones.hasMatch(f) &&
      !_othersDevice.hasMatch(f);
}

bool captureOthersDevice(String raw) =>
    _othersDevice.hasMatch(captureFold(raw));
final _othersDevice = _re(
  r"\p{L}+'s (?:phone|watch|fitbit|tracker|garmin)|(?:his|her|their) (?:phone|watch|fitbit|tracker)|"
  r"\p{L}+'?n?[iu]n (?:telefonu|saati|bilekligi|adimsayari)",
);

/// "annemin kirası", "my brother's rent": başkasının borcu olabilir.
bool captureSomeoneElses(String raw) => _someones.hasMatch(captureFold(raw));
bool captureStepped(String raw) => _stepped.hasMatch(captureFold(raw));

/// "The class is 60 minutes", "10 minutes away": bilgi, yapılan spor değil.
final _stated = _re(
  r"is|are|isn't|takes?|lasts|runs|goes on|away|uzaklikta|mesafede|sonra|later|starts?|basliyor|"
  r'surer|suruyor|until|kala|kaldi|left|every|each|her|yerine|instead',
);
bool captureStates(String raw) => _stated.hasMatch(captureFold(raw));

final _watched = _re(
  r'izle(?:dim|dik)|baktim|dinledim|watched|watching|read|about|video\p{L}*',
);
bool captureOnlyWatched(String raw) => _watched.hasMatch(captureFold(raw));

// A payment that comes back every month or year.
final _everyPeriod = _re(
  r'(?<!\d )(?:aylik|yillik|haftalik)|(?:her )?(?:ayda|yilda|haftada)(?! (?:\d+|bir|iki|uc|dort|bes) (?:kez|kere|defa|gun|saat))|'
  r'her (?:ay|yil|sene|hafta)|monthly|yearly|annual(?:ly)?|weekly|'
  r'(?<!(?:once|twice|times|for|in|half|over|ago) )(?:a|per|each|every) (?:month|year|week)(?! ago)|for the month',
);
final _thisMonth = _re(r'bu ay|this month');
final _chargedNow = _re(
  r'kesildi|cekildi|cekti|kesti|charged|billed|auto-?renewed|auto-?pay\p{L}*',
);
final _renewedNow = _re(
  r'yenilen(?:di|mis)|(?:auto-?)?renewed(?! (?:my|our|the|a|an|his|her|their) (?!.*(?:subscription|membership)))|se renovo|renove|'
  // "telefonu yeniledim" is a new phone, "renewed my domain" one payment.
  r'(?:uyelig|abonelig)\p{L}* (?:\p{L}+ )?yenile(?:dim|dik)',
);
// "Spotify üyeliğim", "gym membership": with its name before it. "oyun
// aboneliğine 25 dolar gitti" is a payment into one.
final _namedMembership = _re(
  r'(?!(?:my|the|our|new|for|yeni|benim|bir|usd|eur|try|gbp|dolar|lira|euro|dollars) )\p{L}[\p{L}\d+]{2,} '
  r'(?:subscription|membership|uyeli(?:k|gi|gim|gimiz)|aboneli(?:k|gi|gim|gimiz))',
);
// Comes back too, but is no subscription: a rent, a loan, a bill, the
// shopping, a bus pass, money put aside.
final _otherRepeats = _re(
  r'electric\p{L}*|elektrik\p{L}*|dogalgaz\p{L}*|gas|water|su|utilit\p{L}*|registration|'
  r'permits?|(?:id|library|bank|credit) cards?|domain\p{L}*|plates?|certificates?|sertifika\p{L}*|ruhsat\p{L}*|prescriptions?|recete\p{L}*|'
  r'rent|kira(?:m|si|yi)?|mortgage|loan|kredi(?!\p{L}* kart)\p{L}*|instal?lments?|taksit\p{L}*|bills?|fatura\p{L}*|'
  r'insurance|sigorta\p{L}*|kasko|groceries|grocery|shop(?:ping)?|market\p{L}*|alisveris\p{L}*|pazar|'
  r'(?:bus|train|metro|travel|transit|day|ski|parking) (?:pass|card|ticket)|tickets?|bilet\p{L}*|akbil|abonman\p{L}*|'
  r'birikt\p{L}*|birikim\p{L}*|sav(?:e|ed|ing|ings)|budget\p{L}*|butce\p{L}*|goal|hedef\p{L}*|limit\p{L}*|'
  r'tuition|allowance|harclik|salary|maas\p{L}*|tax(?:es)?|vergi\p{L}*|'
  r'passport|pasaport\p{L}*|licen[cs]e|ehliyet\p{L}*|visa(?! card)|vize\p{L}*|kimlik|warranty|garanti\p{L}*|lease|contract|sozlesme\p{L}*',
);
// Paid again and again to a person, for lessons or as a gift: no
// subscription, when the words say that it is paid. "duolingo lessons 10
// dollars a month" and "donation to wikipedia" name a service.
final _personRepeats = _re(
  r"(?:babysitter|nanny|cleaner|cleaning lady|maid|housekeeper|gardener|tutor|teacher|trainer|therapist|caregiver|"
  r"driver|dog walker)s?(?!'s| (?:app|plus|pro)(?!\p{L}))|(?:\p{L}+ )?lessons?|tutoring|"
  r'daycare|kindergarten|nursery|preschool|parking|donated|charity|'
  r"(?:gave|sent|paid|give|send|pay) (?:to )?(?:my|our) (?:mom|mum|mother|dad|father|parents|wife|husband|"
  r"son|daughter|kids?|children|brother|sister|nephew|niece|grandson|granddaughter)(?!'s)|"
  r'(?:temizlikci|bakici|dadi|gundelikci|bahcivan|ogretmen|hoca|antrenor|sofor)\p{L}*|ders(?!hane)\p{L}*|'
  r'(?:anne|baba|kizi|oglu|esi|kardesi|abla|abi|yegeni|torunu)m[ae]|cocuklar[ae]|'
  r'kres\p{L}*|anaokul\p{L}*|otopark\p{L}*|bagis\p{L}*|sadaka\p{L}*',
);
final _paysNow = _re(
  r'pay|pays|paying|give|giving|send|sending|costs?|(?:ver|ode|gonder|yolla|yatir)[iu]?yor\p{L}*',
);
// "I spend 50 dollars a week on lunch": a habit of buying daily things, not
// "12 dollars a month on netflix".
final _dailyThings = _re(
  r'(?:spend|spent|spending|harc[ai]\p{L}*)(?=.*(?<!\p{L})(?:lunch\p{L}*|dinners?|breakfast|food|coffees?|snacks|drinks|fuel|petrol|cigarettes|'
  r'clothes|taxis?|eating out|takeout)(?!\p{L}))|'
  r'(?:yemeg|yemek|kahve|benzin|sigara|taksi|ogle|kahvalti|kiyafet|atistirma)\p{L}*(?=.*(?<!\p{L})harc[ai])',
);
final _saysMembership = _re(
  r'subscri\p{L}*|membership|plan|uyeli\p{L}*|uye|abone\p{L}*',
);

bool _paidToPerson(String f) =>
    !_saysMembership.hasMatch(f) && _personRepeats.hasMatch(f);

/// "paid the babysitter 50 dollars a week", "I spend 50 dollars a week on
/// lunch": comes back, but the words name no subscription.
bool captureRepeatsUnsubscribed(String raw) {
  final f = captureFold(raw);
  if (_saysMembership.hasMatch(f)) return false;
  return _dailyThings.hasMatch(f) ||
      (_paidToPerson(f) && (_paidVerb.hasMatch(f) || _paysNow.hasMatch(f)));
}

final _endedRepeat = _re(r'cancel\p{L}*|iptal\p{L}*|refund\p{L}*|iade\p{L}*');

/// The words of a payment say that it comes back: "iCloud ayda 40 TL",
/// "NYT, four dollars a month", "Spotify üyeliğim yenilendi 99 lira". Its
/// kind is then a subscription, not one expense.
///
/// [bareRenewal] false: "renewed" alone, with no membership or period named,
/// stays one payment (the quick entry, which has no subscription to offer).
bool captureRepeats(String raw, {bool bareRenewal = true}) {
  final f = captureFold(raw);
  if (_otherRepeats.hasMatch(f) || _endedRepeat.hasMatch(f)) return false;
  // Said as paid, to a person: one payment.
  if (_paidToPerson(f) && _paidVerb.hasMatch(f)) return false;
  return _everyPeriod.hasMatch(f) ||
      (bareRenewal && _renewedNow.hasMatch(f)) ||
      (_thisMonth.hasMatch(f) && _chargedNow.hasMatch(f)) ||
      (_namedMembership.hasMatch(f) && !_paidVerb.hasMatch(f));
}
