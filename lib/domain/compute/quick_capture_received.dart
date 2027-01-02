/// Money that came in, in the languages beside Turkish and English (those are
/// read in quick_capture_payer.dart).
///
/// Two closed lists. [captureReceivedShape]: the WHOLE text is "I received" and
/// one sum, in words that are no everyday "got": a sure income. Everything else
/// that speaks of receiving, getting back or being paid ([captureReceives]) may
/// be an income, a refund, a loan or a thing: it is only ever asked, and never
/// stays a sure expense, unless a word of paying stands right beside the sum
/// ("Paket bekommen und 5 Euro bezahlt"). The second list may be wide, because
/// it can only turn a sure expense into a question. No native speaker read the
/// words.
library;

import 'package:lifeos/domain/compute/quick_capture_came.dart';
import 'package:lifeos/domain/compute/quick_capture_others_pay.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show CaptureType, CapturedEntry, captureFold, captureMoneySpans;
import 'package:lifeos/domain/compute/quick_capture_sizes.dart';
import 'package:lifeos/domain/compute/quick_capture_spelled.dart'
    show readSpelledNumbers;

RegExp _re(String s) => RegExp(s, unicode: true);

// Folded as [captureFold] does it: ç is c, ü is u, ö is o; é, á, ł, ś stay.
const _when =
    "(?:hoje|ontem|hoy|ayer|oggi|ieri|aujourd'hui|hier|heute|gestern|"
    'dzis|dziś|dzisiaj|wczoraj|hari ini|kemarin|اليوم|أمس)';
final _shape = _re(
  '^(?:$_when,? )?(?:'
  '(?:eu )?recebi ¤|'
  '(?:yo )?(?:recibí|he recibido) ¤|'
  '(?:io )?ho ricevuto ¤|'
  "j'ai recu ¤|"
  '(?:(?:ich )?(?:habe|hab) )?(?:(?:heute|gestern) )?¤ erhalten|'
  'otrzymał[ea]m ¤|'
  '(?:saya |aku )?(?:sudah )?(?:terima|menerima) ¤|'
  '我?(?:今天|昨天)?收到了? ¤|'
  '(?:استلمت|تلقيت) ¤'
  ')(?:,? $_when)?\$',
);

// The first gate of the shape, so that other texts cost nothing.
final _receives = _re(
  'receb|recib|ricevut|recu|erhalten|otrzym|terima|收到|استلمت|تلقيت',
);

/// [text] says that the person received one sum, and nothing else.
bool captureReceivedShape(String text) {
  if (!_receives.hasMatch(captureFold(text))) return false;
  final s = captureAroundSum(text);
  return s != null && _shape.hasMatch(s);
}

const _few = r'(?:\p{L}+ ){0,2}';

// Words between the verb and the sum: "me deu ontem 300 euros". A price has its
// own word there: "schenkte mir ein Buch für 20 Euro".
const _gap =
    r'(?:[\p{L}\x27]+ ){0,8}(?<!(?<!\p{L})(?:fur|para|por|per|pour|za) )';

// Somebody gave it to me: the verb of paying beside the sum is theirs.
const _toMe =
    // Portuguese, Spanish
    '(?:me|nos) (?:(?:ha|han|había|habían|já|ya) )?(?:deu|deram|deva|devolv|devuel|'
    'pagou|pagaram|'
    'pagó|pagaron|pagado|reembols|reintegr|transfer|transfir|mand(?!ei)|envi|'
    'ofereceu|ofereceram|'
    r'deposit|ingres|abon|dio|dieron|dado|regal(?!é)|lleg|entr[oóa]|'
    r'tocaron|prest[oóa]|emprest)\p{L}*|'
    '(?:me|nos) (?:dá|dão|da|dan|paga|pagam|pagan|devuelven?|presta|prestan)|'
    '(?:me|nos) (?:han?|hizo|hicieron) (?:hecho )?un bizum|'
    // "deu-me", "paga-me", "tinham-me devolvido"; not "dei-me", "mandei-me".
    r'(?:deu|dá|dão|deram|dava|davam|(?:pag|devolv|transfer|transfir|envi|mand|'
    r'emprest|deposit|reembols|oferec|entreg)(?!uei-|ei-|i-)\p{L}*)-(?:me|nos)|'
    '(?:tem|têm|tinha|tinham)-(?:me|nos) (?:dado|pago|devolvido|emprestado|'
    'enviado|transferido|mandado|oferecido)|'
    // Italian
    '(?:mi|ci) (?:ha|hanno) $_few'
    '(?:(?:pagat|versat|dat|mandat|inviat|restituit|rimborsat|ridat|res|'
    'bonificat|trasferit|prestat|accreditat|regalat|girat)[oaie]|avere)|'
    '(?:mi|ci) (?:dà|danno|paga|pagano|manda|rende|restituisce|presta)|'
    '(?:mi|ci) (?:diede|diedero|dettero|restituì|restituirono|pagò|pagarono|'
    'mandò|mandarono|prestò|prestarono|rese|resero|versò|versarono|regalò|'
    'regalarono|sono arrivat[ie]|[eè] arrivat[oa])|'
    // French
    "(?:m'a|m'ont|nous a|nous ont) $_few"
    '(?:pay|vers|vir|envoy|donn|rembours|rend|transf|prêt|avanc|offert|fil|refil|laiss)'
    r'\p{L}*|'
    '(?:me|nous) (?:donne|rend|rembourse|paie|paye|verse|vire|envoie|prête)'
    '(?:nt)?|'
    // German
    '(?:gibt|zahlt|schickt|uberweist|leiht|schenkt|steckte|druckte) (?:mir|uns)|'
    '(?:mir|uns) (?:gibt|zahlt|schickt|uberweist|leiht|schenkt)|'
    '(?:gab|gaben|schickte|schickten|zahlte|zahlten|uberwies|uberwiesen|lieh|'
    'liehen|schenkte|schenkten|erstattete|erstatteten) (?:mir|uns)|'
    '(?:mir|uns) (?:gab|gaben|schickte|schickten|zahlte|zahlten|uberwies|'
    'uberwiesen|lieh|liehen|schenkte|schenkten|erstattete|erstatteten)|'
    // Polish
    '(?:mi|nam) (?:zapłaci|przela|da|odda|zwróci|wysła|przesła|pożyczy|'
    'podarowa)(?:ł[aoiy]?|li)|(?:mi|nam) (?:daje|dają|oddaje|oddają|płaci)|'
    '(?:zapłaci|przela|da|odda|zwróci|wysła|przesła|pożyczy|podarowa)'
    '(?:ł[aoiy]?|li) (?:mi|nam)|(?:daje|dają|oddaje|oddają|płaci|płacą) (?:mi|nam)|'
    // Indonesian
    '(?:kasih|memberi|memberikan|beri|kirim|kirimi|mengirim|transfer|'
    'mentransfer|pinjami|bayar|membayar|balikin) (?:ke |kepada )?(?:saya|aku|'
    'kami)|(?:saya|aku|kami) dibayar|dikasih|diberi|dikirimi|'
    // Arabic
    '(?:أعط|اعط|أهد|اهد|أقرض|اقرض|سلف|منح)(?:ى|ا|ت|و|وا)?(?:ني|نا)|'
    '(?:دفع|حول|أرسل|ارسل|أعاد|اعاد|رجع|أرجع|ارجع|رد|سدد|بعث|أهدى|أعطى)(?:ت|وا)?'
    ' (?:لي|لنا|إلي|إلينا)';
// Written without spaces, or told by the order of the words: the sum stands at
// the verb, else it is the price of something ("给我买了300元").
const _toMeGlued =
    // Polish
    r'(?<!\p{L})(?:da|odda|zwróci|przela|pożyczy)(?:ł[aoiy]?|li) ¤ (?:mi|nam)(?!\p{L})|'
    // German
    r'(?<!\p{L})(?:mir|uns) (?:\p{L}+ )*¤ ?(?:\p{L}+ )*(?:zuruck)?(?:uberwiesen|gezahlt|'
    'bezahlt|gegeben|geschickt|erstattet|geliehen|geschenkt|ausgezahlt)|'
    // Indonesian: "Ana mengembalikan ¤ ke saya"
    r'(?<!\p{L})(?:mengembalikan|kembalikan|balikin) (?:(?:\p{L}+|¤) ){0,3}'
    r'(?:ke |kepada )?(?:saya|aku|kami)(?!\p{L})|'
    // Chinese
    '(?:给|給)我们?(?:转|轉|打|寄|发|發|汇|匯|还|還|送)了?(?:工资|红包)? ?¤|'
    '(?:给了?|还了?|送了?|转了?|打了?|借了?|借给|转给|打给|發給|发给|還了?|給了?)'
    '(?:了)?我们?(?:\\p{L}{0,4}(?:红包|紅包|零花钱|压岁钱|生活费|工资))? ?¤|'
    // Japanese, Korean: somebody "gave" it, the giver in front
    '¤ ?(?:を|も)? ?(?:くれ|くださ[いっ][まてた]|下さ[いっ][まてた]|返してくれ|'
    '振り込んでくれ|貸してくれ|送ってくれ)|'
    r'(?<!\p{L})(?!내가|제가|우리가)\p{L}+(?:이|가|께서) (?:\p{L}+ ){0,3}¤ ?(?:을|를)? ?'
    '(?:줬|주었|주셨|보내|송금|갚|돌려)|'
    // Hindi
    r'(?:मुझे|हमें) (?:[\p{L}\p{M}]+ ){0,3}¤ (?!का |की |के |में )(?:[\p{L}\p{M}]+ ){0,2}'
    '(?:दिए|दिये|दिया|दी|दे(?= |\$)|भेजे|भेजा|भेज|लौटा\\p{M}*|मिले|मिला|मिल)|'
    r'(?<![\p{L}\p{M}])ने ¤ (?:वापस )?लौटा|'
    r'¤ (?:[\p{L}\p{M}]+ ){0,2}(?:मुझे|हमें)(?! (?:लग|पड़|खर्च))';

// The person received, or the money came or came back.
const _came =
    r'receb\p{L}*|devolveram|devolveu|devolvid[oa]s?|devolucao|reembols(?!ei|é)'
    r'\p{L}*|estorn(?!ei)\p{L}*|ressarci\p{L}*|'
    r'(?:ca[ií]u|caíram|entrou|entraram|chegou|chegaram) ¤|'
    r'(?:ca[ií]u|caíram|entrou|entraram|chegou|chegaram) na (?:minha )?conta|'
    r'ganh(?:ei|amos|ámos|ou|aram) ¤|(?:fui|fomos) pag[oa]s?|'
    r'(?:depositaram|depositou|transferiram) ¤ na (?:minha )?conta|'
    r'recib(?!os?(?!\p{L}))\p{L}*|devolvi(?:ó|eron)|devolución|'
    'reintegr(?!é)'
    r'\p{L}*|cobré|cobramos|(?:he|hemos) cobrado|'
    r'(?:llegó|llegaron|entró|entraron|ingresó|ingresaron|abonaron) ¤|'
    r'(?:gané|ganamos|he ganado) ¤|'
    'ricev(?:uto|uti|o|iamo|e|ono|etti|ere|erò|eremo|erà)|incassat[oi]|'
    '(?:ha|hanno|stat[oaie]) (?:restituit|rimborsat|accreditat)[oaie]|'
    '(?:sono stat[oa]|siamo stat[ie]) pagat[oaie]|(?:riscosso|riavuto) ¤|'
    r'(?:ho|abbiamo) avuto (?:(?:da|dal|dalla) (?:\p{L}+ ){1,2})?¤|'
    'rimbors[oi]|'
    '(?:arrivat|entrat)[oi] ¤|(?:guadagnato|vinto) ¤|'
    r'encaissé|(?:percu|obtenu) ¤|'
    "(?:j'ai|on a|nous avons) été payé(?:e?s)?|"
    r'touché|récupéré|remboursements?|(?:été|est|sont) (?:remboursé|versé|viré)'
    r'\p{L}*|(?:est|sont) arrivés? sur mon compte|gagné ¤|'
    r'recevoir|recevr\p{L}*|recois|recoit|recoivent|'
    // "reçu" is a receipt as well: only behind a helping verb, or at the sum.
    "(?:ai|as|a|avons|avez|ont|été|est|sont|bien|déjà|pas|hier) recu(?:e?s)?|"
    r"recu(?:e?s)? ¤|¤ recu(?:e?s)?(?= (?:de|d'|par|hier|aujourd'hui)|$)|"
    r'bekomm\p{L}*|bekam\p{L}*|zuruckbek\p{L}*|(?:zuruck)?erh[aä]lt\p{L}*|'
    r'(?:zuruck)?erhielt\p{L}*|gekriegt|krieg(?:e|t|te|ten)|(?:gewann|gewannen|verdiente|verdienten) ¤|'
    r'(?:ruck)?erstattung|'
    'gutschrift|gutgeschrieben|eingegangen|eingenommen|kassiert|'
    '¤ (?:verdient|gewonnen)|¤ (?:kam|kamen|ging|gingen)|¤ (?:sind |ist )?(?:angekommen|eingetroffen)|'
    r'dosta(?:ł|l|n|j)\p{L}*|otrzym\p{L}*|zwrot\p{L}*|zwrócono|oddano|wpłynęł\p{L}*|'
    'refundacj[aęi]|zainkasował[ea]m|przysz(?:ło|ły) ¤|¤ przysz(?:ło|ły)|'
    r'(?:zarobi|wygra|odebra)(?:ł|li)\p{L}* ¤|'
    // Indonesian: "dapat" is "can" and "get" too, "tanda terima" a receipt.
    r'(?<!tanda )terima(?! kasih)|menerima|diterima|dikembalikan|pengembalian|'
    r'(?:dapat|mendapat|mendapatkan) ¤|'
    r'(?:dapat|mendapat|mendapatkan) (?:uang|gaji|transfer|bonus|dari|kiriman|'
    r'thr|angpao|komisi|cashback|hadiah)|(?:uang kembali|kembalian|menang) ¤|'
    r'¤ (?:dari \p{L}+ )?(?:sudah )?masuk(?= (?:ke )?rekening|$)|ditransfer(?! ke (?!saya|aku|rekening saya))|'
    r'استلم\p{L}*|تلقي\p{L}*|وصلني|وصلتني|وصل(?:ت)?نا ¤|قبض(?:ت|نا)|استرجع\p{L}*|استرد\p{L}*|'
    r'حصل(?:ت|نا) على ¤|(?:ربح|كسب)(?:ت|نا) ¤';
const _cameGlued =
    // Chinese: the sum stands at the verb, at most a name between them.
    r'收到(?:了)?(?:(?!快递|快遞|包裹|外卖|外賣|账单|賬單|礼物|禮物|发票|發票|收据|'
    r'收據|短信|货|貨)\p{L}){0,6} ?¤|'
    '(?:得到|拿到|拿了|获得|收了|收款|退款|退了|退回|退还|退還|领了|领到|領了|領到|赚了?|賺了?|挣了?|'
    r'找回|找了|赢了)(?:(?!快递|外卖|账单|礼物|发票|票|货)\p{L}){0,2} ?¤|¤ ?(?:退款|已?到账|已?到帳|已?进账|已?入账)|'
    r'退款|[发發](?:了)?(?:工资|工資|奖金|獎金)了?\p{L}{0,3} ?¤|'
    '(?:到账|到帳|进账|入账)了? ?¤|'
    // Japanese
    r'¤ ?(?:を|も|ほど|くらい)? ?(?:\p{L}{1,6}(?:から|に))?'
    '(?:受け取|受取|もら|いただ|頂[いきく戴]|稼[いぎ]|返してもら|振り込まれ|返ってき|戻ってき)|'
    '(?:が|は) ?¤ ?(?:が|は)? ?(?:戻って|返って)|¤ ?(?:が|は) ?(?:戻って|返って|振り込まれ)|'
    '(?<!を)(?:受け取った|もらった|受取) ?¤|(?:お金|お小遣い|給料)をもらった|入金|返金|'
    // Korean
    r'¤ ?(?:을|를|쯤|정도)? ?(?:\p{L}+(?:한테서?|에게서?|에서|으로|로) ){0,2}'
    r'(?:받|돌려받|벌었|벌어|얻|땄)|받은 ¤|입금|환불|¤ ?(?:이|가)? ?들어왔|'
    // Hindi: "₹300 की दवा मिली" is a thing bought.
    r'¤ (?:(?:वापस|कल|आज|अभी) ){0,2}मिल(?:[ेाी](?![\p{L}\p{M}])| (?:गए|गये|गया|चुके))|¤ (?:वापस|प्राप्त)|'
    'वापस ¤|¤ (?:कमा(?:ए|ये|या)|जीते|जीता)|'
    '¤ (?:मेरे )?(?:खाते|अकाउंट) में (?:आए|आये|आया|जमा)';
// "300 Euro zurück" and nothing else: "Taxi 20 Euro zurück" is a ride.
const _back =
    '^¤ (?:(?:zuruck|de volta|de vuelta|indietro|en retour|z powrotem)'
    r'(?: (?:von|vom|do|da|de|del|di|dal|od) .*)?)$';

// What comes and is no money: a parcel, a bill, a visit, a discount, hunger.
// The sum beside it is its price.
const _goods =
    'encomenda|pacote|correio|carta|visitas?|amigos|conta (?:da|do|de)|fatura|'
    'factura|multa|desconto|fome|sede|vontade|sono|boleia|carona|recibo|'
    'paquete|pedido|descuento|hambre|sed|ganas|sueño|cuenta (?:de|del)|'
    'pacco|conto(?! corrente)|ordine|visite|bolletta|scontrino|sconto|fame|sete|voglia|'
    'colis|addition|l\'addition|commande|facture|courrier|(?:des |mes )?amis|remise|réduction|envie|faim|soif|'
    'amende|paket|packchen|besuch|post|bestellung|lieferung|rechnung|rabatt|'
    'hunger|durst|lust|strafzettel|essen|waren?|igual|pena|miedo|'
    'paczkę|paczki|przesyłkę|zamówienie|mandat|rachunek|fakturę|zniżkę|rabat|gości|'
    'diskon|tagihan|tamu|struk|'
    'طرد|الطرد|الطلب|طلب|طلبي|خصم|فاتورة|الفاتورة';
// German and Polish may put it before the verb: "Paket bekommen".
const _goodsBefore =
    'paket|packchen|besuch|post|bestellung|lieferung|rechnung|rabatt|hunger|'
    'durst|lust|strafzettel|essen|waren?|paczkę|przesyłkę|zamówienie|mandat|rachunek|fakturę';
const _small =
    r"(?:(?:o|a|os|as|um|uma|el|la|los|las|un|una|il|lo|l'|le|les|des|du|une|"
    'das|den|die|der|ein|eine|einen|minha|meu|mi|mis|mia|mio|mon|ma|mein|'
    'meine|meinen|mój|moją) ){0,2}';

const _b = r'(?<![\p{L}\p{M}])';
const _e = r'(?![\p{L}\p{M}])';
final _gave = _re(
  '$_b(?:$_toMe)$_e $_gap¤|'
  '¤ (?:\\p{L}+ ){0,4}(?:$_toMe)$_e|$_toMeGlued',
);
final _got = _re('$_b(?:$_came)$_e|$_cameGlued|$_back');
final _goodsCame = _re(
  '$_b(?:$_toMe|$_came) $_small(?:$_goods)$_e|'
  '(?<!fur (?:das |ein |die |den |eine )?)$_b(?:$_goodsBefore) (?:$_came)$_e',
);

// "ich habe mir Schuhe für 50 Euro bezahlt": bought, nobody gave it.
final _forMyself = _re(
  '$_b(?:(?:ich|wir) (?:\\p{L}+ )?|(?:hab|habe|haben) (?:(?:ich|wir) )?)'
  '(?:mir|uns)$_e',
);

// The person paid, right beside the sum.
const _iPaid =
    r"gastei|paguei|gast[eé]|pagu[eé]|ho speso|ho pagato|"
    r"j'ai (?:payé|dépensé)|ausgegeben|wydał[ea]m|zapłacił[ea]m";
const _paid =
    '$_iPaid|pagado|gastado|speso|(?<!été )payé|dépensé|bezahlt|gezahlt|bayar|membayar';
String _besidePaid(String paid) =>
    '$_b(?:$paid|و?دفعت(?! لي)) ¤|'
    '¤ (?:(?:fur|dafur|beim|im|am|an|in) (?:\\p{L}+ ){0,2})?(?:$paid)$_e|'
    '(?:付了?|花了?|支付) ?¤|'
    '¤ ?(?:を|も)? ?(?:払|支払|使っ|使い)|'
    '¤ ?(?:을|를)? ?(?:냈|썼|결제|지불|주고 샀)|'
    '¤ (?:का |की |के )?(?:खर्च|चुका|लगे|लगा)';
final _paidBeside = _re(_besidePaid(_paid));
final _iPaidBeside = _re(_besidePaid(_iPaid));

// "20 euros com a Maria que recebeu o prémio": a thing came, not the sum.
final _gotThing = _re(
  '¤ (?:\\p{L}+ )+(?:$_came) (?:os?|as?|uma?|el|las?|los|una?|il|lo|gli|les?|'
  'une|das|den|die|ein|eine|einen) \\p{L}+',
);

/// [text] folded, with "¤" for each of its sums.
String _around(String text) {
  final out = StringBuffer();
  var from = 0;
  final spans = captureMoneySpans(text)
    ..sort((a, b) => a.start.compareTo(b.start));
  for (final s in spans) {
    if (s.start < from) continue;
    out.write('${text.substring(from, s.start)} ¤ ');
    from = s.end;
  }
  out.write(text.substring(from));
  return captureFold('$out').trim().replaceAll(RegExp(r'\s+'), ' ');
}

/// [clause] speaks of money that came to somebody: no sure expense.
bool captureReceives(String clause) {
  final quick = captureFold(clause);
  final f = _around(readSizeWords(clause).text)
      .replaceAllMapped(_giftBeside, (m) => m[1]!)
      .replaceAll(_goodsCame, '')
      .replaceAll(_forMyself, '')
      .trim()
      .replaceFirst(RegExp(r'[.!]$'), '');
  // With a second sum the word of paying may belong to that one.
  final one = '¤'.allMatches(f).length == 1;
  return _gave.hasMatch(f) && !(one && _iPaidBeside.hasMatch(f)) ||
      _took.hasMatch(quick) &&
          _tookSum.hasMatch(
            _around(
              readSpelledNumbers(clause).text.replaceFirst(_digitK, '000'),
            ),
          ) ||
      _recuFrom.hasMatch(clause) ||
      captureCameOtherwise(f) ||
      _got.hasMatch(f) &&
          !(one && _paidBeside.hasMatch(f)) &&
          !_gotThing.hasMatch(f);
}

// "Ein Buch für 20 Euro gekauft (Geschenk bekommen)": bought, and a gift came
// with it. Only behind a sum and a word of buying, in either order, because a
// gift may be the money itself ("regalo de 50 euros").
const _bought =
    'gekauft|compré|comprei|comprato|preso|acheté|kupił[ea]m|beli|bought|aldi[mk]';
const _gift =
    'geschenk|gratisprobe|regalo|regalito|cadeau|petit cadeau|presente|'
    'presentinho|brinde|omaggio|prezent|gratis|hadiah|bonus|gift|freebie|hediye';
final _giftBeside = _re(
  '^((?=.*¤)(?=.*$_b(?:$_bought)$_e)[^(]*¤[^(]*?)'
  '[(,] ?(?:(?:e|y|und|et|i|and|ve|dan|con|com|avec|mit|z) )?(?:\\p{L}+ ){0,3}(?:$_gift)$_e'
  '(?: (?:bekommen|erhalten|dazu|recibido|ricevuto|recu|recebido|gratis|'
  'dostał[ea]m|geldi))?\\)?\$',
);

// "reçu de Paul 300 euros": from a person, or the receipt of a shop.
final _recuFrom = RegExp(r"^[Rr]eçu (?:de |d['’])\p{Lu}", unicode: true);
final _took = _re('$_b(?:aldim|aldik)$_e');

// Turkish, where nothing but the sum stands at the verb ("25 £ aldım"; with
// lira and euro it was asked before): bought or received, nobody can tell.
final _digitK = _re(r'(?<=\d)k(?!\p{L})');
final _tookSum = _re(
  '^(?:(?:dun|bugun) )?¤ aldi[mk](?: (?:dun|bugun))?[.!]?\$',
);

final _cutOff = _re(
  '^(?:$_when,? )?(?:(?:eu|yo|io|ich|saya|aku) )?(?:(?:hab|habe|já|ya) )?'
  '(?:recebi|recibí|ho ricevuto|ricevuto|j\'ai recu|recu|'
  'erhalten|bekommen|otrzymał[ea]m|dostał[ea]m|terima|menerima|dapat|'
  '收到|受け取りました|받았어요|devolveram|me devolvieron)'
  '(?: (?:de|do|da|dos|das|del|di|dal|dalla|von|vom|od|dari|par) '
  '(?:\\p{L}+ ?){1,3})? ?[,:] ?¤',
);

/// "recebi do João, 300 euros na conta": the verb is cut off from the sum.
/// A denial in front ("não recebi, 800 euros renda") is another sentence.
bool captureReceivesAcross(String text) {
  final s = captureAroundSum(text);
  return s != null && _cutOff.hasMatch(s);
}

/// The whole [text] says that money came and names the sum behind a comma
/// ("Kaution ist wieder da, ganze 900 €"): no sure expense. An income that is
/// told apart already stays one.
bool captureCameBehindComma(String text) {
  final s = captureAroundSum(text);
  return s != null &&
      captureCameAcross(
        s,
        (clause) =>
            captureCameOtherwise(clause) ||
            _got.hasMatch(clause.replaceAll(_goodsCame, '')),
      );
}

/// [e] was read as an expense, but its words leave open whether the money came
/// in ("devolveram 25 euros"): the text does not bear out that it was paid.
bool captureMayBeTheirs(CapturedEntry e) =>
    e.type == CaptureType.expense &&
    (captureReceives(e.raw) || captureOthersPay(captureFold(e.raw)));
