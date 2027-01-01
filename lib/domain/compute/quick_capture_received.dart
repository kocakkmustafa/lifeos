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

import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureFold, captureMoneySpans;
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

/// [text] says that the person received one sum, and nothing else.
bool captureReceivedShape(String text) {
  if (!_receives.hasMatch(captureFold(text))) return false;
  final s = captureAroundSum(text);
  return s != null && _shape.hasMatch(s);
}

const _few = r'(?:\p{L}+ ){0,2}';

// Somebody gave it to me: the verb of paying beside the sum is theirs.
const _toMe =
    // Portuguese, Spanish
    '(?:me|nos) (?:(?:ha|han|já|ya) )?(?:deu|deram|deva|devolv|pagou|pagaram|'
    'pagó|pagaron|pagado|reembols|reintegr|transfer|transfir|mand|envi|'
    r'deposit|ingres|abon|dio|dieron|dado|prest[oóa]|emprest)\p{L}*|'
    '(?:pagou|deu|devolveu|transferiu|enviou|mandou|emprestou|depositou|'
    'reembolsou|(?:pag|d|transferi|envi|mand|emprest|deposit)[ae]?ram)'
    '-(?:me|nos)|'
    // Italian
    '(?:mi|ci) (?:ha|hanno) $_few'
    '(?:pagato|versato|dato|mandato|inviato|restituito|rimborsato|ridato|reso|'
    'bonificato|trasferito|prestato|accreditato)|'
    // French
    "(?:m'a|m'ont|nous a|nous ont) $_few"
    '(?:pay|vers|vir|envoy|donn|rembours|rend|transf|prêt|avanc)'
    r'\p{L}*|'
    // German
    r'(?:mir|uns) (?:\p{L}+ )*¤ ?(?:\p{L}+ )*(?:zuruck)?(?:uberwiesen|gezahlt|'
    'bezahlt|gegeben|geschickt|erstattet|geliehen|geschenkt|ausgezahlt)|'
    // Polish
    '(?:mi|nam) (?:zapłaci|przela|da|odda|zwróci|wysła|przesła|pożyczy)ł[aoiy]?|'
    '(?:zapłaci|przela|da|odda|zwróci|wysła|przesła|pożyczy)(?:ł[aoiy]?|li) '
    '(?:mi|nam)|'
    // Hindi, Arabic
    'मुझे|'
    'أعطاني|اعطاني|أعطتني|دفع لي|دفعوا لي|دفعت لي|حول لي|حولوا لي|أرسل لي';

// The person received, or the money came or came back.
const _came =
    r'receb\p{L}*|devolveram|devolveu|devolvid[oa]s?|devolucao|reembols(?!ei|é)'
    r'\p{L}*|estorn(?!ei)\p{L}*|ressarci\p{L}*|ca[ií]u na conta|'
    r'entr(?:ou|aram) (?:na conta|¤)|'
    r'recib(?!os?(?!\p{L}))\p{L}*|devolvi(?:ó|eron)|devolución|'
    'reintegr(?!é)'
    r'\p{L}*|cobré|cobramos|(?:he|hemos) cobrado|'
    'ricev(?:uto|uti|o|iamo|e|ono|etti|ere|erò|eremo|erà)|incassat[oi]|'
    '(?:ha|hanno|stat[oi]) (?:restituit|rimborsat|accreditat)[oi]|rimbors[oi]|'
    r'recus?|recues?|recevoir|recevr\p{L}*|recois|recoit|recoivent|encaissé|'
    r'touché|récupéré|remboursements?|(?:été|est|sont) (?:remboursé|versé|viré)'
    r'\p{L}*|'
    r'bekomm\p{L}*|bekam\p{L}*|zuruckbek\p{L}*|(?:zuruck)?erh[aä]lt\p{L}*|'
    r'(?:zuruck)?erhielt\p{L}*|gekriegt|kriege|kriegt|(?:ruck)?erstattung|'
    'gutschrift|gutgeschrieben|eingegangen|eingenommen|kassiert|'
    r'dosta(?:ł|n|j)\p{L}*|otrzym\p{L}*|zwrot\p{L}*|zwrócono|oddano|wpłynęł\p{L}*|'
    'refundacj[aęi]|zainkasował[ea]m|'
    r'terima(?! kasih)|menerima|diterima|dapat|mendapat(?:kan)?|dikembalikan|'
    'pengembalian|ditransfer|'
    r'استلم\p{L}*|تلقي\p{L}*|وصلني|وصلتني|قبضت|استرجع\p{L}*|استرد\p{L}*|حصلت';
const _cameGlued =
    '收到|收了|收款|退款|退了|退回|退还|退還|到账|到帳|进账|入账|领了|领到|給我 ?¤|给我 ?¤|还我|還我|'
    '受け取|受取|もらっ|もらい|もらう|入金|返金|振り込まれ|返ってき|戻ってき|'
    '받았|받음|받아|받은|입금|환불|돌려받|들어왔|'
    'मिला|मिले|मिली|प्राप्त|वापस';

const _b = r'(?<![\p{L}\p{M}])';
const _e = r'(?![\p{L}\p{M}])';
final _gave = _re('$_b(?:$_toMe)$_e');
final _got = _re('$_b(?:$_came)$_e|$_cameGlued');
final _receives = _re(
  '$_b(?:$_came|rece|recib|recu|erhalten|otrzym|terima|menerima)|'
  '$_b(?:me|nos|mi|ci|mir|uns|nam|nous)$_e|$_b(?:m\'a|m\'ont)$_e|'
  'मुझे|لي|ني|$_cameGlued|给我|給我|'
  '$_b(?:aldim|aldik)$_e',
);
final _took = _re('$_b(?:aldim|aldik)$_e');

// The person paid, right beside the sum.
const _paid =
    r"gastei|paguei|gast[eé]|pagu[eé]|pagado|gastado|ho speso|ho pagato|speso|"
    r"j'ai (?:payé|dépensé)|payé|dépensé|bezahlt|gezahlt|ausgegeben|"
    r'wydał[ea]m|zapłacił[ea]m|bayar|membayar|دفعت';
final _paidBeside = _re(
  '$_b(?:$_paid) ¤|¤ (?:(?:fur|dafur|beim|im|am|an|in) (?:\\p{L}+ ){0,2})?'
  '(?:$_paid)$_e|(?:付了?|花了?|支付) ?¤',
);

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

/// [clause] speaks of money or a thing that came to somebody: no sure expense.
bool captureReceives(String clause) {
  final quick = captureFold(clause);
  if (!_receives.hasMatch(quick)) return false;
  final f = _around(readSizeWords(clause).text);
  return _gave.hasMatch(f) ||
      _took.hasMatch(quick) &&
          _tookSum.hasMatch(
            _around(
              readSpelledNumbers(clause).text.replaceFirst(_digitK, '000'),
            ),
          ) ||
      _got.hasMatch(f) && !_paidBeside.hasMatch(f) && !_gotThing.hasMatch(f);
}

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
