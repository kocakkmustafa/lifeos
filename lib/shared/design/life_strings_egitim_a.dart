// LIFE-UI-06 A1 — Eğitim ana ekranları (Eğitim ve İş, Görev ayrıntısı,
// Kurslar, Kitaplar, Odak) metinleri.
//
// ARB'ye YAZILMAZ; TR varsayılan, EN yedek. Kaynak: tuval Egitim1..3.
//
// DÜRÜSTLÜK: bu ekranlarda hiçbir yerde "Sohbette ekle/düzelt/yanıtla"
// geçmez. Çalışma kaydı yazan sohbet bağlantısı yalnız `studyChatAdd`
// (life_strings_egitim.dart); ders/görev/kurs/kitap gibi sohbetin yazamadığı
// türler için `chatAsk` ("Sohbette sor") kullanılır ve vaat içeren metin yok.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsEgitimA on LifeStrings {
  String _ea(String t, String e) => tr ? t : e;

  // ── Eğitim ve İş (ana) ────────────────────────────────────────────
  String get eduTitle => _ea('Eğitim ve İş', 'Education and work');
  String get eduWeekLabel => _ea('Bu hafta · çalışma', 'This week · study');
  String get eduWeekChartLabel => _ea(
    'Son 7 gün · günlük çalışma dakikaları',
    'Last 7 days · study minutes per day',
  );
  String get eduWeekHint => _ea(
    'Çalışma kaydı oldukça haftalık toplamın ve günlük dağılımın burada oluşur.',
    'Your weekly total and daily split build up here as study is logged.',
  );
  String get eduTodayTitle => _ea('Bugünün çalışması', 'Today\'s study');
  String get eduTodayEmpty =>
      _ea('Bugün için çalışma kaydı yok.', 'No study logged today.');
  String eduTodayTotal(String duration) =>
      _ea('Bugün toplam $duration', 'Today total $duration');
  String get eduMoreTitle => _ea('Eğitim araçları', 'Education tools');
  String get eduNavCourses => _ea('Kurslar', 'Courses');
  String get eduNavBooks => _ea('Kitaplar', 'Books');
  String get eduNavFocus => _ea('Odak', 'Focus');
  String get eduNavPlan => _ea('Haftalık plan', 'Weekly plan');
  String get eduNavReview => _ea('Haftalık değerlendirme', 'Weekly review');
  String get eduNavRoutines => _ea('Rutinler', 'Routines');
  String get eduNavPrograms => _ea('Programlar', 'Programs');
  String get eduNavHistory => _ea('Geçmiş', 'History');
  String get eduNavAnalytics => _ea('Analiz', 'Analytics');
  String get eduLoadError =>
      _ea('Veriler okunamadı.', 'Could not load the data.');
  String get eduRetry => _ea('Yeniden dene', 'Try again');

  /// Süre: `6 sa 40 dk`, `45 dk`. Negatif ya da geçersiz değer 0 sayılır.
  String eduDuration(num minutes) {
    final m = (minutes.isFinite && minutes > 0) ? minutes.round() : 0;
    final h = m ~/ 60;
    final r = m % 60;
    if (h == 0) return _ea('$r dk', '$r min');
    if (r == 0) return _ea('$h sa', '$h h');
    return _ea('$h sa $r dk', '$h h $r min');
  }

  // ── Görev ayrıntısı ───────────────────────────────────────────────
  String get eduTaskTitleFallback => _ea('Görev', 'Task');
  String get eduTaskNotFound => _ea('Görev bulunamadı.', 'Task not found.');
  String get eduTaskStatusDone => _ea('Durum: tamamlandı', 'Status: done');
  String get eduTaskStatusOpen => _ea('Durum: bekliyor', 'Status: pending');
  String get eduTaskEstimate => _ea('Tahmini süre', 'Estimated time');
  String get eduTaskNoEstimate => _ea('Tahmin yok', 'No estimate');
  String get eduTaskWorkedToday => _ea('Bugün çalışılan', 'Worked today');
  String get eduTaskProgress => _ea('İlerleme', 'Progress');
  String get eduTaskNote => _ea('Not', 'Note');
  String get eduTaskActivity => _ea('Bugünkü etkinlik', 'Today\'s activity');
  String eduTaskActivityLine(int percent, int minutes) => _ea(
    '%$percent · ${eduDuration(minutes)} çalışıldı',
    '$percent% · ${eduDuration(minutes)} worked',
  );

  // ── Kurslar ve Kitaplar ───────────────────────────────────────────
  String get eduCoursesTitle => _ea('Kurslar', 'Courses');
  String get eduBooksTitle => _ea('Kitaplar', 'Books');
  String get eduCoursesEmpty =>
      _ea('Henüz kayıtlı kurs yok.', 'No courses yet.');
  String get eduBooksEmpty => _ea('Henüz kayıtlı kitap yok.', 'No books yet.');
  String get eduOngoing => _ea('Devam edenler', 'In progress');
  String get eduFinished => _ea('Tamamlananlar', 'Completed');
  String eduCoursesSummary(int n) =>
      _ea('Sürüyor · $n kurs', 'In progress · $n courses');
  String eduBooksSummary(int n) =>
      _ea('Okuyorsun · $n kitap', 'Reading · $n books');
  String get eduDoneBadge => _ea('Bitti', 'Done');
  String get eduCertificateOpen => _ea('Sertifikayı aç', 'Open certificate');
  String get eduTypeSchool => _ea('Okul', 'School');
  String get eduTypeOnline => _ea('Online kurs', 'Online course');
  String get eduTypeBook => _ea('Kitap', 'Book');
  String get eduTypeSelfStudy => _ea('Kendi çalışmam', 'Self study');

  // ── Odak ──────────────────────────────────────────────────────────
  String get eduFocusTitle => _ea('Odak', 'Focus');
  String get eduFocusNoCourses => _ea(
    'Odak süresinin yazılacağı bir konu yok. Sohbette bir konu adıyla '
        'çalışma kaydı ekleyince burada seçebilirsin.',
    'There is no subject to log focus time to yet. Add a study log with a '
        'subject name in chat and you can pick it here.',
  );
  String eduFocusSessionDots(int done, int total) =>
      _ea('$done / $total tur tamamlandı', '$done of $total rounds completed');
}
