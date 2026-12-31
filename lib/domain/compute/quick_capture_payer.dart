part of 'quick_capture_claim.dart';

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
// "finally", "quickly": a closed list, because "Shelly" and "family" end the
// same way.
const _months =
    'january|february|march|april|may|june|july|august|september|october|november|december';
const _manner =
    '(?:final|recent|quick|slow|actual|apparent|eventual|happi|sad|lucki|unfortunate|fortunate|'
    'hopeful|obvious|usual|normal|general|month|week|year|dai|ear|on|near|bare|hard|most|part|'
    'ful|complete|total|exact|direct|immediate|sudden|unexpected|surprising|official|personal|'
    'proper|prompt|kind|nice|bad|glad|grateful|proud|quiet|secret|definite|certain|sure|probab|'
    'possib|simp|real|easi|brief|late|previous|current|initial|original|separate|joint|manual|'
    'automatical|electronical|digital|physical|reluctant|accidental|mistaken|repeated|regular|'
    'occasional|rare|frequent)ly';

// "yesterday", "on monday", "2 days ago", "finally", in front of a clause.
final _whenBefore = RegExp(
  r'^\s*(?:(?:and|so|then|also|but|just|'
  '$_manner|'
  r'today|yesterday|tonight|'
  r'(?:(?:on|in|this|last|early|late)\s+)*(?:(?:mon|tues|wednes|thurs|fri|satur|sun)day|'
  r'morning|afternoon|evening|night|noon|week|weekend|month|year)|'
  '(?:(?:in|on|this|last|early|late)\\s+)+(?:$_months)(?:\\s+\\d+(?:st|nd|rd|th)?)?|'
  '(?:$_months)\\s+\\d+(?:st|nd|rd|th)?|'
  r'\d+\s+(?:days?|weeks?|months?)\s+ago)(?:\s+|$))+',
  unicode: true,
);
final _adverbs = _re(
  r'has|have|had|just|also|already|then|again|even|now|today|yesterday|upstairs|'
  'downstairs|abroad|$_manner',
);
// The same beside a payment of one's own: "for my client has sent" is not.
final _ownAdverbs = _whole(
  '(?: ?(?:just|also|already|then|again|now|today|yesterday|$_manner))*',
);
// "in Berlin", "from Spain", "of mine", between the person and the verb.
final _placeWords = RegExp(
  r'(?<!\p{L})(?:(?:in|from|at)\s+(?:(?:the|last|this|my)\s+)?\p{L}+|of (?:mine|ours))(?!\p{L})',
  unicode: true,
);
// "I" or "we" in front of the verb: one's own payment.
final _selfActs = RegExp(
  r"(?<![\p{L}'])(?<!(?:not|than|like|as|with|and not) )(?:i|we|i've|we've)\s+"
  '(?:(?:$_manner|just|also|already|then)\\s+)?\$',
  unicode: true,
);
// "client dinner paid the bill": what was paid for.
final _mealBetween = RegExp(
  r'^\s+(?:dinner|lunch|breakfast|brunch|drinks?|coffee|meal)\s+$',
);
final _meal = _re(r'dinner|lunch|breakfast|brunch|drinks?|coffee|meal');
// "returning customer", "german client": says which one, not what was done.
const _whichOne =
    r'(?:returning|existing|paying|recurring|ongoing|longstanding|wedding|consulting|coaching|'
    r'training|catering|cleaning|marketing|satisfied|retired|valued|delighted|married|'
    r'new|old|own|other|same|first|second|third|last|former|current|previous|regular|big|biggest|small|'
    r'great|good|best|nice|kind|lovely|generous|dear|private|corporate|foreign|local|important|'
    r'favou?rite|long|time|long-time|longtime|loyal|happy|rich|young|older|upstairs|downstairs|'
    r'\p{L}{2,}(?:ish|ese|ian)|german|american|mexican|dutch|french|greek|swiss|korean|african|'
    r'one|two|three|few|several|many|all|both|every|each)';
// Only describes the word behind it: "for the new" is no phrase, while "for the
// wedding", "for the first time" and "for this" may end before the client.
final _describes = _whole(
  r'(?:(?:my|our|the|an?|their)(?: |$))?'
  r'(?:(?:new|old|former|current|previous|big|small|nice|dear|loyal)(?: |$))*',
);
final _joins = _re('and|but|so|then|while|because');

/// Money a tenant, a client, an employer or a buyer sends: [income] when that
/// person is the one who acts, [out] when it is surely one's own payment,
/// [ask] when the words leave it open, null when they name nobody. [raw] has
/// the letters as written.
MoneyMeaning? _payerMeaning(String f, String raw) {
  f = _signsEnd(f);
  raw = _signsEnd(raw);
  MoneyMeaning? found;
  for (final act in _payerActs.allMatches(f)) {
    final named = _payer.allMatches(f.substring(0, act.start)).lastOrNull;
    if (named == null) continue;
    final clauses = f.substring(0, named.start).split(_clauseEnd);
    var one = _whoActs(
      clauses.last,
      f.substring(named.end, act.start),
      raw.length == f.length ? raw.substring(named.end, act.start) : '',
      several: named[0]!.endsWith('s'),
      ownDeed: act[0]!.endsWith('bill') || act[0]!.startsWith('sent'),
      bill: act[0]!.endsWith('bill'),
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
    if (one == MoneyMeaning.out &&
        !_selfActs.hasMatch(f.substring(0, act.start)) &&
        (!_onlyTimes(clauses.take(clauses.length - 1)) ||
            _otherActs.hasMatch(f.substring(act.end)))) {
      one = MoneyMeaning.ask;
    }
    if (one == MoneyMeaning.ask ||
        (one == MoneyMeaning.out && found == MoneyMeaning.income)) {
      return MoneyMeaning.ask;
    }
    found = one;
  }
  return found;
}

// ── Words around the payer that are known ─────────────────────────────────
//
// Nothing is decided from a word that is not known: what stands in front of
// the payment verb has to be used up by these, or it is asked.

const _anyDet =
    r'(?:my|our|the|an?|his|her|their|this|that|these|those|another|some|your|its)';
const _aside =
    r"(?:has|have|had|having|will|would|did|do|am|been|just|also|already|then|again|even|now|"
    r'still|soon|once|twice|always|too|well|instead|yet|maybe|later|earlier|early|late|online|'
    r'offline|here|there|home|abroad|outside|inside|upstairs|downstairs|myself|ourselves|'
    r'together|today|yesterday|tonight|so|and|but|hi|hey|hello|ok|okay|yes|yep|oh|'
    r'(?:good )?(?:morning|afternoon|evening|night)|'
    '$_manner)';
const _spell =
    r'(?:time|day|moment|while|minute|hour|week|weekend|month|year|morning|afternoon|evening|'
    r'night|noon|(?:mon|tues|wednes|thurs|fri|satur|sun)day)s?';
const _event =
    '(?:$_spell|'
    r'lunch|dinner|breakfast|brunch|coffee|drinks|work|midday|midnight|lunchtime|class|training|'
    r'practice|meeting|call|appointment|event|party|holidays?|vacation|break|shift|trip|visit|'
    r'end|beginning|start|middle|christmas|easter|birthday|session|lesson|workout|walk|'
    r'shower|way|last|first|once|long)';
const _means =
    r'(?:cards?|phone|app|cash|transfer|check|cheque|paypal|venmo|zelle|revolut|account|laptop|'
    r'computer|wallet|savings|money|website|site|browser|link|mail|email|post|full|advance|person|'
    r'autopay|invoice|instal?lments?|points|coins|euros?|dollars?)';
const _place =
    r'(?:gym|bank|office|station|school|shop|store|counter|desk|airport|hotel|home|train|bus|car|'
    r'taxi|cafe|library|hospital|clinic|kiosk|atm|town|city|front|reception|university|pool|club)';
const _with =
    r'(?:at|in|on|with|by|via|from|for|to|during|over|through|near|without|of|into|between|'
    r'about|using|around)';
const _after = r'(?:after|before|since|until|while|when)';
const _notNamed =
    '(?!(?:$_anyDet|$_with|$_after|$_payingParty|behalf|i|we|me|us|and|but|so|\\p{L}+ing)(?!\\p{L}))';
// "last week", "2 days ago", "in april", "the day before".
const _when =
    '(?:(?:$_anyDet |other |last |next |every |one |early |late |same )+$_spell(?! ago)|'
    '(?:$_with )?(?:(?:this|last|next|early|late|mid) )*(?:$_months)(?: \\d+(?:st|nd|rd|th)?)(?!\\p{L})|'
    '(?:in|on|by|since|this|last) (?:(?:this|last|next|early|late|mid) )*(?:$_months)|'
    '(?:(?:an?|one|two|three|few|couple|of|\\d+) )+$_spell ago|the day before(?: yesterday)?|right now)';
const _plain = '(?:new|old|own|other|same|local|big|small|nice)';
// "before lunch", "at the local bank", "with the company card".
const _known =
    '(?:(?:$_with|$_after)(?: $_anyDet)?(?: $_whichOne)* $_event|'
    '$_with(?: $_anyDet)?(?: (?:$_plain|credit|debit|bank|gift|post))* $_means|'
    '$_with(?: $_anyDet(?: $_plain)*)? $_place|'
    '$_with(?: $_anyDet)?(?: (?!$_anyDet )\\p{L}+){1,2} (?:$_means|$_event)|'
    '$_after(?: $_anyDet)? \\p{L}+ $_event)';
// "in Berlin", "with Tom", "for the logo": one word that is not known.
const _oneThing = '(?:$_with(?: $_anyDet(?: $_plain)*)? $_notNamed\\p{L}+)';

// "before meeting": may take the person that follows as its object.
final _takesPerson = RegExp(
  '(?<!(?<!\\p{L})(?:$_anyDet|good|this) )(?<!\\p{L})'
  r'(?:meeting|training|call|visit|walk|mail|email|post|phone|text|shower|transfer|check|\p{L}+(?<!morn|even)ing)$',
  unicode: true,
);

/// Nobody is named in the [clauses] in front of the one that pays.
bool _onlyTimes(Iterable<String> clauses) =>
    clauses.map(_plainWords).every((c) => c.isEmpty || _iLeftOut(c));

RegExp _whole(String words) => RegExp('^(?:$words)\$', unicode: true);
const _asideWords = '$_when|$_aside|$_known|$_oneThing';

// Only these leave "I" out for sure: no word in them can be the one who pays.
// "for that dad", "at the show promoter" and "with Tom" hold a word that is
// not known, so they are asked.
const _ownEvent =
    '(?:$_spell|'
    r'lunch|dinner|breakfast|brunch|coffee|drinks|work|midday|midnight|lunchtime|training|practice|'
    r'meeting|call|appointment|holidays?|vacation|break|shift|trip|visit|end|beginning|start|'
    r'middle|christmas|easter|birthday|session|lesson|workout|walk|shower|way|once)';
const _the = '(?:my|our|the|an?)';
const _ownPhrase =
    '$_when|$_aside|'
    // "from work paid my invoice": the firm may have.
    '(?!(?:from|by|with|for|of) (?:$_the )?work(?!\\p{L}))'
    '(?:$_with|$_after)(?: $_the)?(?: (?:$_plain|last|next|long|first|second|third))* $_ownEvent|'
    '(?:at|on|in|during|over|after|before|since|until) (?:this|that|these|those) $_ownEvent|'
    '(?:at|in|during|after|before) (?:$_the (?:\\p{L}+ )?)?'
    '(?:class|lesson|session|workout|practice|training|shift|meeting|appointment|walk|trip)|'
    '(?:with|by|via|using|from|on|through)(?: $_anyDet)?'
    '(?: (?:$_plain|credit|debit|bank|gift|company|business|work|family|joint|travel))* '
    '(?:cards?|phone|cash|transfer|check|cheque|account|laptop|computer|wallet|savings|money|link)|'
    'in (?:cash|full|advance|person|instal?lments?|points|coins|euros?|dollars?|time)|'
    '(?:with|by|via|using|from|on|through)(?: (?:my|our|the))? '
    '(?:paypal|venmo|zelle|revolut|app|website|site|browser|autopay|mail|email|post)|'
    'at(?: $_anyDet(?: $_plain)*)? $_place|(?:in|near|on)(?: $_the)? $_place|from home|'
    'at last|on time';
final _onlyOwn = _whole(_ownPhrase);
final _onlyOwnWeAll = _whole('$_ownPhrase|both|all');
// "In Berlin paid my fee": the name of a place opens the sentence.
final _inPlace = RegExp(r'^\s*[Ii]n \p{Lu}\p{Ll}+(?= )', unicode: true);
// "after lunch has paid" is somebody else; "just in" may be news.
final _notI = RegExp(r'(?:^| )has(?: |$)|^just in ');
bool _iLeftOut(String s) => !_notI.hasMatch(s) && _only(s, _onlyOwn);
// In front of "I": "my client said I", "and I"; not "the client that I" and
// "the clients Tom and I had".
final _beforeI = RegExp(
  r'(?<!\p{L})(?:and|but|so|then|(?:said|says|told \p{L}+)(?: that)?)$',
  unicode: true,
);
final _hadThem = _re('had|have|having|did|do|will|would|am|been');
final _justPaid = _whole('(?: ?(?:have|just|already|then|today))+');
final _which = _re('who|whom|whose|which');
final _onePhrase = _whole(_asideWords);
// In front of "the client": also "after the show".
const _beforeDet = '$_oneThing|$_after(?: $_anyDet)? $_notNamed\\p{L}+';
final _onePhraseNamed = _whole('$_asideWords|$_beforeDet');
final _firstPhrase = _whole('as \\p{L}+ed|$_when|$_aside|$_known');
final _firstBeforeDet = _whole(_beforeDet);
final _lastPhrase = RegExp(
  ' (?:$_when|$_aside|of (?:mine|ours)|in (?:full|advance|person|the end)|on time|at last|'
  '$_with(?: $_anyDet)? $_means)\$',
  unicode: true,
);
final _placeLast = RegExp(' $_with(?: $_anyDet)? \\p{L}+\$', unicode: true);
// A phrase has at most this many words; a clause with more than [_tooLong]
// words is not taken apart but asked.
const _phraseWords = 8;
const _tooLong = 40;

/// How many words at the start of [words] are used up by phrases of [one].
int _usedUp(List<String> words, RegExp one, [RegExp? beforeDet]) {
  final reached = List.filled(words.length + 1, false)..[0] = true;
  var far = 0;
  for (var i = 0; i < words.length; i++) {
    if (!reached[i]) continue;
    for (var j = i + 1; j <= words.length && j <= i + _phraseWords; j++) {
      if (reached[j]) continue;
      final phrase = words.sublist(i, j).join(' ');
      if (one.hasMatch(phrase) ||
          // "for the logo" counts in front of "the client" only.
          (beforeDet != null &&
              j < words.length &&
              _isAll(_anyDet, words[j]) &&
              beforeDet.hasMatch(phrase))) {
        reached[j] = true;
        if (j > far) far = j;
      }
    }
  }
  return far;
}

/// Every word of [s] is used up by phrases of [one].
bool _only(String s, RegExp one) {
  final words = s.isEmpty ? const <String>[] : s.split(' ');
  return words.length <= _tooLong && _usedUp(words, one) == words.length;
}

/// [s] without the phrases of [last] at its end.
String _without(String s, RegExp last) {
  while (last.hasMatch(s)) {
    s = s.replaceFirst(last, '');
  }
  return s;
}

/// The words of [s], one space between them; "w/" is "with".
String _plainWords(String s) => [
  for (final m in RegExp(
    r"[\p{L}'’\d]+(?:/(?=\s))?",
    unicode: true,
  ).allMatches(s))
    m[0] == 'w' || m[0] == 'w/' ? 'with' : m[0]!,
].join(' ');
bool _isAll(String words, String w) => _re(words).stringMatch(w) == w;

// "lunch with Tom and my client": both may be the company.
final _withSomeone = _re('with .* and');

final _startsLater = RegExp('^(?:after|at|during|over) ');

/// [before] stands in front of the named person, [between] in front of the
/// verb ([written]: the same words with their capitals); [several]: "clients";
/// [bill]: "paid the bill"; [ownDeed]: that or "sent", what one does as well
/// after a meal, unlike "deposited".
///
/// [MoneyMeaning.out] needs a sentence whose every word is known; the words
/// "client sent" alone say that money came in, so anything else is asked.
MoneyMeaning _whoActs(
  String before,
  String between,
  String written, {
  required bool several,
  required bool ownDeed,
  required bool bill,
}) {
  if (_selfActs.hasMatch(between)) return MoneyMeaning.out;
  // What stands in front of the noun phrase of the person.
  final clause = _plainWords(before.replaceFirst(_whenBefore, ''));
  final dets = RegExp(
    '(?<!\\p{L})$_det(?!\\p{L})',
    unicode: true,
  ).allMatches(clause);
  // Without "my" or "the" only a known word belongs to the person ("german
  // client"). In "a call with client" the "a" belongs to the call.
  final named = dets.isNotEmpty ? clause.substring(dets.last.end).trim() : '';
  final own = dets.isNotEmpty && !_prep.hasMatch(named);
  final outer = own
      ? clause.substring(0, dets.last.start).trim()
      : clause.replaceFirst(
          RegExp('(?:(?:^| )$_whichOne)+\$', unicode: true),
          '',
        );
  // "for the gig client": may be "for the gig, a client".
  final which = clause.substring(outer.length).trim();
  final gap = between.replaceAll(_adverbs, ' ').replaceAll(_placeWords, ' ');
  final sure =
      // "for my client Maria sent": Maria may be the one who sent.
      _ownAdverbs.hasMatch(_plainWords(between)) &&
      (_describes.hasMatch(which) || (several && _isAll('two|three', which)));
  final known = _only(outer, _onePhraseNamed) && !_takesPerson.hasMatch(outer);

  final and = RegExp(r'^(.*)\sand\s(.*)$').firstMatch(' $gap ');
  if (and != null) {
    // "met my client and sent": the same "I" goes on; "my tenant called and
    // sent", "my boss met a client and sent": open.
    return !known &&
            _ownAdverbs.hasMatch(and[2]!.trim()) &&
            _withThem.hasMatch(and[1]!.trim()) &&
            _metThem.hasMatch(outer)
        ? MoneyMeaning.out
        : MoneyMeaning.ask;
  }
  if (_mealBetween.hasMatch(between)) {
    // "after the client dinner paid the bill"; not "dad at the client dinner".
    return bill && (outer.isEmpty || _iLeftOut('$outer dinner'))
        ? MoneyMeaning.out
        : MoneyMeaning.ask;
  }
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
  // "for my client", "to my tenant" at the start: "I" is left out.
  if (outer == 'for' || outer == 'to') {
    return sure ? MoneyMeaning.out : MoneyMeaning.ask;
  }
  final with_ = RegExp(
    r'^(?:(?:after|at|during|over) )?(?:an? |the )?(\p{L}+) with$',
    unicode: true,
  ).firstMatch(outer);
  if (with_ != null && _meal.hasMatch(with_[1]!)) {
    // "after lunch with my client sent": the time of what the client did?
    return sure && (bill || (ownDeed && !_startsLater.hasMatch(outer)))
        ? MoneyMeaning.out
        : MoneyMeaning.ask;
  }
  // "one of my clients"; "... and my client".
  return known ||
          RegExp(
                r'(?:^|(?<!\p{L})(?:and|but|so|then|because|while|that|told me|said|says) )(?:(?:one|some|two|three|both|all|another) of )?$',
                unicode: true,
              ).hasMatch('$outer ') &&
              !_withSomeone.hasMatch(outer)
      ? MoneyMeaning.income
      : MoneyMeaning.ask;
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
// What one pays oneself, said in full. "the fee", "consulting bill", "their
// rent", "my bill" and "the insurance" may as well be money that comes in.
final _ownBill = _whole(
  '(?:(?:(?:my|our|the|this|a|$_plain|$_spell|monthly|weekly|yearly) )*'
  r'(?:rent|mortgage|(?:(?:income|property|road|car) )?tax(?:es)?|'
  r'(?:(?:parking|speeding|traffic|library) )?fines?|(?:parking|speeding|traffic) tickets?|'
  r'(?:(?:electric|electricity|gas|water|power|phone|internet|heating|utility|restaurant|'
  r'hospital|credit card) bills?)|'
  r'(?:car|home|house|health|dental|travel|pet) insurance))',
);
// Who is paid and is not oneself.
const _paidParty =
    r'(?:landlord|landlady|agent|agency|council|city|state|government|school|doctor|dentist|'
    r'hospital|plumber|electrician|insurer|insurance company|tax office)';
// "in cash", "for december", "to my landlord": says nothing about money that
// came in. Any other place or person after "got paid" leaves it open.
final _afterPaid = _whole(
  '$_when|$_aside|(?:by|with|from|using)(?: $_anyDet)?(?: (?:$_plain|credit|debit|bank))* $_means|'
  'in (?:cash|full|advance|person|euros|dollars|instal?lments)|on time|'
  'for (?:$_anyDet )?(?:(?:last|next) )?(?:$_spell|$_months)|'
  'to $_anyDet(?: $_plain)? $_paidParty',
);
final _sums = RegExp(
  r'[$€£₺]?\s?\d[\d.,]*\s?(?:k|usd|eur|gbp|try|tl|lira|dollars?|euros?|pounds?|bucks|quid)?(?!\p{L})',
  unicode: true,
);

/// Who got paid: [income] for the person, [out] for a bill of one's own, [ask]
/// for everything else, null when nothing got paid.
MoneyMeaning? _paidMeaning(String f) {
  f = _signsEnd(f);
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
  final clauses = f.substring(0, m.start).split(_clauseEnd);
  final subject = clauses.last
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
          '(?:\\s+(?:has|have|had|just|already|also|$_manner))+\\s*\$',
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
  return _ownBill.hasMatch(subject) &&
          _gotPaid.allMatches(f).length == 1 &&
          _onlyTimes(clauses.take(clauses.length - 1)) &&
          _only(
            _plainWords(f.substring(m.end).replaceAll(_sums, ' ')),
            _afterPaid,
          )
      ? MoneyMeaning.out
      : MoneyMeaning.ask;
}

// "client finally paid my invoice": the subject has to name somebody else.
const _paidMineWords =
    'paid (?:my|our) (?:invoice|salary|wages?|fee|commission)';
final _paidMine = _re(_paidMineWords);
const _self = r"(?:i|we|i've|we've|ive|i'd|we'd|i'll|we'll)";
// "me and Tom" is one phrase, "the client who likes Tom and me" is not.
const _notWho =
    '(?!(?:who|whom|whose|that|which|has|have|had|$_with|$_after|and|but|so|then)(?!\\p{L}))';
// One person beside me; "agency representing Tom and me" may pay.
const _beside = '(?:$_anyDet )?$_notWho(?!$_anyDet )\\p{L}+';
const _littleWords = '(?: (?:have|just|also|already|then|today|$_manner))*';
final _selfAndOther = RegExp(
  '^(?:(?:me|myself|us) and $_beside|(?:the )?(?:both|two|three|all) of us|'
  '$_beside and (?:me|i|myself|us))$_littleWords\$',
  unicode: true,
);
final _meAnd = _re('(?:me|us|myself) and|and (?:me|us|myself)');
// "at the training", "by bank" before a word without "the": it may still
// belong to that place ("at the training company").
final _openPlace = RegExp(
  '(?<!\\p{L})(?:(?:$_with|$_after) $_anyDet(?: \\p{L}+)+|'
  '$_with(?: \\p{L}+)* (?:$_place|$_means))\$',
  unicode: true,
);
final _prep = _re('$_with|like|$_after|w');
const _someoneWord = 'they|he|she|who|someone|somebody|everyone|everybody';
// Who pays for work, also without "my" or "the".
const _payingParty =
    '(?:$_someoneWord|'
    r'(?:tenant|client|customer|employer|buyer|boss|manager|landlord|publisher|sponsor|patient|student|'
    r'agency|company|studio|insurer|insurance|payroll|accounting|government|firm|office|brand)s?)';
// What one pays with or for, and people one shares a purse with: they are
// named in front of the verb without paying for work.
const _notAPayer =
    '(?:$_means|$_event|'
    r'(?:half|share|rest|amount|bill|rent|fee|payment|receipt|'
    r'wife|husband|partner|spouse|mom|mum|mother|dad|father|parents?|brother|sister|son|daughter|'
    r'family|grandma|grandpa|uncle|aunt|friend|roommate|flatmate|girlfriend|boyfriend)s?)';
// "went to the gym and paid": the clause before starts with one's own deed;
// "approved and paid" may be the client.
const _deed =
    '(?:went|did|took|ate|had|got|came|drove|ran|saw|met|made|left|found|bought|sent|spent|paid|'
    'gave|told|spoke|wrote|sat|stood|woke|forgot|lost|brought|worried|worked|walked|waited|visited|'
    'stopped|cooked|cleaned|trained|talked|ordered|parked|rushed|travelled|traveled)';
final _ownDeed = RegExp('^$_deed(?!\\p{L})', unicode: true);
// What one does with a client before one pays: "ran into", "went to see",
// "had lunch with", "lunch with". Nobody else is named in it.
const _meals =
    '(?:$_the )?(?:(?:quick|long|nice|late|early|$_whichOne) )?'
    '(?:dinner|lunch|breakfast|brunch|drinks?|coffee|meal|call|meeting|chat|walk)';
final _metThem = _whole(
  '(?:(?:i|we) )?(?:(?:just|also|already|then|today|yesterday|$_manner) )*'
  '(?:(?:$_deed|asked|called|heard(?= from)|thanked|invited|hosted|treated|texted|emailed|messaged|phoned|'
  'rang|picked|joined|helped|greeted|hugged|congratulated|reminded|informed|updated|answered)'
  '(?: (?:to see|to meet|to visit|to|with|from|into|for|up|out with|over to))?|'
  '(?:$_deed (?:to |out for |out to |for )?)?$_meals with)',
);
final _withThem = _whole(
  '|out|(?:out )?(?:to|for) (?:$_meals|(?:an? |the )?(?:movies?|concert|show|game|museum|airport|station))',
);

final _ownPay = _re('salary|wages?');
final _namesPayer = _re(_payingParty);
// Behind these the one of the clause before goes on; not behind "that",
// "because" and "while".
final _sameOne = RegExp(r'(?:^| )(?:and|then|but|so)$');
final _joinWord = _re('and|but|so|then|while|because');

/// "paid my invoice": [income] when the subject names another person or a
/// company, [out] when it is one's own payment, [ask] when it stays open.
/// [raw] has the letters as written.
MoneyMeaning? _paidMineMeaning(String f, String raw) {
  f = _signsEnd(f);
  raw = _signsEnd(raw);
  MoneyMeaning? found;
  for (final m in _paidMine.allMatches(f)) {
    var one = _paidMineAt(m, f, raw);
    if (one == MoneyMeaning.out &&
        _paidMineAlone.matchAsPrefix(f, m.start) != null &&
        !(_iPay(f.substring(0, m.start)) && _saysNoOther(f.substring(m.end)))) {
      one = MoneyMeaning.ask;
    }
    if (found != null && one != found) return MoneyMeaning.ask;
    found = one;
  }
  return found;
}

MoneyMeaning _paidMineAt(RegExpMatch m, String f, String raw) {
  final from = f.substring(0, m.start).lastIndexOf(RegExp('[.,;:!]')) + 1;
  final clause = _plainWords(f.substring(from, m.start));
  if (clause.split(' ').length > _tooLong) return MoneyMeaning.ask;
  String asideOf(String s) {
    final words = s.split(' ');
    return words.take(_usedUp(words, _firstPhrase, _firstBeforeDet)).join(' ');
  }

  String afterAside(String s) => s.substring(asideOf(s).length).trim();
  final inPlace = from == 0 && _inPlace.hasMatch(raw);
  if (_selfAndOther.hasMatch(afterAside(clause)) ||
      _iLeftOut(inPlace ? clause.split(' ').skip(2).join(' ') : clause)) {
    // "yesterday paid my salary": nobody pays that to oneself.
    return _ownPay.hasMatch(m[0]!) && !_selfAndOther.hasMatch(clause)
        ? MoneyMeaning.ask
        : MoneyMeaning.out;
  }
  // "I today", "we both", "my client said I"; not "the firm I had last year".
  final self = RegExp(
    '^((?:.* )?)$_self(?: |\$)',
    unicode: true,
  ).firstMatch(clause);
  if (self != null) {
    final between = clause.substring(self.end);
    final before = self[1]!.trim();
    if (between.isEmpty ||
        (_only(between, _onlyOwnWeAll) &&
            (before.isEmpty ||
                _iLeftOut(before) ||
                (_beforeI.hasMatch(before) &&
                    (_justPaid.hasMatch(between) ||
                        !_hadThem.hasMatch(between)) &&
                    !_which.hasMatch(before))))) {
      return MoneyMeaning.out;
    }
  }
  // Nobody is named, but a word is not known: "for that dad", "with Tom".
  if (_only(clause, _onePhrase)) return MoneyMeaning.ask;

  // The last clause: "heard that the client", "finished and the client".
  final join = RegExp(
    '^(.*?)(?:^| )(?:and|but|so|then|while|because|(?<!(?:^| )(?:$_with|$_after) |^)that) ?'
    r'((?:(?!(?<!\p{L})(?:and|but|so|then|while|because)(?!\p{L})).)*)$',
    unicode: true,
  ).firstMatch(clause);
  final last = join == null ? clause : join[2]!.trim();
  if (join != null && _only(last, _onePhrase)) {
    // "went to the gym and paid": one's own; "my client called and paid",
    // "I sent it and dad came and paid": open.
    final earlier = afterAside(join[1]!.split(_joinWord).last.trim());
    final mine = RegExp('^$_self (?=$_deed)', unicode: true);
    final link = clause.substring(0, clause.length - last.length).trim();
    // "met the client that paid", "met the client who called and finally
    // paid": the client may have paid. "met the client and paid" is one's own.
    return _iLeftOut(last) &&
            _sameOne.hasMatch(link) &&
            _ownDeed.hasMatch(earlier.replaceFirst(mine, '')) &&
            ((last.isEmpty && !link.endsWith('but') && !link.endsWith('so')) ||
                (!_which.hasMatch(earlier) && !_namesPayer.hasMatch(earlier)))
        ? MoneyMeaning.out
        : MoneyMeaning.ask;
  }

  // What stands right before the verb, without times and the like.
  final aside = asideOf(last);
  if (_takesPerson.hasMatch(aside) || _meAnd.hasMatch(clause)) {
    return MoneyMeaning.ask;
  }
  var who = _without(
    afterAside(last),
    _lastPhrase,
  ).replaceFirst(RegExp(r'^(?:one|some|two|three|both|all|another) of '), '');
  final placeless = _without(who, _placeLast); // "the client in Rome"
  if (_isAll(_payingParty, placeless.split(' ').last)) who = placeless;
  final words = who.split(' ');
  final det = _isAll(_anyDet, words.first);
  final named = det ? words.skip(1).toList() : words;
  if (who.isEmpty ||
      named.isEmpty ||
      // "the kids are registered paid my fee": two sentences.
      named.any(
        (w) => _isAll('is|are|was|were|am|be|got|came|went|\\p{L}+ed', w),
      ) ||
      named.length > 3 ||
      (!det && _openPlace.hasMatch(aside)) ||
      named.any((w) => _isAll('$_anyDet|$_self|$_with|$_after', w)) ||
      _isAll(_notAPayer, named.last) ||
      // "he paid my fee": as a favour or for work.
      (_isAll(_someoneWord, named.last) && m[0]!.endsWith('fee'))) {
    return MoneyMeaning.ask;
  }
  if (det ||
      (_isAll(_payingParty, named.last) &&
          named.take(named.length - 1).every((w) => _isAll(_whichOne, w)))) {
    return MoneyMeaning.income;
  }
  // "Studio North", "today Acme": a capital helps where the sentence is
  // written small. The capital of the first word alone proves nothing.
  final at = f.lastIndexOf(who, m.start);
  if (raw.length != f.length || at < 0) return MoneyMeaning.ask;
  final small = raw.substring(m.start, m.end) == m[0];
  final capital = RegExp(r'^\p{Lu}', unicode: true);
  final first = f.substring(0, at).trim().isEmpty;
  return small &&
          !(first && named.length == 1) &&
          !named.any((w) => _isAll('$_months|$_aside|$_spell', w)) &&
          raw.substring(at, at + who.length).split(' ').every(capital.hasMatch)
      ? MoneyMeaning.income
      : MoneyMeaning.ask;
}

// ── The few sentences in which one surely pays oneself ────────────────────
//
// Where the words alone say that money came in ("finally paid my invoice"),
// an expense is sure only when the one who pays is named and is oneself:
//   1. "yesterday I still", "we both": "I" opens the sentence, and only times,
//      places and means stand around it;
//   2. "me and Tom", "my wife and me", "both of us" open the sentence.
// "I" as the very next word ("my client said I paid") is sure by the words
// alone.
// Everything else is asked, also a sentence without "I": the one who pays may
// stand in the sentence before ("Emily called, finally paid my invoice").
// The shapes with a client in them ("for my client sent", "saw my tenant and
// sent", "lunch with a client paid the bill") stand in [_whoActs].

final _iWithPhrases = RegExp('^(.*?)(?:^| )$_self(?: (.*))?\$', unicode: true);

/// [before] is all that stands in front of "paid my invoice".
bool _iPay(String before) {
  final all = _plainWords(before);
  if (_clauseEnd.hasMatch(before) || all.split(' ').length > _tooLong) {
    return false;
  }
  if (_selfAndOther.hasMatch(all)) return true;
  final i = _iWithPhrases.firstMatch(all);
  return i != null &&
      (i[1]!.isEmpty || _iLeftOut(i[1]!)) &&
      _only(i[2] ?? '', _onlyOwnWeAll);
}

final _clauseEnd = RegExp('[.,;:!?]');

// Behind the payment: how, when and to whom, but nobody else who acts.
final _afterMine = _whole(
  '$_ownPhrase|to $_anyDet(?: $_plain)? $_paidParty|to \\p{L}+|'
  '(?:each|every|per|a) (?:day|week|month|year)|for (?:$_anyDet )?(?:$_spell|$_months)',
);
bool _saysNoOther(String after) =>
    _only(_plainWords(after.replaceAll(_sums, ' ')), _afterMine);
final _otherActs = _re(
  '$_someoneWord|and|but|so|then|because|while|that|by (?!(?:$_anyDet )?(?:$_plain )?$_means)',
);

// ── What the words alone say, and the sentences that overrule them ───────

final _signs = RegExp(
  r"(?<![\p{L}\d])[-/]|[-/](?![\p{L}\d]|(?<=(?<!\p{L})[Ww]/) )|\n|"
  r"[^\p{L}\p{M}\d\s\p{Sc}'’.,;:!?%/-]",
  unicode: true,
);

/// A dash, a bracket, an emoji ends a clause as a full stop does. Of the same
/// length as [s].
String _signsEnd(String s) =>
    s.replaceAllMapped(_signs, (m) => '.' * m[0]!.length);

// Money of a person who is named anywhere before the verb.
final _wordsPay = _re(
  r'sold|(?:got|been|was) paid|(?:gave|sent) me|'
  r'(?:tenants?|clients?|customers?|employer|buyers?)(?= .*(?<!\p{L})(?:sent(?! (?:back|me back|(?:(?:me|the|an?|his|her|their) )*(?:invoice|bill)))|transferred|wired|deposited|'
  r'paid (?:the |his |her |their )?(?:rent|invoice|bill|deposit))(?!\p{L}))|'
  r'(?:kiraci|musteri|alici|isveren|patron)(?:m|miz|lar|lari|si)?(?= .*(?<!\p{L})(?<!fatura |faturayi |faturasini )(?:gonderdi|yatirdi|yolladi|havale etti)(?!\p{L}))',
);
final _wordsToMe = _re(
  r'(?:kiraci|patron|musteri|isveren|sirket)(?:m|im|si|mi?z|imiz|ler|lar)?(?=.*(?<!\p{L})(?:gonderdi|yolladi|verdi|yatirdi)(?!\p{L}))',
);

/// The words alone, wherever they stand, say that money came in.
bool _wordsEarn(String f) =>
    _earnedVerb.hasMatch(f) || _wordsPay.hasMatch(f) || _wordsGive(f);
bool _wordsGive(String f) =>
    !_notToMe.hasMatch(f) &&
    (_cameToMe.hasMatch(f) ||
        _paidMineAlone.hasMatch(f) ||
        _wordsToMe.hasMatch(f));

/// The words alone leave it to another person: no answer to go against.
bool _saysNothing(String f) =>
    _otherEn.hasMatch(f) || (_othersVerb.hasMatch(f) && !_wordsGive(f));

// "my boss already paid my commission", "they have just paid our invoice".
final _opensPayer = RegExp(
  '^(?:(?:$_someoneWord|(?:$_anyDet )?(?:$_whichOne )*$_payingParty)$_littleWords'
  '(?: has)?$_littleWords $_paidMineWords|'
  '(?:my|our) invoices?$_littleWords were paid)(?=\\s)',
  unicode: true,
);
// "my client said I paid", "my tenant left and I paid": the very next word.
final _iRightBefore = RegExp(
  "(?<![\\p{L}'])(?<!(?:not|than|like|as|with) )(?:i|we|i've|we've)\\s+\$",
  unicode: true,
);
final _bringsIn = _re(
  'who|whom|whose|which|(?<!(?:said|says|told \\p{L}+|told $_anyDet \\p{L}+) )that',
);

// "600 dollars" and nothing else, up to the end of the text.
const _onlySum =
    r'\s*(?:\p{Sc}\s?)?\d[\d.,]*\s?(?:\p{Sc}|(?:k|usd|eur|gbp|try|tl|lira|dollars?|euros?|pounds?|bucks|quid)(?!\p{L}))?\s*[.!]*$';
final _sumEnds = RegExp('^$_onlySum', unicode: true);
final _soldMeEnds = RegExp(
  '${_soldMeThing.pattern.substring(0, _soldMeThing.pattern.length - 2)}$_onlySum',
  unicode: true,
);

/// A sentence that opens with a shape in which the one who pays is certain,
/// and that says nothing behind the payment but its sum. "the client already
/// paid my invoice, dinner was 60 dollars" and "our invoices were paid to the
/// plumber 600 dollars" are asked: the sum may belong to something else.
bool _opensSure(String f, MoneyMeaning told) {
  final s = _signsEnd(f).trim();
  if (told == MoneyMeaning.income) {
    final opens = _opensPayer.firstMatch(s);
    return opens != null
        ? _sumEnds.hasMatch(s.substring(opens.end))
        : _buyerTr.hasMatch(f) && _payerMeaningTr(f) == MoneyMeaning.income;
  }
  if (_soldMeEnds.hasMatch(s)) return true;
  final acts = [
    ..._paidMine.allMatches(s),
    ..._payerActs.allMatches(s),
    ..._gotPaid.allMatches(s),
  ];
  if (acts.length != 1) return false;
  final act = acts.single;
  final before = s.substring(0, act.start);
  var after = s.substring(act.end);
  // "sent the rent 500 dollars".
  if (act[0] == 'sent') {
    after = after.replaceFirst(
      RegExp(r'^ (?:the |my |our )?(?:rent|money|payment|deposit)(?=\s)'),
      '',
    );
  }
  if (!_sumEnds.hasMatch(after)) return false;
  if (_iRightBefore.hasMatch(before)) return !_bringsIn.hasMatch(before);
  if (_selfActs.hasMatch(before)) return _iPay(before);
  // Every other shape is one clause from the first word to the verb.
  return !_clauseEnd.hasMatch(before);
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
      .replaceAll(_beforeSum, ' ');
  // "received (80 dollars)", "received ✅ 80 dollars" name nothing.
  final words = _wordsOf(thing);
  return words.isNotEmpty && !_moneyNoun.hasMatch(words.last);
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
  '$_payerNames(?=.*(?<!\\p{L})(?<!fatura |faturayi |faturasini )'
  '(?:gonderdi|yatirdi|yolladi|havale etti|verdi)(?!\\p{L}))',
);
final _givesTr = _re('gonderdi|yatirdi|yolladi|havale etti|verdi');
const _moneyTr =
    r'(?:para|kira|odeme|maas|avans|prim|ikramiye|harcli|ucret|depozito|kapora|aidat|'
    r'havale|eft|komisyon|bahsis|faiz|temettu|iade|burs|tazminat|nafaka|destek|yardim|'
    r'alaca[kg]|hakedis|mesai|kazanc|gelir|telif|taksit|bakiye|borc|kar pay|odul|yevmiye|kalan|yari|pesinat|tutar|bedel)\p{L}*|cek|ceki';
const _smallTr =
    r"(?:tl|lira|dolar|euro|avro|sterlin|usd|eur|gbp|try)\p{L}*|bana|bize|hesabima|hesabimiza|"
    r'cebime|kartima|bankama|cuzdanima|ibanima|bankaya|bankadan|bugun|dun|simdi|sabah|aksam|ogle\p{L}*|gece|bu|gecen|hafta|ay|yil|ayi|ayin|'
    r'nihayet|sonunda|hemen|yine|gene|de|da|ve|tam|toplam|yaklasik|net|bin|milyon|yarim|'
    r'pazartesi|sali|carsamba|persembe|cuma|cumartesi|pazar|geldi|yatti|gecti|'
    r'ocak|subat|mart|nisan|mayis|haziran|temmuz|agustos|eylul|ekim|kasim|aralik';
final _moneyWordsTr = _re('$_moneyTr|$_smallTr');
final _smallWordsTr = _re(_smallTr);
// "kuryeye", "çaycıya": given to somebody else.
final _toOtherTr = _re(
  r"(?!(?:bankaya|hesabina|nihayet|kartina)(?!\p{L}))\p{L}{3,}'?[yn][ae]",
);

// "kiracı faturayı 900 lira gönderdi": a bill came, not money.
final _billTr = _re(r'(?:fatura|hesap|ceza|masraf|gider|vergi)\p{L}*');

final _buyerTr = _re(r'alici\p{L}*');
final _andTr = _re('ve');
final _worthTr = RegExp(
  r"\d\s?(?:bin |milyon )?(?:tl|lira|dolar|euro|avro|sterlin)'?l[iu]k(?!\p{L})",
  unicode: true,
);

/// "alıcı para gönderdi 600 lira ve market": the payment is followed by more,
/// or another clause stands [beside] it.
bool _buyerPaid(String f, {required bool beside}) {
  final who = _payerTr.firstMatch(f);
  if (who == null || !_buyerTr.hasMatch(who[0]!)) return false;
  final act = _givesTr.allMatches(f, who.end).first;
  final sum = _amountAt.hasMatch(f.substring(who.end, act.start))
      ? null
      : _sums.allMatches(f, act.end).firstOrNull;
  final end = sum?.end ?? act.end;
  return _payerMeaningTr(f.substring(0, end)) == MoneyMeaning.income &&
      (beside || _payerMeaningTr(f) != MoneyMeaning.income);
}

/// Does a clause with a word of its own begin inside [s]?
bool _nextClause(String s) =>
    _signsEnd(s).split(_clauseEnd).skip(1).any((c) => _wordsOf(c).isNotEmpty);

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
      objects.any((w) => _billTr.stringMatch(w) == w) ||
      objects.any(
        (w) =>
            _toOtherTr.stringMatch(w) == w && _re(_moneyTr).stringMatch(w) != w,
      )) {
    return MoneyMeaning.ask;
  }
  // "600 liralık hasar": a thing worth that sum.
  if (_worthTr.hasMatch(f)) return MoneyMeaning.ask;
  // The last word that says something is the object.
  final money =
      sumBefore ||
      objects.isEmpty ||
      _re(_moneyTr).stringMatch(objects.last) == objects.last;
  final after = sumBefore ? '' : _untilAmount(f.substring(act.end)) ?? '';
  // "alıcı kirayı yatırdı. kira 600 lira": the sum is named in a clause of
  // its own.
  if (_nextClause(after)) return MoneyMeaning.ask;
  if (_buyerTr.hasMatch(who[0]!)) {
    // Also the one who receives: the sum right behind the verb, then nothing.
    final sum = sumBefore ? null : _sums.allMatches(f, act.end).firstOrNull;
    final tail = f.substring(sum?.end ?? act.end);
    if (!_onlyWords(f.substring(0, who.start), _smallWordsTr) ||
        !_onlyWords(between, _moneyWordsTr) ||
        !_onlyWords(after, _smallWordsTr) ||
        _nextClause(tail) ||
        _andTr.hasMatch('$after $tail') ||
        !_onlyWords(tail, _smallWordsTr)) {
      return MoneyMeaning.ask;
    }
  }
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

// "kira bankama ödendi", "bana ödendi": paid to a place of one's own; not
// "doktoruma" and no noun that only ends the same way.
final _paidToMineTr = _re(
  '(?:bana|bize|(?!(?:$_relative|ev sahibi|sahibi|doktor|avukat|usta)\\p{L}*(?!\\p{L}))'
  r'(?!(?:odeme|harcama|cuma|sinema|klima|deme|yeme|uyelik yenileme|yenileme|sigortalama)(?!\p{L}))'
  r"\p{L}{2,}m(?:iz)?[ae])(?=\s.*(?<!\p{L})(?:odendi|yatirildi|aktarildi|gonderildi)(?!\p{L}))",
);
