/// More everyday ways to say that money came or came back, in all languages:
/// sold, found, won, tipped, paid out by an insurer, a wage that arrived, a
/// deposit that was returned.
///
/// Like the second list of quick_capture_received.dart this can only turn a
/// sure expense into a question, never make an entry sure. A text that says
/// beside it that the person bought something ("vendí la vieja y compré otra
/// por 40 euros") stays the expense it is. No native speaker read the words.
library;

// "Until payday" says when, not that a wage came.
final _until = _re(
  "$_b(?:jusqu'à|bis zum|bis zur|bis|till|until|hasta|até|fino a|do|sampai|sampe|"
  'kadar) (?:(?:la|l[ao]|o|al|zum|the) )?(?:paie|paye|gehalt|payday|paycheck|nómina|'
  'sueldo|salário|ordenado|stipendio|wypłaty|pensji|gaji|gajian)$_e',
);

RegExp _re(String s) => RegExp(s, unicode: true);
const _b = r'(?<![\p{L}\p{M}])';
const _e = r'(?![\p{L}\p{M}])';
// Words between two that belong together.
const _few = r'(?:[\p{L}\p{M}\x27]+ ){0,3}';

// Folded as captureFold does it: ç is c, ü is u, ö is o; é, á, ä, ł, ś stay.

/// The person sold something.
const _sold =
    'vendi|vendemos|desapeguei|'
    'vendí|vendimos|(?:he|hemos) vendido|malvendí|'
    "(?:ho|abbiamo) (?:ri)?venduto|(?:j'ai|on a|nous avons) "
    r'(?:re)?(?:vendu|fourgué|refourgué|bazardé)|'
    '(?<!(?:mir|uns) )(?:verkauft|verscherbelt|vertickt|verhokert)|verkaufte|'
    '(?:sprzeda|opchnę|opchną|opyli|opędzlowa)(?:ł[ea]m|liśmy|łyśmy|ne)|'
    r'(?:ter|ke)?jual|menjual|laku|'
    'flogged|'
    'बेच|बेचा|बेची|बेचे|बेचकर|बिक|बिका|बिकी|'
    'بعت|بعنا|انباع|انباعت';

/// A wage and the like: what the person gets, not what they pay, unless a word
/// of paying stands beside it.
const _wage =
    'gehalt|weihnachtsgeld|urlaubsgeld|lohnzahlung|kindergeld|'
    'nómina|sueldo|aguinaldo|paga extra|'
    'la paie|ma paie|ma paye|salaire|treizième mois|'
    'stipendio|tredicesima|busta paga|'
    'wypłata|wypłatę|pensja|pensję|premia|premię|'
    'salário|ordenado|décimo terceiro|13º|'
    'gaji|gajian|'
    'payday|paycheck|paycheque|wages (?:are|were|came|hit)|'
    'maas gunu|'
    'सैलरी|वेतन|तनख्वाह|तनख़्वाह|पगार|बोनस|'
    'راتب|راتبي|الراتب|المعاش|مكافأة|المكافأة|علاوة';

/// The sum was found, pocketed, earned or won.
const _found =
    '(?:achei|encontrei|encontramos|encontré|hallé|trovat[oi]|trouvé|retrouvé|'
    'znalazł[ea]m|znaleźliśmy|nemu|nemuin|ketemu|menemukan|found|'
    'لقيت|وجدت|عثرت على) ¤|'
    '¤ (?!gefunden fur)(?:(?:in|im|am|auf|unter|hinter) $_few)?gefunden|'
    '(?:lag|lagen|steckte|steckten) (?:noch |da |plotzlich )*¤|'
    '(?:cebinden|cekmeceden|cebinde|arasindan) ¤ (?:cikti|buldum)|¤ buldum|'
    "(?:me (?:saqué|gané|cayeron|cayó|salieron|tocaron)|cayó|cayeron) ¤|"
    '(?:fiz|faturei|embolsei|lucrei|descolei|saiu|saíram|sobrou|sobraram|'
    'pingou|pingaram)(?: me)? ¤|(?:saiu|saíram)-me ¤|'
    "(?:tirat[oi] su|intascat[oi]|messo in tasca|portat[oi] a casa) ¤|"
    "(?:gratté|empoché|touché|palpé|ramassé|décroché|raflé) ¤|"
    '(?:trafi|zgarną|zgarnę|skasowa|uzbiera|dorobi)(?:ł[ea]m|liśmy) ¤|'
    '(?:wpad|wpadł|wesz|przysz|trafi)(?:ło|ły|ł|la|li)(?: mi| nam)? ¤|'
    '¤ (?:wpadło|weszło|przyszło|trafiło)|'
    '(?:dapet|dapat|menang|kebagian|ngantongin) ¤|'
    '¤ $_few(?:abgestaubt|abgeraumt|abgeräumt|eingesackt|eingestrichen|'
    'eingeheimst|abkassiert|rausgeholt|reingekommen|reinbekommen|'
    'dazuverdient|erspielt)|'
    '(?:pocketed|netted|bagged|scooped|raked in|cashed in|won) ¤|'
    '¤ (?:girdi|dustu)|'
    '(?:كسبت|ربحت|فزت|جاني|جاتني|جتني|جاءني|جاءتني|وصلني|وصلتني|دخلي|دخل لي|'
    r'نزل لي|رجع لي|رجعت لي|رجعلي)(?: ب)? (?:[\p{L}\p{M}]+ ){0,2}¤|'
    '(?:लॉटरी|इनाम|जीत) $_few¤|¤ (?:पड़े |पड़े )?मिले|'
    '¤ (?:टिप|इनाम|बख्शीश|बख़्शीश) $_few(?:मिल|मिली|मिला|मिले)';

/// Tips, told by what they are: taken in or given, nobody can tell.
const _tips =
    '¤ (?:(?:de|en|em|di|in|d.|na|w) )?(?:propinas|pourboires|mance|gorjetas?|'
    'napiwk(?:ow|ów|ach|i)|tips)|'
    'trinkgeld (?:abgestaubt|eingesackt|gemacht)|(?:podelił[ea]m|zebrał[ea]m)';

/// Somebody else sent, returned or paid out the sum: a verb whose form says
/// that it was not oneself.
const _sentBy =
    // Spanish
    '(?<!se )(?:transfirió|transfirieron|envió|enviaron|mandó|mandaron|ingresó|'
    'ingresaron|depositó|depositaron|devolvió|devolvieron|regresó|regresaron|'
    'reembolsó|reembolsaron|indemnizó|indemnizaron|abonó|abonaron|prestó|'
    'prestaron) $_few¤|'
    // Portuguese
    '(?<!a gente )(?:transferiu|transferiram|enviou|enviaram|mandou|mandaram|'
    'depositou|depositaram|devolveu|devolveram|reembolsou|reembolsaram|'
    'indenizou|indemnizou|creditou|creditaram|estornou|estornaram|emprestou|'
    'emprestaram) (?:[\\p{L}\\p{M}\\x27]+ ){0,4}¤|'
    // Italian
    '(?<!si )(?:ha|hanno) $_few(?:inviato|mandato|bonificato|trasferito|'
    'restituito|reso|ridato|rimborsato|liquidato|accreditato|prestato|'
    'risarcito|girato|ricaricato) $_few¤|'
    '(?:mi|ci) (?:ha|hanno) fatto (?:un |una )?(?:bonifico|ricarica|regalo) (?:di |da )?¤|'
    "(?:mi|ci) (?:sono|[eè]) (?:tornat|rientrat|arrivat)[oaie] ¤|accreditat[oiae]|"
    // French
    "(?<!on )(?:a|ont) $_few(?:envoyé|viré|transféré|rendu|restitué|"
    'remboursé|reversé|prêté|indemnisé|dédommagé|glissé|filé) $_few¤|'
    "(?:me|nous) (?:reverse|restitue|renvoie|refile|file)(?:nt)? ¤|"
    // German
    '(?:hat|haben) (?!ich |wir )(?:[\\p{L}\\p{M}]+ ){0,4}¤ (?:[\\p{L}\\p{M}]+ ){0,5}'
    '(?:uberwiesen|geschickt|ausgezahlt|erstattet|zugesteckt|ruckuberwiesen|'
    'zuruckgezahlt|zuruckgegeben|zuruckuberwiesen|gutgeschrieben|rausgeruckt)|'
    '(?:kommt|kommen|kam|kamen|gab es|gibt es|gabs) ¤ (?:zuruck|rein|aufs konto)|'
    // Polish
    '(?<!nie )(?:przelał|przysłał|przesłał|zwrócił|oddał|wypłacił|podesłał)'
    '[aio]? $_few¤|(?:przelali|przysłali|przesłali|zwrócili|oddali|wypłacili) $_few¤|'
    // Indonesian
    '(?:mama|mamah|ibu|bapak|ayah|papa|nenek|kakek|om|tante|bos|kakak|klien|'
    'pelanggan|asuransi) (?:[\\p{L}]+ ){0,2}(?:tf|transfer|kirim|kirimin|kasih|ngasih|nyelipin|'
    'bayar|cairin) (?:[\\p{L}]+ ){0,2}¤|(?:balikin|dibalikin|dikembaliin|dikembalikan|'
    'cair|refund|klaim|ditransferin|ditransfer) ¤|¤ (?:cair|balik)|'
    // English
    '(?:venmoed|zelled|paypaled|paypalled|cashapped|e-transferred|wired|'
    'slipped|slid|spotted|reimbursed|refunded|paid) me(?: back)? $_few¤|'
    '(?:returned|refunded|gave back|sent back|released) my $_few(?:deposit|money)|'
    '(?:insurance|insurer) $_few(?:came through|paid out|coughed up)|'
    'scratch ?cards? (?:paid off|paid out|won)|just landed|'
    // Turkish
    '(?:geri verdi|geri verdiler|geri odedi|iade etti|iade ettiler|'
    'geri yatirdi|borcunu (?:odedi|verdi|getirdi|kapatti))|'
    // Hindi: "ने" apart from the name is never "I" (मैंने, हमने).
    'ने (?:[\\p{L}\\p{M}]+ ){0,4}¤ (?!का |की |के )(?:[\\p{L}\\p{M}]+ ){0,3}'
    '(?:दिए|दिये|दिया|दी|भेजे|भेजा|लौटाए|लौटाये|लौटा|डाले|डाल|थमाए|थमा|'
    'ट्रांसफर)|'
    '¤ (?:का )?(?:रिफंड|रिफ़ंड|कैशबैक)|¤ (?:[\\p{L}\\p{M}]+ ){0,2}वापस|'
    'से ¤ $_few(?:आए|आये|आया|मिले|मिला)|'
    // Arabic
    '(?:رجع|ارجع|أرجع|رد|حول|ارسل|أرسل|بعث|دفع|عطى|أعطى|اعطى|سلم|صرف|عوض|قط|'
    'سدد|اعاد|أعاد|نزل)(?:ت|وا|و)? (?:لي|لنا|إلي|علي) (?:[\\p{L}\\p{M}]+ ){0,3}¤|'
    '(?:رجع|رد|حول|عوض|عطا|أعطا|اعطا)(?:(?:ت|و|ه|ها)?(?:لي|ني)|(?:ت|و)نا) (?:[\\p{L}\\p{M}]+ ){0,3}¤';

/// A deposit, a refund or a tax return that is there again.
const _deposit =
    'kaution|pfand|fianza|dépôt de garantie|la caution|ma caution|caparra|cauzione|'
    'kaucj(?:a|ę|i)|caucao|caução|depósito|deposit|deposito|jaminan|'
    'डिपॉजिट|التأمين|العربون';
const _again =
    '(?:wieder da|zuruck(?:bekommen|gekriegt|erhalten|uberwiesen|gezahlt)?|'
    'regresó|regresaron|devolvió|devolvieron|devuelta|devuelto|de vuelta|'
    'devolveu|devolveram|devolvida|devolvido|de volta|'
    'rendue?|restituée?|récupérée?|reso|resa|ridato|ridata|restituita|indietro|'
    'zwrócił[aio]?|zwrócili|zwrócona|oddał[aio]?|oddali|wróciła|'
    'dibalikin|dikembalikan|kembali|balik|returned|refunded|is back|came back|'
    'वापस|رجع|رد|ردت|ردوا|رجعوا)';
const _ownAgain =
    r"(?:j'ai|ho|abbiamo) (?:rendu|restitué|reso|restituito|ridato)";

const _bounded =
    '$_sold|$_wage|$_found|$_tips|$_sentBy|'
    '(?:$_deposit)$_e (?:[\\p{L}\\p{M}¤]+ ){0,6}$_again|'
    '$_again (?:[\\p{L}\\p{M}¤]+ ){0,3}(?:$_deposit)|'
    '(?:steuer|finanzamt|hacienda|imp[oô]ts|agenzia delle entrate|urząd skarbowy|'
    'skarbówka|receita federal|tax office|irs|hmrc) (?:[\\p{L}\\p{M}]+ ){0,4}'
    '(?:zuruck|devolu\\p{L}*|devolv\\p{L}*|rembours\\p{L}*|reverse\\p{L}*|'
    'rimbors\\p{L}*|zwr\\p{L}*|restitu\\p{L}*|refund\\p{L}*|rebate)';

/// "Somebody did something to me with the sum", except for the verbs of taking
/// and costing: the verb itself need not be known.
const _toMe =
    // Spanish, Portuguese
    '(?<!se )me (?!(?:cost|cobr|factur|sal|clav|quit|rob|sac|sabl|vend|tim|pid|'
    'cog|tom|multa|descont|debit|sopl|bast|falt|qued|llev|pus|exig|tir|custa|'
    'custou|lev|pass|parec|carg|encaj)\\p{L}*)'
    '\\p{L}+(?:ó|aron|ieron|ou|aram|eu|eram|iu|iram)(?: con| com)? ¤|'
    '\\p{L}+(?:ou|eu|iu|aram|eram|iram)-me(?: com)? (?<!(?:custou|cobrou|saiu|'
    'levou|tirou|descontou|debitou|pediu)-me )¤|'
    // Italian
    '(?:mi|ci) (?:ha|hanno) (?!(?:cost|chies|pres|fatt|rub|addebit|vendut|scal|'
    'tolt|fregat|spillat|multat|fattur|trattenut)\\p{L}*)\\p{L}+(?:to|so) ¤|'
    // French
    "(?:m'(?:en )?a|m'(?:en )?ont|nous a|nous ont) (?!(?:co[uû]t|pris|factur|demand|vol|ponctionn|"
    'prélev|débit|compt|vend|piqu|tax|soutir|retir|retenu|réclam)\\p{L}*)'
    '\\p{L}+(?:é|u|is|ert) ¤|'
    // Polish
    '(?!(?:zabra|policzy|ukrad|skasowa|pobra|ściągn|sprzeda|zesz|potrąci|nalicz|'
    'wzi|zosta|obcią|odlicz|uciek)\\p{L}*)\\p{L}+(?:ł|ła|li|ły) (?:mi|nam) ¤|'
    // German
    '(?:hat|haben) (?:mir|uns) ¤ (?!(?:[\\p{L}\\p{M}]+ )*(?:berechnet|abgenommen|'
    'gekostet|abgeknopft|abgebucht|geklaut|abgezogen|verkauft|gestellt|'
    'abverlangt|gezogen|gestohlen|verlangt|aufgebrummt)$_e)\\p{L}+|'
    // English
    '(?!(?:charged|billed|fined|robbed|overcharged|sold|rushed|docked|asked|'
    'scammed|owed|saved|invoiced)$_e)\\p{L}+ed me ¤';

/// An envelope, a card or a pocket with the sum in it, a prize, a grant.
const _inside =
    '(?:sobre|envelope|busta|biglietto|enveloppe|carte|kopercie|kartce|kieszeni|'
    'umschlag|karte|card|amplop|zarfin icinde|zarftan|tasca|poche|bolso|bolsillo) '
    '(?:[\\p{L}\\p{M}\\x27]+ ){0,4}(?:venían|venía|había|habia|traía|vinham|'
    "vinha|tinha|havia|trazia|veio|c'erano|c'era|il y avait|contenait|było|były|"
    'steckten|lagen|steckte|lag|had|contained|isi|isinya|ada|cikti|vardi) ¤|'
    '(?:लिफाफे|लिफ़ाफ़े|जेब|पर्स) (?:में|से) ¤|¤ हाथ (?:लग|आ)\\p{L}*\\p{M}*|'
    'found (?:a|an) (?:tenner|fiver|twenty|note|bill|fifty)|'
    '¤ in (?:the bank|my (?:\\p{L}+ )?(?:coat|jacket|jeans|pocket|sofa))|'
    '(?:client|customer|tenant|buyer|cliente|locataire|inquilino|klient|kunde|'
    'klientka|kundin|cliente|العميل|الزبون|المستأجر|عميل|زبون) (?:\\p{L}+ ){0,2}'
    '(?:settled|liquidó|saldó|a réglé|a soldé|rozliczy\\p{L}*|ureguło\\p{L}*|'
    'liquidou|quitou|acertou|saldat\\p{L}*|beglichen|صف\\p{L}*|سد\\p{L}*)|'
    '(?:stipendium|stypendium|bafog|bourse (?:crous|arrivée|versée)|'
    "bourse d'études|borsa di studio|beca|bolsa de estudos?|beasiswa|burs|bursum|"
    'scholarship|stipend|छात्रवृत्ति|स्कॉलरशिप|المنحة|منحة|عيدية|العيدية)|'
    '(?:extra|plus|bono|bônus|bónus|bonus|prime|premio|gratificación) (?:de|di|von|of) ¤|'
    "(?:saqué|levantei|ricavat[oi]|j'ai tiré|encaissés?|vint[oie]) ¤|¤ encaissés?|"
    'un (?:cadeau|regalo) (?:de|di|da) ¤|'
    '(?:payini|hissesini) (?:\\p{L}+ )?(?:atti|verdi|gonderdi|yolladi)|'
    '(?:siadł[oa]|wpłynęł[oay])|'
    '(?:فزت|ربحت|كسبت)|دخل ¤|انصرفت|'
    '(?:accredita|riaccredita|rimborsa|recrédite|rembourse) ¤|'
    // The lottery, unless a ticket is bought.
    '(?:lotto|loterie|loto|lotería|loteria|lottery|piyango|piyangodan|togel|'
    'undian|السحب|اليانصيب) (?:[\\p{L}]+ ){0,4}(?:¤ )?(?:geholt|gewonnen|a payé|caído|'
    'caido|hit|paid|pagou|wygran\\p{L}*|vinc\\p{L}*|vurdu|cikti|tembus|طلع\\p{L}*)|'
    '(?:ha caído|ho beccato|abbiamo beccato) (?:la |il )?(?:lotería|lotto)|'
    // Rent and the like that arrived: nobody says so of what they pay.
    '(?:miete|rent|alquiler|loyer|affitto|aluguel|aluguer|renda|czynsz|kira|'
    'uang sewa|किराया|إيجار|الإيجار|bonus|bónus|bônus|prime|premia|premio|extra) '
    '(?:[\\p{L}\\x27]+ ){0,4}(?:ist da|arrived|came in|landed|cobrado|ingresado|'
    'arrivée?|reçue?|encaissée?|arrivato|incassato|creditado|recebido|'
    'caiu|entrou|wpłyną\\p{L}*|na koncie|geldi|yatti|masuk|आ गया|आया|وصل)|'
    'وصل(?:ني)? (?:إيجار|الإيجار|راتب)|'
    // A note of money in an old bag.
    '(?:banknot|nota|billet|billete|banconota|selembar) (?:(?:de|di|da|of) )?¤ '
    '(?:(?:dormait|traînait) )?(?:en|dans|nel|nella|in|no|na|da|di)|'
    'ada (?:selembar|uang) ¤|'
    '(?:apareció|dormait|siedział|siedziało|steckte) (?:[\\p{L}]+ ){0,4}¤|'
    '(?:fand|steckte|lag) (?:[\\p{L}]+ ){0,3}¤|'
    // Got out of somebody who owed it.
    '(?:(?:le|les) saqué a [\\p{L}]+|arranquei|arraché|scucito|wydusił[ea]m|'
    'squeezed|nagih) (?:(?:the|los|os|as|les|i|te|a|aux) )?¤|'
    '(?:rausgeleiert|rausgequetscht|zuruckgebucht)|'
    '¤ (?:in die hand|in mano|en la mano|dans la main|na minha mão|na mão|'
    'do ręki|bar zuruck|elime|cebime|cepte|di nuovo in mano)|(?:elime|cebime) ¤|'
    '(?:recrédité|stornato|restituiu-me|restituiu|schickte|wydali|wydał|ngebalikin|'
    'balikin(?! barang)|ngehadiahin|nyodorin|disusulin|serahin|أعادت|أعاد|سلمني|سلمتني|'
    '(?:بعثت|أرسلت|ارسلت)(?! ل(?!ي$_e))) (?:[\\p{L}\\x27-]+ ){0,4}¤|'
    '[\\p{L}]+ (?:kirim|ngirim) ¤\$|'
    '(?:طلع لي|طلعت من) (?:[\\p{L}]+ ){0,2}¤|'
    '(?:थमा|पकड़ा) (?:गया|गई|दिए|दिया)|हाथ में लौटा\\p{L}*\\p{M}*|'
    '(?:kakaladim|sattim|elden cikardim)';

// Written without spaces.
const _glued =
    '(?:¤ ?|[をが])ゲット|(?:転|转|轉|寄|发|發|汇|匯)(?:来|來)了? ?¤|¤ ?(?:眠っ|出てき|入って)|回血|(?:红包|紅包|信封|口袋|兜)(?:里|裡|裏)(?:有|装|是) ?¤|(?:奖学金|獎學金|'
    '助学金|奨学金|장학금)|봉투(?:에|에서|안에) ?(?:[가-힣]+ )?¤|(?:封筒|ポケット)(?:に|から) ?¤|'
    // Japanese
    '売れ(?:た|ました|ちゃった)|売った|売りました|売却|当たった|当たりました|'
    '当選|拾った|見つけた ?¤|¤ ?(?:を|が)?(?:発見|見つけ|見つかっ|拾)|'
    '¤ ?(?:が|を)?(?:おりた|下りた|振り込まれ|振込まれ|届いた|入った|入金)|'
    '(?:給料|給与|ボーナス|バイト代|還付金|仕送り|お年玉|お小遣い|保険金)'
    '(?:が|を|で|は)?[^をの払あ渡]{0,8}¤|'
    '¤ ?(?:を)?(?:返して(?:くれ|もら)|くれた|送ってくれ)|'
    // Korean
    '팔았|팔아서|팔려서|팔렸|당첨|주웠|¤ ?(?:을|를)? ?(?:부쳐|보내|쥐여|넣어|'
    '챙겨)(?:줬|주셨|주심)|(?:월급|보너스|상여금|보험금|보조금|알바비|세금 환급) ?'
    '(?:이|가)? ?(?:[가-힣]+ ){0,2}¤|'
    // Chinese
    '(?:卖|賣)(?:了|掉|出|得)|出掉了?|转手|轉手|中了 ?¤|中奖|中獎|'
    '(?:捡|撿|翻|找)(?:到|出)了? ?¤|(?:理赔|理賠)|'
    '(?:工资|工資|薪水|奖金|獎金|年终奖|年終獎|压岁钱|壓歲錢)'
    '(?:到|发|發|下来|下來|进|進|入)|'
    '(?:发|發)(?:了)?(?:工资|工資|薪水|薪|奖金|獎金)|'
    '(?:转|轉|打|汇|匯|退|还|還)(?:回)?(?:了)?(?:给|給)?我 ?(?:了)? ?¤|'
    '(?:客人|客户|客戶|老板|老闆)(?:给|給)(?:了)? ?¤';

final _came = _re('$_b[وف]?(?:$_bounded|$_toMe|$_inside)$_e|$_glued');
final _ownDeposit = _re('$_b(?:$_ownAgain)$_e');

// The person paid or bought: the sum is theirs, whatever came beside it.
final _ownDeed = _re(
  '$_b[وف]?(?:gastei|paguei|comprei|deixei|dei(?= (?:¤|a|ao|à|para|pra|pro|de|uma?|lhe)$_e)|'
  'gasté|pagué|compré|dejé|(?:le|les|te|os|se los?) di|^di ¤|he (?:pagado|comprado|gastado)|'
  "(?:ho|abbiamo) (?:pagato|comprato|speso|preso|lasciato|dato)|"
  "(?:j'ai|on a|nous avons) (?:payé|acheté|dépensé|pris|laissé|donné)|"
  'gekauft|ausgegeben|gekostet|bezahlt|gezahlt|'
  'kupił[ea]m|wydał[ea]m|zapłacił[ea]m|dał[ea]m|zostawił[ea]m|'
  'bayar|membayar|beli|membeli|dibeli|belanja|'
  'bought|spent|i paid|'
  'harcadi[mk]|odedi[mk]|aldi[mk]|verdi[mk]|'
  'खरीदा|खरीदी|खरीदे|ख़रीदा|ख़रीदी|ख़रीदे|खर्च|ख़र्च|'
  r'اشتريت|شريت|دفعت(?! لي)|صرفت|أعطيت|عطيت)' // the person's own
  '$_e|買|払|支払|使っ|샀|냈|썼|지불|결제|买|買|花了|付了|交了',
);

final _vowelMarks = RegExp('[\u064B-\u0652\u0640]');

/// [around], folded and with "¤" for its sums, says in other words than the
/// closed lists that money came in.
bool captureCameOtherwise(String around) {
  final f = around.replaceAll(_vowelMarks, '').replaceAll(_until, ' ');
  return _came.hasMatch(f) && !_ownDeed.hasMatch(f) && !_ownDeposit.hasMatch(f);
}

// What may stand with a sum that a comma cuts off from what it belongs to.
final _bareRest = _re(
  '$_b(?:endlich|ganze|genau|satte|juhu|yay|yeah|uff|cool|super|heute|gestern|'
  'schon|auf dem konto|bar|von|fur|insgesamt|'
  'en la cuenta|al fin|por fin|enteros|hoy|ayer|en total|menos mal|bien|'
  'enfin|en tout|aujourd.hui|hier|youpi|ouf|au total|'
  'evviva|finalmente|in tutto|oggi|ieri|in busta|'
  'na koncie|na konto|całe|całą|aż|super|wreszcie|dzisiaj|dziś|wczoraj|razem|'
  'finalmente|gracas a deus|hoje|ontem|inteirinhos|no total|'
  'alhamdulillah|akhirnya|hari ini|kemarin|'
  'at last|finally|today|yesterday|baby|all|of it|whole|the full|thank god|'
  'nihayet|sonunda|bugun|dun|cok sukur|tam|tami tamina|'
  'आज|कल|आखिरकार|पूरे|الحمد لله|اليوم|أمس|أخيرا|كاملة)$_e|'
  'やっと|全部|今日|昨日|드디어|오늘|어제|全额|终于|今天|昨天',
);
final _denied = _re(
  '$_b(?:nicht|kein|keine|keinen|nie|noch nicht|não|nao|nunca|no|non|pas|jamais|'
  'mai|nie|nigdy|tidak|belum|nggak|gak|not|never|degil|yok|नहीं|لم|ما|لا)$_e|'
  'ない|なかった|안 |못 |没|沒|未|不',
);
final _cut = _re(
  '^(.*[\\p{L}\\p{M}])\\s*[,:;.!?،、，。…-]+ ?([^,:;.!?،、，。…]*¤[^,:;.!?،、，。…]*)(.*)\$',
);

/// "Kaution ist wieder da, ganze 900 €": what came is told in front of the
/// mark, and nothing but the sum behind it. [says]: the clause speaks of money
/// that came.
bool captureCameAcross(String around, bool Function(String clause) says) {
  final m = _cut.firstMatch(around);
  if (m == null) return false;
  final sum = m[2]!.replaceAll(_bareRest, ' ').trim();
  if (sum != '¤' || _denied.hasMatch(m[1]!)) return false;
  return says('${m[1]} ¤');
}
