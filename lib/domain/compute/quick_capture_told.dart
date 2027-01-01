/// Who paid, told by the WHOLE text.
///
/// "my client, Maria, sent 400 dollars" is cut at its commas, and "sent 400
/// dollars" alone is a payment of one's own. A few closed sentences are
/// settled here, before anything is cut. Every word has to stand in a list and
/// the amount has to be one well written sum; one word more, another clause,
/// another line or a broken number, and nothing is told: every reader then
/// goes on as if this file did not exist. A sentence added here is a decision
/// of its own; where it can be read both ways it is [CaptureTold.open].
library;

import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureFold;
import 'package:lifeos/domain/compute/quick_capture_spelled.dart'
    show readSpelledNumbers;

enum CaptureTold {
  /// The money came to the person.
  cameIn,

  /// It does not say who paid whom: asked.
  open,
}

const _number =
    r'(?:\d{1,3}(?:,\d{3})+(?:\.\d{1,2})?|\d{1,3}(?:\.\d{3})+(?:,\d{1,2})?|'
    r'\d+(?:[.,]\d{1,2})?)';
const _unit =
    r'(?:dollars?|bucks|usd|euros?|eur|pounds?|gbp|quid|dolar|lira|tl|try|'
    r'[₺$€£])';
const _sum = '(?:[₺\$€£] ?$_number|$_number ?$_unit)';
const _when =
    '(?:today|yesterday|this (?:morning|afternoon|evening)|'
    'bugun|dun|(?:bu|dun) (?:sabah|aksam)|'
    "hoje|ontem|heute|gestern|hoy|ayer|aujourd'hui|hier|oggi|ieri)";

/// [shape] and nothing else, but for one word that says when.
RegExp _whole(String shape) => RegExp(
  '^(?:$shape|$_when,? (?:$shape)|(?:$shape),? $_when)\$',
  unicode: true,
);

// ── It came in ───────────────────────────────────────────────────────────

const _done = '(?:has )?(?:(?:just|finally|already) )?';
// First names that are written with a hyphen, not any two joined words.
const _joinedName =
    '(?:(?:jean|marie|anne|pierre|louis)-(?:paul|pierre|luc|marc|claude|louis|'
    'michel|jacques|francois|françois|baptiste|christophe|yves|marie|anne|'
    'claire|laure|louise|sophie|therese|thérèse)|'
    '(?:hans|karl|klaus)-(?:peter|heinz|jurgen|dieter|josef)|'
    '(?:anna|eva)-(?:lena|maria|sophie))';
// No name that is a word as well (Deniz, Can, Bahar).
const _nameTr =
    '(?:ahmet|mehmet|mustafa|ali|huseyin|hasan|ibrahim|ismail|osman|yusuf|'
    'murat|omer|ramazan|halil|suleyman|abdullah|mahmut|recep|salih|fatih|'
    'kadir|emre|hakan|serkan|burak|kemal|orhan|kaan|'
    'ayse|fatma|emine|hatice|zeynep|elif|meryem|serife|zehra|sultan|hanife|'
    'merve|busra|esra|kubra|ozlem|hulya|selin|tugba)';
const _kinTr =
    '(?:abla|abi|agabey|anne|baba|dede|babaanne|anneanne|teyze|hala|amca|dayi)';

final _cameIn = [
  '(?:i |we )?(?:(?:just|finally) )?(?:received|got) (?:the |my |our )?'
      'child support(?: payment)?:? $_sum',
  '(?:my|our) (?:client|customer|tenant|buyer) $_joinedName '
      '$_done(?:sent|wired|transferred) $_sum',
  '(?:the )?bride and groom ${_done}paid (?:my|our) (?:invoice|fee) $_sum',
  'the company i work for ${_done}paid my (?:wages?|salary) $_sum',
  '(?:$_nameTr|$_kinTr) bana $_sum geldi',
].map(_whole).toList();

// ── Open ─────────────────────────────────────────────────────────────────

const _payer =
    '(?:my|our|the) (?:(?:new|old|former|regular) )?'
    '(?:tenants?|clients?|customers?|employer|buyers?)';
const _sent =
    '$_done(?:(?:sent|wired|transferred|deposited)'
    '(?: (?:the|his|her|their) (?:rent|deposit|money|payment))?|'
    'paid (?:the|his|her|their) (?:rent|deposit))';
const _aside =
    'an? (?:(?:really|very) )?(?:nice|great|good|lovely|kind|regular|new|old) '
    '(?:guy|man|woman|lady|person|couple|one|client|customer|friend)';
const _gotInTouch =
    '(?:called|rang|phoned|texted|emailed|wrote|messaged|visited|'
    '(?:came|stopped|dropped) (?:by|over)|came)';

// In Portugal "renda" is mostly the rent one pays, in Brazil an income.
const _renda = 'renda $_number|renda $_sum|$_sum renda';

const _tenantDe = '(?:(?:der|die|mein|meine|unser|unsere) )?mieter(?:in)?';
const _movedDe = '(?:uberwiesen|bezahlt|gezahlt|eingezahlt|geschickt|gesendet)';
const _rentDe =
    '(?:mir |uns )?(?:schon |endlich )?(?:'
    '(?:(?:die|seine|ihre) )?miete(?: von)? $_movedDe[,:]? $_sum|'
    '(?:(?:(?:die|seine|ihre) )?miete(?: von)? )?$_sum'
    '(?: (?:fur die )?miete)? $_movedDe)';
const _de =
    '$_tenantDe (?:hat|haben) $_rentDe|(?:heute|gestern) (?:hat|haben) '
    '$_tenantDe $_rentDe';

const _rentEs = '(?:alquiler|renta|arriendo)';
const _es =
    '(?:(?:el|la|los|las|mis?|nuestr[oa]s?) )?(?:inquilin|arrendatari)[oa]s? '
    '(?:ya )?(?:me |nos )?(?:ya )?(?:pag[oó]|pagaron|envi[oó]|enviaron|'
    'transfiri[oó]|transfirieron|deposit[oó]|depositaron|ingres[oó]|mand[oó]|'
    '(?:ha|han) (?:pagado|enviado|transferido|depositado|ingresado|mandado))'
    '(?: (?:(?:el|la|su) $_rentEs(?: de)?[,:]? $_sum|'
    '$_sum(?: (?:de|del|por el|por la) $_rentEs)?))';

const _fr =
    "(?:(?:le|la|les|mon|ma|mes|notre|nos) )?locataires? (?:m'|nous )?"
    '(?:a|ont) (?:d[eé]j[aà] |enfin )?'
    '(?:pay|vers|vir|envoy|r[eé]gl|transf[eé]r)[eé] '
    '(?:(?:le|son|leur) loyer(?: de)?[,:]? $_sum|'
    '$_sum(?: (?:de|pour le) loyer)?)';

const _it =
    "(?:l'|(?:il|la|gli|le|il mio|la mia|i miei|il nostro) )?"
    '(?:inquilin[oaie]|affittuari[oa]?) (?:mi |ci )?(?:ha|hanno) '
    '(?:gi[aà] |finalmente )?'
    '(?:pagato|versato|inviato|mandato|bonificato|trasferito) '
    "(?:(?:l'affitto|il canone)(?: di)?[,:]? $_sum|"
    "$_sum(?: (?:di |per l')affitto)?)";

// "kasabımdan et 400 lira geldi": what came is the meat.
const _goodsTr =
    '(?:(?:kasabim|manavim|bakkalim|doktorum|firincim|eczacim)dan|'
    '(?:terzim|discim|kuaforum|berberim|cicekcim)den) '
    '(?:(?:et|kiyma|tavuk|meyve|sebze|ekmek|ilac|krem|cicek|elbise|pantolon|'
    'gomlek|ceket|etek) $_sum|$_sum (?:et|kiyma|tavuk|meyve|sebze|ekmek|ilac|'
    'krem|cicek|elbise|pantolon|gomlek|ceket|etek)) geldi|'
    '(?:bankadan|bankamdan) (?:komisyon|masraf|kesinti) $_sum geldi';
const _boughtTr =
    '(?:bir |yeni )?(?:ayakkabi|elbise|telefon|ceket|canta|pantolon|gomlek|'
    'kitap|mont|kulaklik|oyuncak|hediye)';
const _paydayTr =
    'maas(?:im)? yatti (?:$_boughtTr aldi[mk] $_sum|'
    '$_sum $_boughtTr aldi[mk])';

final _named = _whole('$_payer, \\p{L}+(?: \\p{L}+)?, $_sent $_sum');
final _nameWritten = RegExp(
  r', *\p{Lu}\p{Ll}+(?: +\p{Lu}\p{Ll}+)? *,',
  unicode: true,
);
final _open = [
  _renda,
  _de,
  _es,
  _fr,
  _it,
  '$_payer, $_aside, $_sent $_sum',
  '$_payer $_gotInTouch, $_sent $_sum',
  'me and $_payer $_sent $_sum',
  '(?:this|last) (?:summer|winter|spring|autumn|fall|semester|term|season) '
      '(?:(?:just|finally) )?paid (?:my|our) (?:fees?|invoice) $_sum',
  '(?:the|my|our) (?:dentist|doctor|vet|landlord|landlady|plumber|'
      'electrician|mechanic) ${_done}paid (?:my|our) (?:invoice|fees?) $_sum',
  _goodsTr,
  _paydayTr,
].map(_whole).toList();

/// What [text], the whole text of the person, tells; null when a word is left
/// over.
CaptureTold? captureToldOf(String text) {
  final raw = text.trim();
  if (raw.contains(RegExp(r'[\n\r;]'))) return null;
  final s = captureFold(
    readSpelledNumbers(raw).text,
  ).replaceAll(RegExp(r'\s+'), ' ').replaceFirst(RegExp(r'[.!]$'), '');
  if (_cameIn.any((r) => r.hasMatch(s))) return CaptureTold.cameIn;
  return _open.any((r) => r.hasMatch(s)) ||
          (_named.hasMatch(s) && _nameWritten.hasMatch(raw))
      ? CaptureTold.open
      : null;
}

final _anySum = RegExp(_sum, unicode: true);

/// [text] names one sum of money.
bool captureOneSum(String text) =>
    _anySum.allMatches(captureFold(readSpelledNumbers(text).text)).length == 1;
