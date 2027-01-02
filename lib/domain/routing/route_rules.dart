// L2-053 — the words that make a part a question, plan, change or negation,
// per language. Latin languages are matched on folded text (no accents, see
// `routeFold`), so "cuanto" and "cuánto" are the same; Arabic on text without
// vowel marks and with one form of alef.
library;

/// One language's rules. Every pattern is optional.
class RouteRules {
  const RouteRules({
    this.questionStart,
    this.questionAny,
    this.change,
    this.plan,
    this.planRaw,
    this.negation,
  });

  /// Question words that ask only at the start of a part.
  final String? questionStart;

  /// Question words or particles that ask anywhere.
  final String? questionAny;

  /// Correct, change, delete or undo an earlier record.
  final String? change;

  /// Future, wish, intention, condition, budget, goal, reminder.
  final String? plan;

  /// Like [plan], matched on the lowercase text WITH accents (future endings
  /// such as Spanish "pagaré" that fold into ordinary words).
  final String? planRaw;

  /// Did not happen.
  final String? negation;
}

const _n = r'\d[\d.,]*';

/// L2-080 — "make the coffee 3 euros": the order to set a named record to a
/// number that ends the part (its unit, and a "please", may follow). [_end]
/// is that number.
const _amount = '\\s+[€\\\$£₹]?\\s*$_n\\s*[€\\\$£%₹]?(?:\\s*\\p{L}+)?';
const _end =
    '$_amount(?:,?\\s+(?:please|now|bitte|jetzt|por favor|per favore|'
    "s['’]il (?:te|vous) plait|prosze|ya))?[.!]*\$";

/// How one feels. A negation in such a part ("ruh halim iyi değil", "mood
/// not good", "je ne me sens pas bien") describes a state, so it stays a
/// record (a mood the parser reads or asks), not "did not happen".
const kRouteMood = <String, String>{
  'tr': r'ruh hal\p{L}*|moral\p{L}*|keyf\p{L}*|hissed\p{L}*|kendimi',
  'en': r'mood|feel\p{L}*|felt',
  'de': r'stimmung|laune|fuhle\p{L}*|gefuhlt',
  'es': r'animo|humor|me siento|me senti',
  'fr': r'humeur|moral|me sens|me sentais|senti\p{L}*',
  'it': r'umore|mi sento|mi sentivo|sentit\p{L}*',
  'pt': r'humor|animo|me sinto|me senti',
  'pl': r'nastroj\p{L}*|czuje sie|czulem sie|czulam sie',
  'id': r'suasana hati|mood|merasa',
  'ar': r'مزاج\p{L}*|اشعر|شعرت',
  'hi': r'मूड|महसूस',
  'ja': r'気分|気持ち',
  'ko': r'기분',
  'zh': r'心情|感觉|感覺',
};

const kRouteRules = <String, RouteRules>{
  'tr': RouteRules(
    questionAny:
        r'ne kadar|kac(?!ak)\p{L}*|nasil|nerede|ne zaman|hangi\p{L}*|kim|neden|'
        r'nicin|niye|acaba',
    change:
        // "değiştirdim/değiştirttim" (had the tyres changed) is a record.
        r'duzelt\p{L}*|degistir(?![dt])\p{L}*|sil|silin|silsene|silebilir\p{L}*|'
        r'sildir|kaldir\p{L}*|guncelle\p{L}*|geri al\p{L}*|yanlis\p{L}*|'
        r'hatali|aslinda|olacakti|'
        '$_n\\s*(?:\\p{L}+\\s+)?degil(?:\\s|,)+(?:\\p{L}+\\s+)?$_n|'
        "$_n'?(?:u|i|yi|yu|ni|nu)\\s.*$_n\\s*(?:\\p{L}+\\s+)?yap\\p{L}*|"
        // "hedefi 15 yap", "kahveyi 2 yap": a named record set to a number.
        // Only the order: "yürüyüşü 30 dakika yaptım" was done, a record.
        '\\p{L}+(?:u|i|yi|yu|ni|nu)\\s+$_n\\s*(?:\\p{L}+\\s+)?'
        'yap(?:in|iver|sana|ar mi\\p{L}*|abilir mi\\p{L}*)?',
    plan:
        // "bacağım", "içeceğe" are a leg and a drink; "içeceğim" (I will
        // drink) plans.
        r'(?!bacag|(?:icece|yiyece|giyece|yakaca|gelece)g(?:e|i|in|ini|ine|inde|'
        r'inden|ler\p{L}*)(?!\p{L}))\p{L}+(?:acag|eceg)\p{L}*|'
        r'(?!(?:icecek|yiyecek|giyecek|yakacak|bacak|gelecek|ecek|kacak|sacak)(?:ler|lar)?(?!\p{L}))'
        r'\p{L}+(?:acak|ecek)(?:sin|ler|lar|tim|tik|im|iz)?|'
        // "-malı/-meli" asks a duty only with a person ending or at the end
        // of the part: "kıymalı pide", "elmalı turta" are dishes.
        r'\p{L}{2,}(?:mali|meli)(?:yim|yiz|sin|ydim|ydi)|'
        r'\p{L}{2,}(?:mali|meli)[.!]?$|'
        // Conditional "-rsa/-rse" after a stem of two letters or more
        // ("alırsam", "gidersek"); "dirsek", "kursa", "bağırsak" are nouns.
        r'varsa|(?!bagirsak)\p{L}{2,}[aeiou]r(?:sa|se)[mkn]?(?!\p{L})|'
        r'\p{L}+(?:maz|mez)(?:sa|se)[mkn]?(?!\p{L})|'
        r'istiyorum|isterim|isterdim|planliyorum|dusunuyorum|lazim|'
        r'gerek\p{L}*|hedef\p{L}*|butce\p{L}*|niyet\p{L}*|hatirlat\p{L}*|'
        r'yarin|haftaya|gelecek (?:hafta|ay|yil)|onumuzdeki|eger|belki|'
        // A price someone asks is no purchase: "900 bin TL isteniyor" (see
        // kRoutePriceAsked: a paid part after it makes it the record).
        r'isteniyor|istiyor|istiyorlar|istedi|istediler',
    negation:
        r'\p{L}+(?:ma|me)(?:d[iu]m|d[iu]k|d[iu]|m[iu]s\p{L}*)|'
        r'\p{L}+m[iu]yor\p{L}*|\p{L}+(?:amad|emed)\p{L}*|'
        // "ip atladım" is jumping rope, not a skipped thing.
        r'degil\p{L}*|hic|yok|olmadi|(?<!ip )atladim|unuttum|sifir(?! (?:seker|kalori|km|kilometre|yagli|telefon|araba|arac))(?<!kola sifir)',
  ),
  'en': RouteRules(
    questionStart:
        r"how|what|what's|whats|when|where|which|who|why|"
        r'(?:did|do|does|have|has|am|is|are|was|were|can|could|should)\s+'
        r'(?:i|we|my)',
    questionAny: r'how (?:much|many|long|often)|did i|do i|have i',
    change:
        // "oil change", "tire change" are services; an "editor" is a person.
        r'(?<!oil |tire |tyre |battery |filter )'
        r'(?:change(?!d)\p{L}*|changed(?=.*\s(?:to|from)\s+\S*\d))|'
        // "is my total correct?" asks; "correct it" changes.
        r'correct(?!ly|\s*[?.!]?$)\p{L}*|fix|update\p{L}*|edit(?!or)\p{L}*|'
        r'delete\p{L}*|remove\p{L}*|undo|erase|instead of|was wrong|'
        r'wrong (?:entry|amount|number|day)|make (?:it|that)|'
        r'set (?:it|that) to|should (?:be|have been)|'
        r'actually,? (?:it|that|was|is)|(?:it|that) was actually|meant|'
        'not $_n\\s*(?:\\p{L}+\\s+)?but|'
        // "make the payment of 300" is an errand, not a correction.
        // "I make the bed 3 times" tells, "can you make ... 3 euros?" orders.
        r"(?<!(?:i|we|you|they) )make (?:the|my|that|this|yesterday's|today's|last night's)"
        r'(?!.*(?:payment|transfer|deposit|reservation|appointment|call))'
        '\\s.*?\\p{L}(?:\\s+(?:to|be))?$_end|'
        r"(?:can|could|would|will) you (?:please )?make (?:the|my|that|this|yesterday's|today's|last night's)"
        r'(?!.*(?:payment|transfer|deposit|reservation|appointment|call))'
        '\\s.*?\\p{L}(?:\\s+(?:to|be))?$_amount(?:,?\\s+please)?[.!?]*\$',
    plan:
        // "Will paid my invoice": somebody's name.
        r"will(?! (?:(?:just|finally|already) )?(?:paid|sent|wired|transferred|deposited)(?!\p{L}))|\p{L}+'ll|won't|wont|going to|gonna|want to|wanna|"
        // "got to the airport" is a trip; only "I've got to" is a duty.
        r"plan\p{L}* to|planning|need to|have to|has to|(?:i've|ive|i have|we've) got to|gotta|must|"
        r"should|would like|i'd like|hope to|tomorrow|next (?:week|month|year|time)|"
        // "Target \$45" is a shop; a target is a plan with "my" or a verb.
        r'if|budget\p{L}*|goal\p{L}*|(?:my|the|a) target|target (?:is|of|for)|'
        r'remind\p{L}*|intend\p{L}*|'
        r'aim\p{L}* to|'
        // A price someone asks or quotes is no purchase: "mechanic wanted
        // \$700", "they quoted me 300".
        r'(?:wanted|quoted(?: me)?|asked(?: me)? for|asking(?: me)? for)\s*[\$€£]?\d',
    // Someone else's spending or income is not the user's record: "my sister
    // bought a laptop". "My wife and I spent 200" stays the user's: one
    // word at most between the person and the verb.
    planRaw:
        r'^\W*(?:my |his |her |our |their )?(?:sister|brother|mom|mum|mother|'
        r'dad|father|wife|husband|friend|son|daughter|boss|colleague|roommate|'
        r'neighbou?r|partner|cousin|uncle|aunt|he|she|they)(?!\p{L})'
        r"(?:'s)?\s+(?:\p{L}+\s+)?(?:bought|spent|earned|ordered|"
        // "my boss paid me 3000", "they paid me back": the user's income.
        r'paid(?!\s+(?:me|us)(?!\p{L})))(?!\p{L})',
    negation:
        r"didn't|didnt|did not|don't|dont|do not|doesn't|doesnt|haven't|"
        r"havent|have not|hasn't|hasnt|wasn't|wasnt|was not|weren't|not|no|"
        r'never|nothing|none|skipped|forgot to|nahi|nahin|nhi|zero(?![ -](?:sugar|azucar|acucar|zucchero|sucre|cukru|zucker|calori\p{L}*|kalori\p{L}*|alcohol\p{L}*|alkohol\p{L}*))(?<!(?:coke|cola|coca|pepsi|sprite|fanta|monster|red bull) zero)',
  ),
  'de': RouteRules(
    questionStart:
        r'wie|was|wann|wo|wer|warum|weshalb|wieso|welche\p{L}*|'
        r'(?:habe|hab|bin|war|hatte|gibt) (?:ich|es)',
    questionAny: r'wie ?viel\p{L}*|wie lange|wie oft',
    change:
        r'(?:ab)?ander(?:e|n|t)? (?:bitte|das|den|die|es|mal|auf)|aendere|'
        r'korrigier\p{L}*|berichtig\p{L}*|losch\p{L}*|entfern\p{L}*|'
        r'aktualisier\p{L}*|ruckgangig|eigentlich|falsch|statt|anstatt|'
        'stattdessen|nicht $_n\\s*(?:\\p{L}+\\s+)?sondern|'
        // "ich mache den Haushalt 2 Stunden" tells what is done.
        '(?<!ich )(?:mache?|setze?) (?!ich )(?:den|die|das|meinen?|meine)\\s.*?\\p{L}$_end',
    plan:
        r'werde|wirst|wird|werden|will|mochte|muss|musst|mussen|sollte\p{L}*|'
        r'soll|plane|vorhab\p{L}*|(?<!heute |gestern |am |jeden )morgen(?!s)|'
        r'ubermorgen|nachste\p{L}*|wenn|falls|budget|ziel\p{L}*|erinner\p{L}*',
    negation: r'nicht|kein\p{L}*|nie|niemals|nichts|ausgelassen|vergessen',
  ),
  'es': RouteRules(
    questionStart: r'cuando|donde|como|cual\p{L}*|quien\p{L}*|por que|que',
    questionAny: r'cuant[oa]s?',
    change:
        // "cambié el aceite 50€" is a record; "cambié el almuerzo a 30" not.
        r'cambie(?=.*\sa\s+\S*\d)|(?<!(?:me|nos|le|les) )'
        r'cambi(?!e(?!\p{L})|o de (?:aceite|llantas|neumaticos|filtro|bateria))\p{L}*|corrig\p{L}*|'
        r'correg\p{L}*|borr\p{L}*|elimin\p{L}*|'
        r'quit[ae]\p{L}*|actualiz\p{L}*|edit\p{L}*|deshac\p{L}*|'
        r'en realidad|en vez de|en lugar de|me equivoque|equivocad\p{L}*|'
        'no (?:eran|era|fueron|fue) $_n|pon(?:lo|la|le)? (?:a|en) $_n|'
        'pon (?:el|la|los|las|mi)\\s.*?\\s(?:a|en)$_end',
    plan:
        r'voy a|vamos a|va a|quiero|quisiera|queria|tengo que|tenemos que|'
        r'hay que|debo|deberia|necesito|pienso|planeo|planeamos|'
        r'(?<!(?:esta|la|cada) )manana|proxim\p{L}*|'
        r'presupuesto|meta|objetivo|recuerda\p{L}*',
    planRaw:
        r'(?<![\p{L}\p{M}])si(?![\p{L}\p{M}])|'
        r'\p{L}{2,}(?:aré|ará|eré|erá|iré|irá|arán|erán|iremos|aremos|eremos)',
    negation: r'no|nada|nunca|ningun\p{L}*|tampoco|ni|cero|me salte|olvide',
  ),
  'fr': RouteRules(
    questionStart:
        r"combien|quand|ou|comment|quel\p{L}*|qui|pourquoi|est-ce|est ce|"
        r"qu'est",
    questionAny:
        r'combien|est-ce que|est ce que|\p{L}+-(?:je|tu|il|elle|on|nous|vous)',
    change:
        // "j'ai changé les pneus 400€" is a record.
        r'(?<!(?:ai|a|avons|fait) )chang\p{L}*|'
        r'(?:ai|a|avons) change\p{L}*(?=.*\s(?:en|a|par)\s+\S*\d)|'
        r'modifi\p{L}*|corrig\p{L}*|supprim\p{L}*|effac\p{L}*|'
        r'retir\p{L}*|annul\p{L}*|en fait|au lieu de|plutot|'
        'je me suis trompe\\p{L}*|erreur|pas $_n\\s*(?:\\p{L}+\\s+)?mais|'
        "(?<!(?:je|tu|vous) )(?:mets|mettez) (?:l['’]|(?:le|la|les|mon|ma|mes)\\s).*?\\sa$_end",
    plan:
        r'vais|vas|allons|allez|vont|veux|voudrais|voudrait|dois|devrais|faut|'
        r'faudrait|compte|prevois|projette|demain|apres-demain|'
        r'prochain\p{L}*|si|budget|objectif|rappel\p{L}*|'
        r'\p{L}{3,}(?:erai|eras|erons|irai|iras|irons|rai)',
    negation:
        r"ne|n'\p{L}*|pas|jamais|rien|aucun\p{L}*|zero(?![ -](?:sugar|azucar|acucar|zucchero|sucre|cukru|zucker|calori\p{L}*|kalori\p{L}*|alcohol\p{L}*|alkohol\p{L}*))(?<!(?:coke|cola|coca|pepsi|sprite|fanta|monster|red bull) zero)|saute|oublie",
  ),
  'it': RouteRules(
    questionStart: r'quando|dove|come|qual\p{L}*|chi|perche|cosa|che cosa',
    questionAny: r'quant[oaie]',
    change:
        // "ho cambiato le gomme 400 euro" is a record.
        r'(?<!(?:ho|abbiamo|fatto) )cambi\p{L}*|'
        r'(?:ho|abbiamo) cambiat\p{L}*(?=.*\s(?:a|in|con)\s+\S*\d)|'
        r'modific\p{L}*|corregg\p{L}*|corrig\p{L}*|cancell\p{L}*|'
        r'elimin\p{L}*|togli\p{L}*|aggiorn\p{L}*|annull\p{L}*|in realta|'
        r'invece di|anziche|sbagliat\p{L}*|ho sbagliato|'
        'non $_n\\s*(?:\\p{L}+\\s+)?ma|'
        "metti (?:l['’]|(?:il|lo|la|i|le|gli)\\s).*?\\sa$_end",
    plan:
        r'voglio|vorrei|devo|dovrei|bisogna|penso di|ho intenzione|intendo|'
        r'domani|dopodomani|prossim\p{L}*|se|budget|obiettivo|ricorda\p{L}*',
    planRaw: r'\p{L}{2,}(?:erò|irò|arò|erà|irà|arà|eremo|iremo|aremo)',
    negation:
        r'non|mai|niente|nulla|nessun\p{L}*|zero(?![ -](?:sugar|azucar|acucar|zucchero|sucre|cukru|zucker|calori\p{L}*|kalori\p{L}*|alcohol\p{L}*|alkohol\p{L}*))(?<!(?:coke|cola|coca|pepsi|sprite|fanta|monster|red bull) zero)|saltato|dimenticato',
  ),
  'pt': RouteRules(
    questionStart: r'quando|onde|como|qual|quais|quem|por que|porque|o que|que',
    questionAny: r'quant[oa]s?',
    change:
        r'mud[ae]\p{L}*|alter\p{L}*|corrig\p{L}*|apag\p{L}*|exclu\p{L}*|'
        r'remov\p{L}*|atualiz\p{L}*|edit\p{L}*|desfaz\p{L}*|na verdade|'
        r'na real|em vez de|ao inves de|errad\p{L}*|errei|'
        'nao (?:foi|foram|era|eram) $_n|'
        '(?:poe|ponha|coloca|coloque|bota) (?:o|a|os|as|meu|minha)\\s.*?'
        '\\s(?:em|para|a)$_end',
    plan:
        r'vou|vamos|vai|quero|queria|gostaria|preciso|tenho que|temos que|'
        r'devo|deveria|pretendo|planejo|amanha|proxim\p{L}*|se|orcamento|'
        r'meta|objetivo|lembr[ae]\p{L}*|'
        r'\p{L}{2,}(?:arei|erei|irei|aremos|eremos|iremos)',
    negation:
        r'nao|nunca|nada|nenhum\p{L}*|zero(?![ -](?:sugar|azucar|acucar|zucchero|sucre|cukru|zucker|calori\p{L}*|kalori\p{L}*|alcohol\p{L}*|alkohol\p{L}*))(?<!(?:coke|cola|coca|pepsi|sprite|fanta|monster|red bull) zero)|pulei|esqueci',
  ),
  'pl': RouteRules(
    questionStart:
        r'ile|ilu|kiedy|gdzie|jak|jaki\p{L}*|jaka|kto|dlaczego|czemu|czy|co',
    questionAny: r'ile|ilu|czy',
    change:
        // "zmieniłem opony 400 zł" is a record.
        r'zmien(?!il)\p{L}*|zmienil\p{L}*(?=.*\sna\s+\S*\d)|'
        r'popraw\p{L}*|usun\p{L}*|skasuj\p{L}*|edytuj\p{L}*|'
        r'cofnij|zaktualizuj|wlasciwie|zamiast|blad|pomylk\p{L}*|'
        'pomylil\\p{L}*|nie $_n\\s*(?:\\p{L}+\\s+)?(?:tylko|ale)|'
        'ustaw\\s.*?\\sna$_end',
    plan:
        r'bede|bedziemy|chce|chcialbym|chcialabym|musze|powinienem|powinnam|'
        r'planuje|zamierzam|jutro|pojutrze|nastepn\p{L}*|jesli|jezeli|gdyby|'
        r'budzet\p{L}*|cel|przypomnij\p{L}*',
    negation:
        r'nie|nigdy|nic|zadn\p{L}*|zaden|zero(?![ -](?:sugar|azucar|acucar|zucchero|sucre|cukru|zucker|calori\p{L}*|kalori\p{L}*|alcohol\p{L}*|alkohol\p{L}*))(?<!(?:coke|cola|coca|pepsi|sprite|fanta|monster|red bull) zero)|pominalem|zapomnialem',
  ),
  'id': RouteRules(
    questionStart: r'apa',
    questionAny:
        r'berapa|kapan|dimana|di mana|bagaimana|gimana|apakah|siapa|kenapa|'
        r'mengapa|sudahkah|adakah',
    change:
        // "ganti oli 50 ribu" is a record; "ganti jadi 30rb" a change.
        r'ubah|ganti(?=.*\s(?:jadi|ke|menjadi)\s)|koreksi|perbaiki|betulkan|'
        r'hapus|edit|batalkan|'
        r'sebenarnya|seharusnya|salah|'
        'bukan $_n\\s*(?:\\p{L}+\\s+)?(?:tapi|tetapi|melainkan)|'
        'jadikan\\s.*?\\p{L}$_end',
    plan:
        r'akan|mau|ingin|pengen|pingin|harus|perlu|rencana\p{L}*|berencana|'
        r'besok|lusa|nanti|minggu depan|bulan depan|kalau|jika|bila|'
        r'anggaran|target|ingatkan',
    negation: r'tidak|tak|belum|gak|nggak|ga|enggak|ngga|bukan|kosong|nol|lupa',
  ),
  'ar': RouteRules(
    questionStart: r'ما هو|ما هي|ماذا|اي',
    questionAny: r'هل|كم|متى|اين|كيف|ماذا|لماذا',
    change:
        r'عدل|صحح|احذف|امسح|الغ|الغي|تراجع|بدل|بدلا|في الحقيقه|في الحقيقة|'
        r'بالاحرى|خطا|غلط|غير (?:ال)?\p{L}+ (?:الى|ل)|'
        r'اجعل(?=.*[\d٠-٩])',
    plan:
        r'سوف|اريد|اود|ارغب|يجب|لازم|ينبغي|غدا|بكره|بكرة|القادم|القادمه|'
        r'القادمة|اذا|لو|ميزاني[هةت]\p{L}*|هدف\p{L}*|ذكرني|لن|خط[هةت]\p{L}{0,2}|انوي|ناوي|بدي',
    // Future "سأ/سن" + verb; "سنة", "سنوي", "سنوات" are a year.
    planRaw:
        r'(?<![\p{L}\p{M}])(?![وف]?سن(?:ه|ة|وي\p{L}*|وات|ين|تين)(?![\p{L}\p{M}]))'
        // Loanwords: sandwich, snack, centre, cent.
        r'(?![وف]?سن(?:دويش|دويتش|دوتش|دوش|اك|تر|ت(?![\p{L}\p{M}])|تيم))'
        r'[وف]?س[أن]\p{L}+',
    negation: r'لم|لا|ما(?= \p{L})|ليس|لست|ابدا|مافي',
  ),
  'hi': RouteRules(
    questionAny:
        r'क्या|कितना|कितनी|कितने|कब|कहाँ|कहां|कैसे|कौन|क्यों|'
        r'kya|kitna|kitni|kitne|kab|kahan|kaise|kaun|kyon|kyun',
    change:
        r'बदल\p{L}*|बदलो|सही कर\p{L}*|ठीक कर\p{L}*|सुधार\p{L}*|हटा\p{L}*|'
        r'मिटा\p{L}*|डिलीट|असल में|दरअसल|गलत|ग़लत|की जगह|'
        r'delete|hata\p{L}*|badal\p{L}*|galat|sahi kar\p{L}*|theek kar\p{L}*|'
        r'ki jagah|'
        // "लंच २८० नहीं २५० कर दो": one amount set to another.
        r'[\d०-९][\d०-९.,]*\s*(?:[\p{L}\p{M}]+\s+)?(?:नहीं|nahi|nahin),?\s*₹?\s*[\d०-९]|'
        r'[\d०-९][\d०-९.,]*\s*(?:[\p{L}\p{M}]+\s+)?(?:कर|kar) (?:दो|दें|दीजिए|do|dijiye)',
    plan:
        r'चाहता|चाहती|चाहते|चाहिए|अगर|यदि|बजट|लक्ष्य|याद दिला\p{L}*|योजना|'
        r'प्लान|परसों|chahta|chahti|chahte|chahiye|agar|budget|plan',
    planRaw:
        r'\p{L}+(?:ूंगा|ूँगा|ूंगी|ूँगी|ेंगे|ेगा|ेगी|ोगे)|'
        r'(?<![\p{L}\p{M}])\p{L}+(?:unga|ungi|enge|oge)(?![\p{L}\p{M}])',
    negation: r'नहीं|नही|न|मत|nahi|nahin|nhi|mat',
  ),
};

/// Rules for the scripts without spaces between words: plain substrings.
const kRouteRulesCjk = <String, RouteRules>{
  'ja': RouteRules(
    questionAny:
        r'か[。]?$|かな|かしら|の[。]?$|いくら|何(?!も)|なに|どのくらい|'
        r'どれくらい|どれだけ|いつ(?!も)|どこ|(?<!ぶ)どう|誰|だれ|なぜ|どうして|'
        r'いくつ',
    change:
        r'変更|修正|直して|直す|訂正|削除|消して|消す|取り消|取消|間違|実は|'
        r'じゃなくて|ではなく|に変え|を\s*[\d０-９][^\s、。]*にして(?!い)',
    plan:
        r'つもり|予定|[いきしちにびみりぎじ]たい|明日|あした|明後日|来週|来月|来年|'
        r'もし|なら|予算|目標|しよう|ましょう|リマインド',
    negation:
        r'なかった|ません|ていない|てない|しない|ない[。！]?$|なし|(?<!(?:コーラ|コーク|ペプシ)[・ ]?|糖質|糖類|カロリー|アルコール|脂肪)ゼロ(?!カロリー)|抜いた|'
        r'忘れた',
  ),
  'ko': RouteRules(
    questionAny:
        r'얼마|몇|언제|어디|어떻게|누가|누구|왜|무엇|뭐|무슨|'
        r'(?:까|까요|니|나요|냐|는지|었나|았나)[.]?$',
    change:
        r'수정|바꿔|바꾸|변경|고쳐|삭제|지워|취소|사실은|아니라|잘못|\d[\d.,]*\S* 말고|'
        r'[을를]\s*\d\S*로\s*(?:해 ?줘|해주세요|맞춰)',
    plan:
        r'거예요|거에요|거야|겠|할 거|려고|싶어|싶다|싶네|내일|모레|다음 ?주|'
        r'다음 ?달|만약|만일|예산|목표|계획|알려 ?줘|예정',
    negation:
        r'(?<![\p{L}])(?:안|못)(?![\p{L}])|안(?=[먹했갔잤샀]|마[셨시신](?!술))|않|없었|없어|'
        r'없다|없음|건너뛰|잊어',
  ),
  'zh': RouteRules(
    questionAny:
        r'吗|嗎|呢|多少|几(?!乎)|幾|什么|什麼|怎么|怎麼|哪|谁|誰|为什么|為什麼|'
        r'是否|有没有|有沒有|了没|了沒',
    change:
        r'修改|改成|改为|改為|改一下|更正|改正|删除|刪除|删掉|刪掉|撤销|撤銷|其实|'
        r'其實|错了|錯了|弄错|弄錯|记错|記錯|不是\d[\d.,]*.*是',
    plan:
        // 会员, 聚会, 约会 are nouns: "交了会员费200元" is paid.
        r'要|(?<!麻)将(?!近)|(?<!麻)將(?!近)|'
        r'(?<![开開聚约約宴舞唱乐樂年晚酒茶社机機展协協])会(?![议議员員费費所])|'
        r'(?<![开開聚约約宴舞唱乐樂年晚酒茶社机機展协協])會(?![议議员員费費所])|打算|计划|'
        r'計劃|想|准备|準備|明天|后天|後天|下周|下週|下星期|下个月|下個月|如果|'
        r'要是|预算|預算|目标|目標|提醒',
    negation: r'没|沒|未|别|別|无|無|不(?![错錯少过過到同久])',
  ),
};

/// A price someone else asks or quotes ("usta 700 lira istedi", "mechanic
/// wanted \$700"): a plan alone, but the amount of the record when the next
/// part of the sentence says it was paid ("..., ödedim").
const kRoutePriceAsked = <String, String>{
  'tr': r'(?<!\p{L})(?:isteniyor|istiyor|istiyorlar|istedi|istediler)(?!\p{L})',
  'en':
      r'(?<!\p{L})(?:wanted|quoted(?: me)?|asked(?: me)? for|asking(?: me)? for)\s*[$€£]?\d',
};
