/// L2-093 — the words of money in a question, per language, in one place.
///
/// CLEAR words ask about money, whatever measure stands beside them: no
/// training, drink, sleep or weight is then an answer.
///   [MoneyWords.pay]      paying and buying, and the money itself
///   [MoneyWords.price]    what is asked for it: price, fee
///   [MoneyWords.expense]  nouns of spending
///   [MoneyWords.cost]     verbs of costing; "it cost me my sleep" is unclear
///   [MoneyWords.named]    bill, subscription: clear, and a part of the name
///                         of the thing, so they are looked for
/// VERBS OF SPENDING, [MoneyWords.spend], can also say that a thing was given,
/// used up or handed in ("ilacı verdim", "안약 썼어", "gasté la medicina"). No
/// list of such meanings is ever complete, so none is kept: what is called so
/// always comes, as without any word of money. Left out is only a measurement
/// of the very thing that the money went to, and only where a sum is asked
/// ([MoneyWords.howMuchSpent]) and the thing says so itself
/// ([MoneyWords.spentOn], [MoneyWords.ending]): "how much did I spend on
/// coffee". That the money went to a thing puts its payment first.
/// UNCLEAR words mean money or an amount and decide nothing alone: what is
/// called so comes, the measurement first.
///   [MoneyWords.unclear], [MoneyWords.unclearSpent], [MoneyWords.howMuch]
///
/// Known limits, decided and not faults:
///   - An unclear question without any payment brings the measurements, where
///     only the payment might have been meant ("how much was the gym").
///   - "It cost me sleep" and "Kilo verdim" bring the sleep and the weight
///     first, a payment for them last.
///   - Calories and energy of a training find nothing but its records.
///   - A bill or a subscription is looked for by its name: "the water bill"
///     does not bring a payment that says only "Water".
///   - A price asked in words of neither list, such as slang, is read as an
///     amount.
///   - "When did I spend on coffee" brings the payment and then the coffee.
///   - Spanish "pesos" is always money, never gym weights.
///
/// Every word of both kinds is asked with every subject in
/// search_money_test.dart. Written with an AI; no native speaker has read it.
library;

/// Whether a question asks about money: surely, perhaps ("how much was the
/// workout" may mean its price or its length), not at all, or about something
/// [other] that is spent, such as hours. With a verb of spending: [spent], or
/// [howMuchSpent] where a sum is asked.
enum MoneyAsked { no, other, maybe, spent, howMuchSpent, yes }

/// Lists are words with spaces between them, `_` between words that count
/// only together; patterns are read on folded text.
class MoneyWords {
  const MoneyWords({
    required this.pay,
    required this.price,
    required this.expense,
    required this.spend,
    this.cost = '',
    this.howMuchSpent = '',
    this.spentOn = '',
    this.ending = '',
    this.notPaid = '',
    required this.named,
    this.unclear = '',
    this.unclearSpent = '',
    this.howMuch = '',
    required this.energy,
    required this.span,
    this.phrase = '',
  });

  final String pay;
  final String price;
  final String expense;
  final String spend;
  final String cost;

  /// Pattern: a sum is asked beside a verb of [spend].
  final String howMuchSpent;

  /// Pattern whose group is what the money went to ("on coffee").
  final String spentOn;

  /// Pattern of a word with an ending that says the same ("kahveye", "커피에").
  /// A word that a record holds just so has no such ending ("elma").
  final String ending;

  /// Pattern: a word of money that is none here.
  final String notPaid;
  final String named;
  final String unclear;

  /// Unclear words that ask for the expenses when nothing else is named.
  final String unclearSpent;

  /// Pattern: an amount or a price is asked without any word of money.
  final String howMuch;

  /// Pattern: what a body spends; stronger than a noun of [expense].
  final String energy;

  /// Pattern: what else is spent, or costs: hours, kilos.
  final String span;

  /// Pattern in which unclear words are clear together ("habis untuk").
  final String phrase;

  /// Every word said of spending, for a question of nothing else.
  String get spent => '$pay $expense $spend $unclearSpent';
}

const Map<String, MoneyWords> kMoneyWords = {
  'tr': MoneyWords(
    pay:
        'ödedim ödedik ödediğim ödediğimiz ödemişim ödemişiz ödemiştim '
        'ödüyorum ödüyoruz öderim ödedi ödendi ödenen ödemek ödeme '
        'ödemem ödemesi ödemeleri ödemelerim satın param_nereye '
        'para_gitti para_gitmiş para_verdim para_vermişim',
    price:
        'fiyat fiyatı fiyatları ücret ücreti ücretini ücretleri maliyet '
        'maliyeti bedel bedeli',
    expense:
        'masraf masrafı masrafım masrafımız masraflar masrafları masraflarım '
        'gideri giderler giderleri giderlerim giderlerimiz harcama harcamam '
        'harcamamı harcaması harcamamız harcamalar harcamaları harcamalarım '
        'harcamalarımı',
    spend:
        'harcadım harcadık harcadığım harcamışım harcamışız harcamıştım '
        'harcıyorum harcıyoruz harcarım harcadı harcandı harcamak '
        'giderim giderimiz verdim verdik vermişim vermiştim veriyorum',
    howMuchSpent: 'ne kadar(?! (?:zaman|süre|sık))|kaç (?:harca|ver)[^ ]*|kaça',
    spentOn: '([^ ]+(?: [^ ]+)*) için',
    ending: '([^ ]+[ae])',
    cost: 'mal_oldu mal_olmuş',
    named:
        'fatura faturası faturasını faturaları faturam aidat aidatı abonelik '
        'aboneliği üyelik üyeliği taksit taksiti taksidi',
    unclear: 'tuttu tutmuş tutuyor kaça',
    unclearSpent: 'gider',
    howMuch: r'ne kadar$',
    energy: 'kalori[^ ]*|enerji[^ ]*|efor[^ ]*',
    span:
        'saat|saati|saatimi|dakika|dakikamı|ne kadar zaman|çok zaman|zamanımı|'
        'vakit|vaktimi|(?:kilo|tartı)[^ ]* (?:[^ ]+ )*ver[^ ]*|kaç (?:gün|kez|kere|defa)|'
        'ne sıklıkla|ne sık|sık sık|ne zaman (?:[^ ]+ )?giderim(?:iz)?',
    phrase:
        'giderimi?z? (?:[^ ]+ )*ne kadar|ne kadar (?:[^ ]+ )*giderim(?:iz)?|'
        '(?:günlük|haftalık|aylık|yıllık|toplam) giderim(?:iz)?',
  ),
  'en': MoneyWords(
    pay:
        'pay pays paying paid payment payments buy buys buying bought '
        'purchase purchases purchased purchasing my_money_gone '
        'my_money_go my_money_going money_went_out cash_went_out',
    price: 'price prices priced expensive fee fees',
    expense: 'expense expenses expenditure expenditures costs spendings',
    spend: 'spend spends spent spending',
    howMuchSpent: 'how much|what(?! (?:day|date|time|month|year))|in total',
    spentOn: '(?:on|for|at) (.*)',
    cost: 'cost',
    named:
        'bill bills invoice invoices subscription subscriptions membership '
        'memberships receipt receipts',
    unclear:
        'how_much_was_the how_much_is_the how_much_were_the how_much_are_the '
        'charge charged',
    energy: 'calories?|kcal|energy|effort|strength',
    span:
        'how long|(?<!last |what |first |next )time|many days|hours?|'
        'minutes?|mins?|of (?:the|my) (?:day|night|week)',
  ),
  'de': MoneyWords(
    pay:
        'bezahle bezahlst bezahlt bezahlte bezahlten bezahlen zahlte '
        'zahlten gezahlt bezahlung zahlung zahlungen kaufe kaufen kaufte '
        'kauften gekauft einkauf einkäufe eingekauft geht_mein_geld '
        'ging_mein_geld',
    price: 'preis preise teuer gebühr gebühren',
    expense: 'ausgabe ausgaben gesamtausgaben kosten unkosten gesamtkosten',
    spend: 'ausgegeben ausgebe ausgeben rausgehauen draufgegangen',
    howMuchSpent: 'wie ?viel|was|insgesamt',
    spentOn: '(?:für|im|in|beim|bei) (.*)',
    cost: 'kostet kostete kosteten gekostet',
    named:
        'rechnung rechnungen abo abonnement mitgliedschaft mitgliedsbeitrag '
        'beitrag beiträge quittung',
    unclear: 'zahle zahlen zahlt wofür',
    howMuch: 'wie viel (?:ist|war|sind|waren) (?:das|der|die)',
    energy: 'kalorien|energie|kraft|anstrengung',
    span: 'wie lange|zeit|stunden?|minuten?',
    phrase: 'zahle (?:ich|wir|man) (?:[^ ]+ )*für|für (?:[^ ]+ )+zahlen',
  ),
  'es': MoneyWords(
    pay:
        'pagué pagó pago pagos pagar pagamos pagado pagada pagaba '
        'pagando compré compró compramos comprar comprado comprada '
        'compra compras comprando va_el_dinero va_mi_dinero '
        'fue_mi_dinero fue_la_plata fue_el_dinero pesos',
    price: 'precio precios tarifa tarifas caro cuota cuotas',
    expense: 'gastos costos costes',
    spend:
        'gasté gasto gastó gastamos gastar gastado gastada gastando '
        'gastaba',
    howMuchSpent: 'cuant[oa]|^(?:en )?que(?! (?:día|fecha|hora|mes|año))|total',
    spentOn: '(?:en|por(?! que)|para|con) (.*)',
    cost: 'costó cuesta cuestan costaron costado costaba costar coste',
    named:
        'factura facturas recibo recibos suscripción suscripciones membresía '
        'mensualidad',
    // "I receive".
    notPaid: 'recibo (?:el|la|los|las|mi|mis|un|una)',
    unclear:
        'cuánto_fue_el cuánto_fue_la cuánto_es_el cuánto_es_la '
        'cuánto_era_el cuánto_era_la',
    energy: 'calorias?|energia|esfuerzo|caloric[oa]',
    span: 'tiempo|horas?|minutos?|dormir|dormirme|entrenar',
  ),
  'fr': MoneyWords(
    pay:
        'payé payée payés payées payer paye paie payait payais paiement '
        'paiements acheté achetée achetés achetées acheter achète '
        'achetais achat achats part_mon_argent passe_mon_argent '
        'passé_mon_argent',
    price: 'prix tarif tarifs cher chère cotisation cotisations',
    expense: 'dépenses coût coûts',
    spend:
        'dépensé dépensée dépensées dépenser dépense dépensais '
        'claqué',
    howMuchSpent: 'combien(?! de fois)|total',
    spentOn: '(?:pour|en|dans|au|aux|sur|chez) (.*)',
    cost: 'coûté coûte coûtent coûtait coûter',
    named: 'facture factures abonnement abonnements adhésion',
    unclear: 'frais',
    howMuch: "c'(?:est|était) combien|combien (?:est|était)",
    energy:
        'calories?|énergie|efforts?|'
        'me suis(?:[- ]je)?(?: [^ ]+)? (?:dépens|claqu)[^ ]*',
    span: "temps|heures?|minutes?|dormir|m'entraîner",
    phrase: "(?:mes|les) frais|frais (?:de|d')",
  ),
  'it': MoneyWords(
    pay:
        'pagato pagata pagati pagate pagare pago pagavo pagamento '
        'pagamenti comprato comprata comprati comprate comprare compro '
        'acquistato acquistata acquistare acquisto acquisti '
        'finiscono_i_miei_soldi finiti_i_miei_soldi vanno_i_miei_soldi',
    price: 'prezzo prezzi tariffa tariffe caro quota',
    expense: 'spesa spese costi costo',
    spend: 'speso spesi spendere spendo spendevo spendiamo buttato',
    howMuchSpent: 'quant[oaie](?! volte)|totale',
    spentOn: "(?:in|per|al|allo|alla|nel|nello|nella) (.*)|(?:all|nell)'(.*)",
    cost: 'costato costata costati costate costa costano costava costare',
    named:
        'bolletta bollette fattura fatture abbonamento abbonamenti '
        'iscrizione',
    unclearSpent: 'uscite',
    howMuch: "quant'(?:è|era)|quanto (?:è|era) (?:stat[oa] )?(?:il|lo|la|l')",
    energy: 'calorie|energi[ae]|energetic[ao]|fatica|sforzo',
    span: 'tempo|ore|minut[oi]|dormire|allenarmi|quante uscite',
    phrase: '(?:mie|totale) uscite|uscite (?:per|mensili|totali)',
  ),
  'pt': MoneyWords(
    pay:
        'paguei pagar pagou pagamos pago pagava pagando pagamento '
        'pagamentos comprei comprar comprou compramos comprado comprada '
        'compra compras comprando indo_meu_dinheiro foi_meu_dinheiro '
        'vai_meu_dinheiro',
    price: 'preço preços tarifa tarifas caro mensalidade mensalidades',
    expense: 'gastos despesa despesas custo custos',
    spend:
        'gastei gasto gastou gastar gastamos gastado gastando gastava '
        'torrei',
    howMuchSpent: 'quant[oa]|total',
    spentOn: '(?:com|em|na|no|nas|nos|num|numa|para|pra) (.*)',
    cost: 'custou custa custam custaram custava custar',
    named: 'fatura faturas boleto boletos recibo assinatura matrícula',
    unclear:
        'quanto_foi_a quanto_foi_o quanto_é_a quanto_é_o quanto_era_a '
        'quanto_era_o',
    energy: 'calorias?|energia|esforço|caloric[oa]',
    span: 'tempo|horas?|minutos?|dormir|treinar',
  ),
  'pl': MoneyWords(
    pay:
        'kupiłem kupiłam kupić kupiliśmy kupuję zakup zakupy zapłaciłem '
        'zapłaciłam zapłacić zapłaciliśmy płacę płacić płaciłem płaciłam '
        'płatność płatności idą_moje_pieniądze poszły_moje_pieniądze',
    price: 'cena cenę ceny opłata opłatę opłaty opłat',
    expense: 'wydatek wydatki wydatków wydatkach koszt koszty kosztów',
    spend:
        'wydałem wydałam wydaliśmy wydaję wydawałem wydawałam wydać '
        'wydawać wydawanie wydawaniem',
    howMuchSpent: 'ile(?! razy)|razem|łącznie',
    spentOn: 'na (.*)',
    cost:
        'kosztował kosztowała kosztowało kosztowały kosztuje kosztują '
        'kosztować',
    named:
        'rachunek rachunki rachunku faktura faktury abonament karnet karnetu '
        'składka składki',
    energy: 'kalorii|kalorie|energii|energię|wysiłku',
    span:
        'czasu|godzin|godziny|godzinę|minut|minuty|wydaje (?:mi )?się|'
        'się wydaje|mi się',
  ),
  'id': MoneyWords(
    pay:
        'bayar membayar dibayar dibayarkan kubayar pembayaran beli '
        'membeli dibeli kubeli pembelian uangku_habis uang_saya_habis '
        'keluar_uang',
    price: 'harga harganya biaya biayanya tarif ongkos iuran',
    expense: 'pengeluaran pengeluaranku pengeluarannya belanja belanjaan',
    spend:
        'belanjakan membelanjakan dibelanjakan habis habiskan kuhabiskan '
        'menghabiskan dihabiskan boros',
    howMuchSpent: 'berapa(?! (?:kali|sering|hari))|total',
    spentOn: '(?:untuk|buat) (.*)',
    named: 'tagihan langganan keanggotaan cicilan',
    unclear: 'ribu juta',
    howMuch: r'berapa$',
    energy: 'kalori|energi|tenaga',
    span: 'jam|menit|waktu|lama|gelas|cangkir|botol|liter',
    phrase:
        '(?:ribu|juta) (?:[^ ]+ )*(?:ku|di|meng)?habis(?:kan)?|'
        '(?:ku|di|meng)?habis(?:kan)? (?:[^ ]+ )*(?:ribu|juta)',
  ),
  'ar': MoneyWords(
    pay:
        'دفعت دفعنا أدفع ندفع دفعته دفعتها مدفوعات اشتريت اشتري اشترينا '
        'اشتريته اشتريتها شراء مشتريات ذهبت_فلوسي ذهبت_أموالي ذهب_مالي',
    price: 'سعر أسعار ثمن رسوم أجرة',
    expense:
        'مصروف مصروفي مصاريف مصاريفي مصروفات مصروفاتي نفقة نفقات نفقاتي '
        'إنفاق تكلفة تكاليف كلفة',
    spend: 'أنفقت أنفقنا أنفق صرفت صرفنا أصرف صرفته بذرت',
    howMuchSpent: 'كم(?! مرة)|بكم|قديش|أديش',
    spentOn: '(?:على|في) (.*)',
    ending: '(ل[^ ]+)',
    cost: 'كلف كلفت كلفني كلفتني يكلف',
    named: 'فاتورة فواتير اشتراك اشتراكات عضوية',
    unclear: 'دفع',
    howMuch: 'كم (?:كان|كانت)',
    energy: 'سعرة|سعرات|السعرات|طاقة|الطاقة|جهد',
    span: 'ساعة|ساعات|دقيقة|دقائق|وقت|وقتا|الوقت',
  ),
  'hi': MoneyWords(
    pay:
        'खरीदा खरीदी खरीदे खरीदना खरीद खरीदारी भुगतान चुकाया चुकाए चुकाई '
        'पैसा_कहाँ',
    price: 'दाम कीमत मूल्य शुल्क फीस',
    expense: 'खर्चे खर्चों लागत',
    spend: 'खर्च खर्चा उड़ाए',
    howMuchSpent: 'कितना|कितने|कितनी(?! बार)|कुल',
    spentOn: '(.*?) (?:पर|के लिए|में|का|के)',
    named: 'बिल सदस्यता किस्त',
    howMuch: r'(?:कितना|कितनी|कितने)(?: है| था| थी)?$',
    energy: 'कैलोरी|ऊर्जा|ताकत',
    span: 'समय|घंटे|घंटा|घंटों|मिनट',
  ),
  'ko': MoneyWords(
    pay: '샀지 샀나 샀어 샀더 샀다 샀습 샀는 샀니 결제 지불 납부 구매 구입 돈_다_어디',
    price: '가격 값 값이 값은 회비 비싸 비쌌',
    // The value of the blood sugar.
    notPaid: '(?:혈당|혈압|검사|수치|콜레스테롤|체중|맥박|심박|체온|산소)[^ ]* 값(?:이|은|을)?',
    expense: '지출 비용 경비',
    spend: '썼지 썼나 썼어 썼더 썼다 썼습 썼는 썼니 쓴 냈지 냈나 냈어 냈더 냈다 냈습 냈는 냈니 낸 긁었',
    howMuchSpent: '얼마(?!나 (?:자주|오래))[^ ]*',
    ending: '([^ ]+(?:에|에다|에는|에만|에도|로))',
    named: '요금 청구서 영수증 구독 회원권 멤버십 이용권',
    unclear: '들었 산 얼마 소비',
    howMuch: r'얼마나$',
    energy: '칼로리(?:를|가)?|에너지(?:를|가)?|힘(?:을|이)?',
    span: '운동에 얼마나 (?:썼|쓴)[^ ]*|시간(?:을|이|은|동안)?|분|기록(?:을)?|땀(?:을)?|일기(?:를)?',
  ),
  'ja': MoneyWords(
    pay: '払 買 購入 お金 現金 何円 万円 千円 円使',
    price: '値段 料金 代金 会費 価格 月謝',
    expense: '出費 支出 費用 経費',
    spend: 'いくら使 に使った',
    cost: 'いくらかか',
    howMuchSpent: 'いくら|合計|総額',
    spentOn: '([^がをはも]+?)に(?:は)?(?!い?っ)',
    named: '請求書 領収書 会員権',
    unclear: 'いくら',
    unclearSpent: '使いすぎ',
    energy: 'カロリー|エネルギー|体力',
    span: '時間|分間|いくら(?:寝|眠|飲|走|運動|痩|太|水分|摂)',
    phrase: '(?<![時世交年古現近永])代(?:は|が|を|に|いくら)',
  ),
  'zh': MoneyWords(
    pay: '钱 錢 买 買 付了 付款 付过 支付 缴费 交费 购买 購買',
    price: '价格 價格 费用 費用 会费 月费 价位',
    expense: '支出 开销 開銷 开支 花销 消费',
    spend: '花了 花费 花費 花多少 花掉 花太多 花多了',
    howMuchSpent: '多少|一共|总共',
    spentOn: '在(.+?)(?:上|上面)?花|(.+?)(?:一共|总共|都|就)?花.*多少',
    named: '账单 发票 会员 订阅 月卡 年卡',
    unclear: '交了多少',
    howMuch: r'多少$',
    energy: '卡路里|热量|熱量|力气|精力|体力|能量',
    span: '时间|時間|小时|小時|分钟|分鐘|多久|多长',
  ),
};
