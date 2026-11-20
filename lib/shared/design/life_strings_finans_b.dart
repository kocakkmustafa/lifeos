// LIFE-UI-05 — Finans-B ekranları (Finans kaydı geçidi, Kategori kuralları,
// Nakit akışı tahmini) metinleri.
//
// ARB'ye YAZILMAZ; TR varsayılan, EN yedek. Kaynak: tuval Finans6, Finans7.
//
// DÜRÜSTLÜK: sohbet bugün yalnız gider/gelir işlemi yazar. Bu yüzden yalnız
// Finans kaydı geçidi "Sohbette ekle" der (chatAdd); kural ve tahmin
// ekranları "Sohbette sor" (chatAsk) kullanır ve bir şey vaat etmez.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsFinansB on LifeStrings {
  String _fb(String t, String e) => tr ? t : e;

  // ── Finans kaydı (geçit) ──────────────────────────────────────────
  String get financeRecordTitle => _fb('Finans kaydı', 'Finance entry');
  String get financeRecordTag => _fb('Nasıl eklenir', 'How to add');
  String get financeRecordHow => _fb(
    'Harcamanı ya da gelirini sohbete yaz, örneğin “Markette 640 ₺ '
        'harcadım”. Fişin fotoğrafını sohbetteki + düğmesinden ekleyebilirsin.',
    'Write your expense or income in the chat, for example “Spent 640 on '
        'groceries”. You can add a photo of the receipt with the + button in '
        'the chat.',
  );
  String get financeRecordPendingTitle =>
      _fb('Tamamlanmamış kayıtlar', 'Unfinished entries');
  String get financeRecordPendingNote => _fb(
    'Önceki bir kayıt tamamlanmamış olabilir. Devam ederek kaydı tamamla.',
    'An earlier entry may be unfinished. Continue to complete it.',
  );
  String get financeRecordResume => _fb('Kaydı tamamla', 'Complete entry');
  String get financeRecordRetry => _fb('Yeniden dene', 'Try again');
  String get financeTypeExpense => _fb('Gider', 'Expense');
  String get financeTypeIncome => _fb('Gelir', 'Income');
  String get financeTypeSavings => _fb('Tasarruf', 'Savings');

  // ── Kategori kuralları ────────────────────────────────────────────
  String get financeRulesScreenTitle =>
      _fb('Kategori kuralları', 'Category rules');
  String get financeRulesIntro => _fb(
    'Açıklamada bu sözcük geçerse hareket kendiliğinden bu kategoriye girer. '
        'Kurallar sırayla bakılır; ilk eşleşen kazanır.',
    'When a transaction matches a rule it is put into that category '
        'automatically. Rules are checked in order; the first match wins.',
  );
  String financeRulesActiveCount(int active, int total) => _fb(
    '$total kuralın $active tanesi etkin',
    '$active of $total rules are on',
  );
  String get financeRulesEmpty => _fb('Henüz kural yok.', 'No rules yet.');
  String get financeRulesOpContains => _fb('içeriyorsa', 'contains');
  String get financeRulesOpEquals => _fb('eşitse', 'equals');
  String get financeRulesOpStartsWith => _fb('ile başlıyorsa', 'starts with');
  String get financeRulesClearsCategory =>
      _fb('kategoriyi temizler', 'clears the category');
  String financeRulesPriority(int p) => _fb('öncelik $p', 'priority $p');
  String get financeRulesOn => _fb('Etkin', 'On');
  String get financeRulesOff => _fb('Kapalı', 'Off');

  // ── Nakit akışı ───────────────────────────────────────────────────
  String get cashflowScreenTitle => _fb('Nakit akışı', 'Cash flow');
  String get cashflowBeta => _fb('Deneme', 'Trial');
  String get cashflowWeeklyOutTitle => _fb('Haftalık çıkış', 'Weekly outflow');
  String cashflowWeekLabel(int n) => _fb('$n. hf', 'wk $n');
  String cashflowChartSemantics(String summary) => _fb(
    'Haftalık tahmini çıkış sütun grafiği. $summary',
    'Weekly projected outflow column chart. $summary',
  );
  String get cashflowInsightTag => _fb('İçgörü', 'Insight');
  String cashflowInsightPeak(int week, String amount) => _fb(
    'Tahmini çıkış en çok $week. haftada: $amount.',
    'Projected outflow is highest in week $week: $amount.',
  );
  String get cashflowOutLabel => _fb('Çıkış', 'Outflow');
}
