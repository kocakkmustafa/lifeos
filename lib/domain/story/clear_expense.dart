/// L2-055 — sentences that say one finished expense and nothing else. With
/// asking off only these are saved without a tap.
///
/// Closed: EVERY word of the message stands in a shape below (perhaps one
/// word for the day, "I", one deed in the past, one amount with its currency,
/// one everyday thing it went for). One word more, another clause, a
/// quotation, a question or a second amount, and it is no such sentence. No
/// list of forbidden words stands here, and none is to be added: what is not
/// known asks. A thing or a deed is added only when the sentence with it can
/// mean nothing but a payment the writer made.
///
/// Indonesian, Japanese and Korean have no shape: the expense reader proposes
/// nothing for them yet. The sentences were not read by native speakers.
library;

/// Is the whole of [text] one clear expense of the person who wrote it?
bool isClearExpense(String text) {
  if (text.length > 120) return false;
  final s = text
      .trim()
      .replaceAll('İ', 'i')
      .toLowerCase()
      .replaceAll('’', "'")
      .replaceAll('\u00a0', ' ')
      .replaceAll(RegExp(' +'), ' ')
      .replaceFirst(RegExp(r'(?<![.!。।])[.!。।]$'), '');
  return _shapes.any((shape) => shape.hasMatch(s));
}

const _number = r'\d+(?:[.,]\d+)*';

/// One amount with its currency; an amount without one asks.
const _sum =
    '(?:(?:[\$€£₺₹¥]|r\\\$) ?$_number|'
    '$_number ?(?:[\$€£₺₹¥]|dollars?|bucks|usd|euros?|eur|pounds?|gbp|'
    'lira|tl|try|dolar|avro|sterlin|zł|zl|pln|reais|brl|रुपये|inr|ريال|ريالا|ريالاً|sar))';
const _sumZh = '(?:[¥￥]$_number|$_number(?:元|块|块钱|人民币))';

RegExp _whole(String shape) => RegExp('^(?:$shape)\$', unicode: true);

/// [shape], or [shape] with the day before or after it.
RegExp _dated(String when, String shape) =>
    _whole('(?:(?:$when),? )?(?:$shape)|(?:$shape) (?:$when)');

const _en =
    '(?:(?:an? |the |some )?(?:coffee|tea|breakfast|lunch|dinner|bread|'
    'food|groceries|pizza|snacks|taxi|cab|bus ticket|train ticket|'
    'movie ticket|parking|petrol|clothes|shoes|book|books|medicine|haircut))';
const _enPlace =
    '(?:the (?:supermarket|grocery store|market|pharmacy|bakery|cinema))';

/// The thing in the dative ("kahveye") and by itself ("kahve").
const _trTo =
    '(?:kahveye|çaya|kahvaltıya|yemeğe|öğle yemeğine|akşam yemeğine|ekmeğe|'
    'simide|pizzaya|taksiye|otobüse|metroya|otoparka|benzine|markete|'
    'bakkala|manava|fırına|eczaneye|ilaca|berbere|kuaföre|sinemaya|'
    'kıyafete|ayakkabıya|kitaba|alışverişe)';
const _trThing =
    '(?:kahve|çay|kahvaltı|yemek|öğle yemeği|akşam yemeği|ekmek|simit|pizza|'
    'taksi|otobüs bileti|sinema bileti|otopark|benzin|ilaç|kıyafet|ayakkabı|'
    'kitap)';
const _trWhen = '(?:bugün|dün|bu sabah)';
const _trLira = '(?:$_number ?liraya|₺$_number(?:\'?(?:y[ea]|[ea]))?)';

const _de =
    '(?:(?:ein |eine |einen |das |den |die )?(?:kaffee|tee|frühstück|'
    'mittagessen|abendessen|essen|brot|lebensmittel|pizza|taxi|busticket|'
    'parken|benzin|kleidung|schuhe|buch|bücher|medikamente|friseur|kino))';
const _deWhen = '(?:heute|gestern)';
const _deDeed = '(?:ausgegeben|bezahlt)';

const _es =
    '(?:(?:un |una |el |la |los |las )?(?:café|té|desayuno|almuerzo|comida|'
    'cena|pan|pizza|taxi|autobús|aparcamiento|gasolina|ropa|zapatos|libro|'
    'libros|medicinas|peluquería|cine|supermercado|farmacia))';

const _fr =
    "(?:(?:un |une |le |la |les |l'|du )?(?:café|thé|petit-déjeuner|déjeuner|"
    'dîner|pain|pizza|taxi|bus|parking|essence|vêtements|chaussures|livre|'
    'livres|médicaments|coiffeur|cinéma|courses))';

const _it =
    "(?:(?:un |una |il |la |lo |le |i |l')?(?:caffè|tè|colazione|pranzo|cena|"
    'pane|pizza|taxi|autobus|parcheggio|benzina|vestiti|scarpe|libro|libri|'
    'medicine|parrucchiere|cinema|spesa))';

const _pt =
    '(?:café|chá|almoço|jantar|pão|pizza|táxi|ônibus|estacionamento|gasolina|'
    'roupas|sapatos|livro|livros|remédios|cabeleireiro|cinema|comida)';

const _pl =
    '(?:kawę|herbatę|śniadanie|obiad|kolację|chleb|jedzenie|pizzę|taksówkę|'
    'autobus|parking|paliwo|ubrania|buty|książkę|książki|leki|fryzjera|kino|'
    'zakupy)';

const _zh =
    '(?:买咖啡|喝咖啡|买茶|吃早饭|吃午饭|吃晚饭|买菜|买面包|打车|坐公交|停车|'
    '加油|买衣服|买鞋|买书|买药|理发|看电影)';
const _zhWhen = '(?:今天早上|今天|昨天)';

const _hi =
    '(?:कॉफी|चाय|नाश्ते|खाने|दोपहर के खाने|रात के खाने|ब्रेड|पिज्जा|टैक्सी|'
    'पार्किंग|पेट्रोल|कपड़ों|जूतों|किताब|दवा|सिनेमा)';

const _arThing =
    '(?:قهوة|شاي|فطور|غداء|عشاء|خبز|طعام|بيتزا|تاكسي|بنزين|ملابس|كتاب|دواء)';

/// "كل" and the like never fit; "ل" + "ال" is written "لل".
const _ar = '(?:على (?:ال)?$_arThing|لل$_arThing|في السوبرماركت)';

final List<RegExp> _shapes = [
  _dated(
    'today|yesterday|this morning',
    '(?:i )?spent $_sum (?:on $_en|at $_enPlace)|'
        '(?:i )?paid $_sum for $_en|'
        '(?:i )?bought $_en for $_sum',
  ),
  _whole(
    '(?:$_trWhen )?(?:$_trTo (?:$_trWhen )?$_sum (?:harcad[ıi]m|ödedim|verdim)|'
    '$_trThing için $_sum (?:harcad[ıi]m|ödedim|verdim)|'
    '$_trLira $_trThing ald[ıi]m)',
  ),
  _whole(
    '(?:(?:ich )?habe (?:$_deWhen )?|$_deWhen (?:habe ich )?)?'
    '$_sum für $_de $_deDeed',
  ),
  _dated(
    'hoy|ayer|esta mañana',
    '(?:yo )?gasté $_sum en $_es|(?:yo )?pagué $_sum por $_es',
  ),
  _dated(
    "aujourd'hui|hier|ce matin",
    "j'ai (?:dépensé|payé) $_sum (?:pour|en) $_fr",
  ),
  _dated(
    'oggi|ieri|stamattina',
    'ho (?:speso|pagato) $_sum (?:per $_it|in farmacia|al supermercato)',
  ),
  _dated(
    'hoje|ontem',
    '(?:eu )?gastei $_sum (?:(?:em|com) $_pt|no (?:mercado|supermercado)|'
        'na farmácia)|(?:eu )?paguei $_sum (?:por|pelo|pela|pelos) $_pt',
  ),
  _dated(
    'dziś|dzisiaj|wczoraj',
    '(?:wydałem|wydałam) $_sum na $_pl|(?:zapłaciłem|zapłaciłam) $_sum za $_pl',
  ),
  _whole('(?:我$_zhWhen?|$_zhWhen我?)?$_zh花了$_sumZh'),
  _whole('(?:आज )?(?:मैंने )?(?:आज )?$_hi पर $_sum खर्च किए'),
  _dated('اليوم|أمس', '(?:أنفقت|دفعت|صرفت) $_sum $_ar'),
];
