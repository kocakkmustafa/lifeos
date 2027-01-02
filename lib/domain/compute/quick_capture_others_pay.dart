/// Somebody else paid: "el inquilino pagó el alquiler de mayo 500 euros".
///
/// When another person is the one who pays, and a rent, an invoice or the like
/// is what was paid, the money may just as well have come in. This rule is wide
/// on purpose, whatever else the sentence says (month, day, place, order of the
/// words): it can only turn a sure expense into a question, never make an entry
/// sure and never touch an income.
library;

import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureFold;
import 'package:lifeos/domain/compute/quick_capture_spelled.dart'
    show readSpelledNumbers;

RegExp _re(String alts) =>
    RegExp('(?<![\\p{L}\\p{M}])(?:$alts)(?![\\p{L}\\p{M}])', unicode: true);

/// One language. [ended]: a verb whose form alone says that somebody else did
/// it ("pagó", not "pagué"). [who] with [verb]: a person who is named, beside a
/// verb that does not tell; [own] then says that it was oneself after all.
class _Tongue {
  _Tongue({
    required String owed,
    String? ended,
    required String who,
    required String verb,
    String? own,
    bool spaced = true,
  }) : owed = spaced ? _re(owed) : RegExp(owed),
       ended = ended == null ? null : _re(ended),
       who = spaced ? _re(who) : RegExp(who),
       verb = spaced ? _re(verb) : RegExp(verb),
       own = own == null
           ? null
           : spaced
           ? _re(own)
           : RegExp(own);

  final RegExp owed;
  final RegExp? ended;
  final RegExp who;
  final RegExp verb;
  final RegExp? own;

  bool named(String f) =>
      who.hasMatch(f) && verb.hasMatch(f) && !(own?.hasMatch(f) ?? false);

  bool pays(String f) =>
      owed.hasMatch(f) && ((ended?.hasMatch(f) ?? false) || named(f));
}

// Up to two words between "ha" and "pagado": "ha già pagato", "hat gestern die
// Miete für Mai überwiesen" has any number.
const _few = r'(?:\p{L}+ ){0,2}';

// English: no form of the verb tells who, and inside one clause "who paid"
// (quick_capture_payer.dart) already decides. Only a person who opens the text
// and is cut off by a comma is read here.
final _english = _Tongue(
  owed: 'rents?|invoices?|bills?|deposit|fees?',
  who: 'tenants?|clients?|customers?|buyers?|employer',
  verb: 'sent|wired|transferred|deposited|paid|sends|pays|settled|covered',
  own: "i|we|i've|we've|me|us|myself|ourselves",
);

final _tongues = [
  // Turkish
  _Tongue(
    owed: r'(?:kira(?!c)|fatura|aidat|depozito)\p{L}*',
    ended:
        r'(?:ode|yatir|gonder|yolla)(?:di|dilar|diler|mis|misler)|'
        r'(?:at|havale et|transfer et)(?:ti|tilar|tiler|mis)|'
        r'(?:oduyor|yatiriyor|gonderiyor)(?:lar)?',
    who: r'kiraci(?:m|miz|lar|larim|si)?|musteri(?:m|miz|ler|lerim|si)?',
    verb: 'oder|yatirir|gonderir',
  ),
  // German
  _Tongue(
    owed:
        r'(?:kalt|warm|monats)?miete|mietzahlung|rechnung(?:en)?|kaution|'
        r'nebenkosten|honorar',
    ended:
        r'hat (?=(?:.* )?(?:uberwiesen|bezahlt|gezahlt|eingezahlt|uberbracht|'
        r'geschickt|gesendet|beglichen|ubernommen)(?!\p{L}))',
    who:
        r'(?<!(?<!\p{L})(?:dem|den|einem|einen|meinem|meinen|unserem|unseren|'
        r'vom|beim|zum|von|an|fur|mit) )(?:unter|nach)?(?:mieter(?:in|innen)?|'
        r'kund(?:e|in|en|innen)|klient(?:in|en)?|auftraggeber(?:in)?)',
    verb:
        r'uberwies(?:en)?|uberweis(?:t|en)|(?:be)?zahl(?:t|te|ten|en)|gezahlt|'
        r'eingezahlt|schick(?:t|te|ten)|geschickt|sandte|gesendet|beglich(?:en)?',
    own: 'ich|wir|habe|hab',
  ),
  // Spanish
  _Tongue(
    owed:
        r'alquiler(?:es)?|renta|arriendo|facturas?|recibos?|fianza|cuenta|'
        r'honorarios',
    ended:
        r'(?<!(?<!\p{L})se )(?:pagó|envió|mandó|transfirió|depositó|ingresó|'
        r'abonó|pagaron|enviaron|mandaron|transfirieron|depositaron|'
        r'ingresaron|abonaron|'
        '(?:ha|han|había) $_few'
        r'(?:pagado|enviado|mandado|transferido|depositado|ingresado|abonado)|'
        '(?:acaba|acaban|acababa) de (?:pagar|enviar|mandar|transferir|'
        'depositar|ingresar|abonar))',
    who:
        r'(?<!(?<!\p{L})(?:a|al|de|del|para|por|con)(?: (?:el|la|los|las|mis?|'
        r'nuestr[oa]s?|un|una))? )(?:inquilin[oa]s?|arrendatari[oa]s?|'
        r'client(?:e|a|es|as))',
    verb:
        'pag[ao]|pagan|envi[ao]|envían?|manda|mando|transfiere|transfirio|'
        'deposit[ao]|ingres[ao]|abon[ao]',
    own: 'yo|nosotr[oa]s|he|hemos|pagué|pagamos',
  ),
  // French
  _Tongue(
    owed: 'loyers?|factures?|caution|charges|addition|honoraires',
    ended:
        '(?<!(?<!\\p{L})(?:on|l\'on|qu\'on)(?: (?:m\'|nous |lui |leur ))? ?)'
        '(?:a|ont|avait) $_few(?:pay[eé]|vers[eé]|vir[eé]|envoy[eé]|r[eé]gl[eé]|'
        'transf[eé]r[eé]|d[eé]pos[eé]|acquitt[eé])|'
        '(?<!(?<!\\p{L})(?:on|l\'on|qu\'on) )(?:vient|viennent|venait) (?:juste |tout juste )?de '
        '(?:payer|verser|virer|envoyer|r[eé]gler|transf[eé]rer|d[eé]poser)',
    who:
        r"(?<!(?<!\p{L})(?:au|aux|du|des|pour|de|à|avec)(?: (?:le|la|les|mon|"
        r"ma|mes|un|une|notre|nos))? )(?:(?:co)?locataires?|client(?:e|s|es)?)",
    verb:
        'pa[iy]ent?|pa[iy]e|versent?|virent?|envoient?|r[eèé]glent?|paya|versa',
    own: "je|j'ai|nous avons|on",
  ),
  // Italian
  _Tongue(
    owed: 'affitt[oi]|canone|pigione|fattur[ae]|bollett[ae]|cauzione|conto',
    ended:
        '(?:ha|hanno|aveva) $_few(?:pagato|versato|inviato|mandato|bonificato|'
        'trasferito|saldato|depositato)|pagò|versò|inviò|mandò|saldò|pagarono',
    who:
        r"(?<!(?<!\p{L})(?:a|al|alla|ai|di|del|della|per|con|da|dal|all'|"
        r"dell'|dall')(?: ?(?:il|la|i|mio|mia|un|una|l'))* ?)"
        r'(?:inquilin[oaie]|affittuari[oa]?|conduttore|client[ei])',
    verb: 'pagan?o|paga|versan?o|versa|invian?o|invia|manda|mandano|salda',
    own: 'io|noi|ho|abbiamo',
  ),
  // Portuguese
  _Tongue(
    owed:
        r'alugue(?:l|r|is|res)|renda|faturas?|boletos?|contas?|caução|'
        r'mensalidade|honorários',
    ended:
        r'(?<!(?<!\p{L})(?:a gente|se)(?: (?:já|me|só))? )(?:pagou|pagaram|'
        r'transferiu|transferiram|enviou|enviaram|depositou|depositaram|mandou|'
        r'mandaram|quitou|quitaram|(?:acabou|acabaram|acaba) de '
        r'(?:pagar|transferir|enviar|depositar|mandar|quitar))',
    who:
        r'(?<!(?<!\p{L})(?:ao|à|aos|às|do|da|de|para|por|com|pro|pra)'
        r'(?: (?:o|a|os|as|meu|minha|um|uma))? )(?:inquilin[oa]s?|'
        r'arrendatári[oa]s?|locatári[oa]s?|client(?:e|es|a|as))',
    verb: 'pagam?|transfere|enviam?|mandam?|depositam?',
    own: 'eu|nós|paguei|pagamos|a gente',
  ),
  // Polish
  _Tongue(
    owed: 'czynsz(?:u|e)?|faktur[aęy]|rachun(?:ek|ki)|kaucj[aęi]|najem',
    ended:
        '(?:za|w|o)płacił[ai]?|(?:za|w|o)płacili|przelał[ai]?|przelali|'
        'wysłał[ai]?|wysłali|przesłał[ai]?|uregulował[ai]?|uregulowali',
    who: 'najem(?:ca|czyni|cy)|lokator(?:ka|zy)?|klient(?:ka|ci)?',
    verb: 'płaci|płacą|przelewa|wysyła|opłaca',
  ),
  // Indonesian
  _Tongue(
    owed: 'sewa(?:nya)?|uang sewa|tagihan|faktur|deposit',
    who:
        r'(?<!(?<!\p{L})(?:ke|kepada|untuk|dari|dengan|buat|tagihan|faktur) )'
        r'(?:penyewa|klien|pelanggan)(?:nya|ku|saya)?',
    verb:
        '(?:mem)?bayar(?:kan)?|(?:men)?transfer|(?:mengirim|kirim)(?:kan)?|'
        'melunasi|menyetor|setor',
    own: '(?<!(?:penyewa|klien|pelanggan) )(?:saya|aku|kami|kita)',
  ),
  // Japanese, Korean, Chinese
  _Tongue(
    spaced: false,
    owed: '家賃|賃料|請求|敷金',
    who:
        '(?:入居者|借主|借り主|テナント|店子|賃借人|顧客|お客様|お客さん|取引先|クライアント)'
        '(?:さん)?(?:が|は|から)',
    verb: '払|振り?込|送金|入金|送っ',
    own: '私|僕|俺',
  ),
  _Tongue(
    spaced: false,
    owed: '월세|집세|방세|임대료|청구서|보증금',
    who: '(?:세입자|임차인|고객|손님|거래처|클라이언트)(?:님)?(?:이|가|은|는|께서)?(?![에한])',
    verb: '냈|보냈|입금|송금|지불|이체|납부',
    own: '(?:^|\\s)(?:제가|내가|나는|저는)',
  ),
  _Tongue(
    spaced: false,
    owed: '房租|租金|账单|賬單|帳單|发票|發票|押金',
    who: '(?<![给給向替帮幫])(?:租客|租户|租戶|房客|承租人|客户|客戶|顾客|顧客)',
    verb: '付|交|转|轉|汇|匯|打',
    own:
        '我(?!的|们的|們的)[^，,]*(?:付|交|转|轉|汇|匯)|'
        // "付了客户的账单": what belongs to the client was paid by oneself.
        '(?:付|交|付清)(?:了|掉)?(?:客户|客戶|顾客|顧客)的',
  ),
  // Hindi, Arabic
  _Tongue(
    owed: 'किराया|किराये|किराए|बिल|चालान|जमानत',
    who: '(?:किरायेदार|किराएदार|ग्राहक|मुवक्किल)(?:ों)?(?= ने)',
    verb: 'दिया|दिए|भेजा|भेजे|चुकाया|चुकाए|भुगतान|ट्रांसफर|जमा',
    own: 'मैंने|हमने',
  ),
  _Tongue(
    owed: 'الإيجار|الايجار|إيجار|ايجار|الفاتورة|فاتورة|الفواتير|التأمين',
    who:
        '(?:ال)?(?:مستأجر|مستاجر|مستأجرة|عميل|عميلة|زبون|زبونة)(?:ي|نا)?|'
        'المستأجرون|المستأجرين',
    verb: 'دفع|دفعت|يدفع|أرسل|ارسل|أرسلت|حول|حوّل|حولت|سدد|سددت|أودع',
    own: 'أنا|انا|نحن',
  ),
];

const _lead =
    r'^(?:(?:for|on|in|from|fur|am|im) \p{L}+ |(?:today|yesterday|tonight|heute|'
    r'gestern|kemarin),? )?';
final _starts = RegExp(
  '$_lead(?:(?:my|our|the|a) (?:\\p{L}+ )?)?(?:tenants?|clients?|customers?|'
  'buyers?|employer)(?! (?:dinner|lunch|breakfast|brunch|drinks?|coffee|meal|'
  'gift|event|meeting|call|trip)(?!\\p{L}))(?!\\p{L})[^,\\d]{0,40},|'
  '$_lead(?:(?:der|die|mein|meine|unser|unsere) (?:\\p{L}+ )?)?'
  '(?:(?:unter)?mieter(?:in)?|kund(?:e|in))(?!\\p{L})[^,\\d]{0,40},|'
  '$_lead(?:penyewa|klien|pelanggan)(?!\\p{L})[^,\\d]{0,40},|'
  '^\\p{L}+, (?:my|our|the|mein|meine|unser|unsere) \\p{L}+,',
  unicode: true,
);

String _plain(String text) =>
    captureFold(text).replaceAll(RegExp(r'\s+'), ' ').trim();

/// [clause] says that somebody else paid a rent, an invoice or the like.
bool captureOthersPay(String clause) {
  final f = _plain(clause);
  return _tongues.any((t) => t.pays(f));
}

/// The same of a text whose person is cut off by a comma: "my client, Maria,
/// sent the rent for May 400 dollars".
bool captureOthersPayAcross(String text) {
  final f = _plain(text);
  return !f.contains(RegExp('[;.!?] ')) &&
      _starts.hasMatch(f) &&
      (_sentByThem.hasMatch(_plain(readSpelledNumbers(text).text)) ||
          [_english, ..._tongues].any((t) => t.owed.hasMatch(f) && t.named(f)));
}

// "my client, maria, sent 400 dollars for the logo": no word of a rent, but
// what is sent without "to" came from the client.
final _sentByThem = RegExp(
  r',\s*(?:(?:has|have|had|just|finally|already) )*'
  r'(?:sent|wired|transferred|deposited) (?!.* (?:to|back) )'
  r'(?:[₺$€£] ?\d|\d[\d.,]* ?(?:[₺$€£]|\p{L}+))',
  unicode: true,
);
