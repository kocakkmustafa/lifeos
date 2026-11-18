// LIFE-UI-04 — Sağlık ön ekranları (Uyku, Stres, İlaç, Beslenme, Su, Antrenman,
// Kardiyo, Esneme) ortak metinleri. ARB'ye YAZILMAZ; TR varsayılan, EN yedek.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsSaglik on LifeStrings {
  String _h(String t, String e) => tr ? t : e;

  // Uyku
  String get sleepDetail => _h('Uyku ayrıntısı', 'Sleep details');
  String get week => _h('Hafta', 'Week');
  String get month => _h('Ay', 'Month');
  String sleepAvgLabel(int days) =>
      _h('Son $days gece · ortalama', 'Last $days nights · average');
  String get sleepBest => _h('En iyi', 'Best');
  String get sleepShortest => _h('En kısa', 'Shortest');
  String sleepChartTitle(int days) => _h('Son $days gece', 'Last $days nights');
  String get sleepTarget7 => _h('hedef 7 sa', 'target 7 h');
  String get lastNight => _h('Dün gece', 'Last night');
  String get sleepTotal => _h('Toplam uyku', 'Time asleep');
  String get sleepInBed => _h('Yatakta', 'In bed');
  String get sleepAwake => _h('Uyanık', 'Awake');
  String lastRecordOf(int day, int month) =>
      _h('Son kayıt · $day.$month', 'Last record · $month/$day');
  String get sleepEfficiency => _h('Verimlilik', 'Efficiency');
  String get sleepEmpty => _h(
    'Henüz uyku kaydı yok. Sohbette söyleyebilirsin.',
    'No sleep records yet. You can tell the chat.',
  );
  String sleepInsightBelow(int pct) => _h(
    'Bu dönemde ortalama uykun hedefin %$pct altında.',
    'Your average sleep this period is $pct% below your target.',
  );
  String sleepInsightMeets(int nights) => _h(
    '$nights kayıtlı gecenin ortalaması hedefin üzerinde.',
    'The average of $nights recorded nights is at or above your target.',
  );
  String get hourUnit => _h('sa', 'h');
  String get minUnit => _h('dk', 'min');

  /// `432` → "7 sa 12 dk" / "7 h 12 min".
  String hoursMinutes(num minutes) {
    final total = minutes.round();
    final h = total ~/ 60;
    final m = total % 60;
    if (h == 0) return '$m $minUnit';
    if (m == 0) return '$h $hourUnit';
    return '$h $hourUnit $m $minUnit';
  }

  // Ortak
  String get noData => _h('Henüz veri yok.', 'No data yet.');
  String get stressFactors => _h('Etkenler', 'Factors');
  String get stressNoInputsNote => _h(
    'Skor yalnız cihazdan ve kayıtlardan gelen verilerle hesaplanır; '
        'eksik etkenler varsayılan değerle sayılır.',
    'The score uses data from your device and records only; missing '
        'factors count with a default value.',
  );
  String get medsTaken => _h('Alındı', 'Taken');
  String get medsPending => _h('Bekliyor', 'Pending');
  String get medsEmpty => _h(
    'Bugün için ilaç ya da takviye planı yok.',
    'No medication or supplement plan for today.',
  );
  String get mealsEmpty => _h(
    'Bugün için öğün planı yok. Sohbette ekleyebilirsin.',
    'No meal plan for today. You can add one in chat.',
  );
  String get kcalUnit => 'kcal';
  String get waterToday => _h('Su · bugün', 'Water · today');
  String get waterEmpty =>
      _h('Bugün henüz su kaydı yok.', 'No water records for today yet.');
  String get waterLogs => _h('Bugünün kayıtları', "Today's records");
  String waterGoal(int ml) => _h('Hedef $ml ml', 'Goal $ml ml');
  String get workoutRest => _h('Bugün dinlenme günü.', 'Today is a rest day.');
  String get programToday => _h('Bugünün programı', "Today's program");
  String get cardioEmpty => _h(
    'Bugün için kardiyo planı yok. Sohbette ekleyebilirsin.',
    'No cardio plan for today. You can add a session in chat.',
  );
  String get stretchEmpty => _h(
    'Bugün için esneme planı yok. Sohbette ekleyebilirsin.',
    'No stretch plan for today. You can add a session in chat.',
  );
  String get done => _h('Tamam', 'Done');
}
