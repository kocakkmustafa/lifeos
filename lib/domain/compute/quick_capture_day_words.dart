part of 'quick_capture_parser.dart';

const _deDays =
    '(?:montag|dienstag|mittwoch|donnerstag|freitag|samstag|sonnabend|sonntag)';
const _deUnits = '(?:tag|woche|monat|jahr)(?:e?n|s|e)?';
const _esDays =
    '(?:lunes|martes|mi[eé]rcoles|jueves|viernes|s[aá]bado|domingo)';
const _ptDays =
    '(?:(?:segunda|terca|quarta|quinta|sexta)-feira|s[aá]bado|domingo)';
const _frDays = '(?:lundi|mardi|mercredi|jeudi|vendredi|samedi|dimanche)';
const _itDays =
    '(?:luned[iì]|marted[iì]|mercoled[iì]|gioved[iì]|venerd[iì]|sabato|'
    'domenica)';
const _jaCount = '[\\d一二三四五六七八九十数]+';
const _zhCount = '[\\d一二两兩三四五六七八九十几幾]+';

// "un par de", "ein paar": birimden önce birden çok sözcük olabilir.
const _someWords = '(?:[\\p{L}\\p{M}\\d]+\\s+){1,4}?';

/// Geçmiş ya da gelecek zaman söyleyen ama buradan güne çözülmeyen sözcükler:
/// yanlış güne yazmaktansa sorulur. Yalnız kullanıcının dilinde aranır; TR ve
/// EN sözcükleri her dilde ("kamış" Endonezce perşembe değildir).
final _dayVagueCommon = _dayRe(
  'next\\s+(?:$_weekdayPat|week|weekend|month|year)|the\\s+previous\\s+day|'
  'in\\s+\\d+\\s+(?:days?|weeks?|months?)|week-?ends?|'
  '(?:gelecek|onumuzdeki|onceki|ertesi)\\s+(?:(?:hafta|yil|sene|gun|aksam|'
  'gece|$_weekdayPat)\\p{L}*|ay(?:in|ki|da)?|pazar(?:tesi)?)|'
  'hafta\\s+(?:son|ic)\\p{L}*|haftaya|gecenlerde|gecende',
);
final _dayVagueByLanguage = {
  'de': _dayRe(
    'vor\\s+$_someWords$_deUnits|'
    '$_deDays(?:morgen|vormittag|mittag|nachmittag|abend|nacht)?|'
    '(?:vor)?(?:letzt|vorig|vergangen|n[aä]chst|kommend)e[rnsm]?\\s+'
    '(?:$_deUnits|wochenende)|wochenende|neulich|k[uü]rzlich|[uü]bermorgen|'
    '(?<!(?:heute|guten|gestern|jeden|am)\\s)morgen|'
    'in\\s+$_someWords$_deUnits',
  ),
  'es': _dayRe(
    'hace\\s+$_someWords(?:d[ií]as?|semanas?|mes(?:es)?|a[nñ]os?)|antier|'
    '$_esDays|fin\\s+de\\s+semana|'
    '(?:semana|mes|a[nñ]o|noche)\\s+(?:pasad[oa]|pr[oó]xim[oa]|'
    'que\\s+viene)|(?:pasad|pr[oó]xim|[uú]ltim)[oa]\\s+'
    '(?:semana|mes|a[nñ]o|ma[nñ]ana)|(?<!(?:esta|la)\\s)mañana',
  ),
  'pt': _dayRe(
    '(?:ha|há|faz)\\s+$_someWords(?:dias?|semanas?|m[eê]s(?:es)?|anos?)|'
    '[\\p{L}\\d]+\\s+(?:dias?|semanas?|m[eê]s(?:es)?|anos?)\\s+atr[aá]s|'
    '$_ptDays|fim\\s+de\\s+semana|(?:na|[uú]ltima|pr[oó]xima)\\s+'
    '(?:segunda|terca|quarta|quinta|sexta)|'
    '(?:segunda|terca|quarta|quinta|sexta|semana|m[eê]s|ano)\\s+'
    '(?:passad[oa]|que\\s+vem)|(?:[uú]ltim|pr[oó]xim)[oa]\\s+'
    '(?:semana|m[eê]s|ano)|amanh[aã]',
  ),
  'fr': _dayRe(
    'il\\s+y\\s+a\\s+$_someWords(?:jours?|semaines?|mois|ans?)|$_frDays|'
    '(?:semaine|mois|ann[eé]e|an|week-end)\\s+'
    '(?:derni(?:er|[eè]re)|pass[eé]e?|prochaine?)|(?:apr[eè]s-)?demain',
  ),
  'it': _dayRe(
    '[\\p{L}\\d]+\\s+(?:giorn[oi]|settiman[ae]|mes[ei]|ann[oi])\\s+fa|'
    '$_itDays|fine\\s+settimana|(?:settimana|mese|anno|notte)\\s+'
    '(?:scors|passat|prossim)[oa]|(?:scors|prossim)[oa]\\s+'
    '(?:settimana|mese|anno|notte)|(?:dopo)?domani',
  ),
  'id': _dayRe(
    '[\\p{L}\\d]+\\s+(?:hari|minggu|bulan|tahun)\\s+(?:yang\\s+)?lalu|'
    '(?:minggu|bulan|tahun)\\s+(?:lalu|kemarin|depan)|akhir\\s+pekan|'
    'senin|selasa|rabu|kamis|jumat|sabtu|minggu|besok|lusa',
  ),
  'pl': _dayRe(
    '(?:[\\p{L}\\d]+\\s+)?(?:dni|dzień|tygodni[ea]?|tydzień|miesi[aą]c[ea]?|'
    'miesięcy|lata?|roku?)\\s+temu|weekend\\p{L}*|'
    'poniedział\\p{L}*|wtor(?:ek|ku)|środ[aęy]|czwart(?:ek|ku)|'
    'piąt(?:ek|ku)|sobot[aęy]|niedziel[aęi]|'
    '(?:zeszł|ubiegł|przyszł|następn)\\p{L}+|pojutrze|jutro',
  ),
  'hi': _dayRe(
    '[\\p{L}\\p{M}\\d]+\\s+(?:दिन|दिनों|हफ्ते|हफ़्ते|सप्ताह|महीने|साल)\\s+'
    '(?:पहले|बाद)|(?:पिछल|अगल)[\\p{L}\\p{M}]+|परसों|सप्ताहांत|वीकेंड|'
    '(?:सोम|मंगल|बुध|गुरु|शुक्र|शनि|रवि)वार',
  ),
  'ar': _dayRe(
    '(?:قبل|منذ)\\s+(?:[\\p{L}\\p{M}\\d]+\\s+){0,3}?(?:يوم|أيام|ايام|أسبوع|'
    'اسبوع|أسابيع|شهر|أشهر|شهور|سنة|سنوات|سنين)[\\p{L}\\p{M}]*|'
    '(?:بعد\\s+)?غد[اًٌ]*|(?:نهاية|عطلة)\\s+(?:الأسبوع|الاسبوع)|'
    '(?:الماضي|الماضية|القادم|القادمة|المقبل|المقبلة)|'
    'ال(?:اثنين|إثنين|ثلاثاء|أربعاء|خميس|جمعة|سبت|أحد)',
  ),
  'ja': _dayRe(
    '(?!)',
    '|$_jaCount\\s*(?:日|週間|か月|ヶ月|カ月|ヵ月|年)前|先週|先月|先日|去年|昨年|前日|'
        'おととい|明後日|明日|あした|来週|来月|来年|週末|[月火水木金土日]曜日?',
  ),
  'zh': _dayRe(
    '(?!)',
    '|$_zhCount\\s*(?:天|日|周|週|个?星期|個星期|个?月|個月|年)(?:之|以)?前|去年|'
        '前天|明天|后天|後天|[上下](?:个|個)?(?:周|週|星期|礼拜|禮拜|月)|[周週]末|'
        '(?:星期|礼拜|禮拜|周|週)[一二三四五六日天]',
  ),
  'ko': _dayRe(
    '(?!)',
    '|(?:[\\d한두세네]+\\s*|일)(?:일|주일?|개월|달|년)\\s*전|'
        '(?:하루|이틀|사흘|나흘)\\s*전|지난\\s*(?:주|달|해)|주말|'
        '작년|그저께|그제|내일|모레|다음\\s*(?:주|달|해)|[월화수목금토일]요일',
  ),
};
