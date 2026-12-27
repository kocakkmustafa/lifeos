// LIFE-UI-06 A1 — Eğitim ana ekranları (Eğitim ve İş, Görev ayrıntısı,
// Kurslar, Kitaplar, Odak) metinleri.
//
// Metinler ARB'dedir (`lifeStrings*` anahtarları, 14 dil). Kaynak: tuval Egitim1..3.
//
// DÜRÜSTLÜK: bu ekranlarda hiçbir yerde "Sohbette ekle/düzelt/yanıtla"
// geçmez. Çalışma kaydı yazan sohbet bağlantısı yalnız `studyChatAdd`
// (life_strings_egitim.dart); ders/görev/kurs/kitap gibi sohbetin yazamadığı
// türler için `chatAsk` ("Sohbette sor") kullanılır ve vaat içeren metin yok.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsEgitimA on LifeStrings {
  // ── Eğitim ve İş (ana) ────────────────────────────────────────────
  String get eduTitle => l10n.nehirAreaEducation;
  String get eduWeekLabel => l10n.lifeTextEduWeekLabel;
  String get eduWeekChartLabel => l10n.lifeTextEduWeekChartLabel;
  String get eduWeekHint => l10n.lifeTextEduWeekHint;
  String get eduTodayTitle => l10n.lifeTextEduTodayTitle;

  /// The name of a session's course, the same on every screen: without one
  /// (the course is gone) the app's word for studying, never an id.
  String eduSessionName(String? course) =>
      course == null || course.trim().isEmpty ? l10n.searchWordStudy : course;
  String get eduTodayEmpty => l10n.lifeTextEduTodayEmpty;
  String eduTodayTotal(String duration) => l10n.lifeTextEduTodayTotal(duration);
  String get eduMoreTitle => l10n.lifeTextEduMoreTitle;
  String get eduNavCourses => l10n.educationPillCourses;
  String get eduNavBooks => l10n.educationPillBooks;
  String get eduNavFocus => l10n.onboardingFlowEducationReviewFocusLabel;
  String get eduNavPlan => l10n.lifeTextEduNavPlan;
  String get eduNavReview => l10n.educationHubWeeklyReviewTitle;
  String get eduNavRoutines => l10n.healthRoutinesMenu;
  String get eduNavPrograms => l10n.miscProgramsTopBarLabel;
  String get eduNavHistory => l10n.educationHubHistoryTitle;
  String get eduNavAnalytics => l10n.lifeTextEduNavAnalytics;
  String get eduLoadError => l10n.lifeTextEduLoadError;
  String get eduRetry => l10n.lifeTextEduRetry;

  /// Süre: `6 sa 40 dk`, `45 dk`. Negatif ya da geçersiz değer 0 sayılır.
  String eduDuration(num minutes) {
    final m = (minutes.isFinite && minutes > 0) ? minutes.round() : 0;
    final h = m ~/ 60;
    final r = m % 60;
    final hu = l10n.saglikStringsHourUnit;
    final mu = l10n.saglikStringsMinUnit;
    if (h == 0) return '$r $mu';
    if (r == 0) return '$h $hu';
    return '$h $hu $r $mu';
  }

  // ── Görev ayrıntısı ───────────────────────────────────────────────

  // ── Kurslar ve Kitaplar ───────────────────────────────────────────
  String get eduCoursesTitle => l10n.educationPillCourses;
  String get eduBooksTitle => l10n.educationPillBooks;
  String get eduCoursesEmpty => l10n.lifeTextEduCoursesEmpty;
  String get eduBooksEmpty => l10n.lifeTextEduBooksEmpty;
  String get eduOngoing => l10n.lifeTextEduOngoing;
  String get eduFinished => l10n.lifeTextEduFinished;
  String eduCoursesSummary(int n) => l10n.lifeTextEduCoursesSummary(n);
  String eduBooksSummary(int n) => l10n.lifeTextEduBooksSummary(n);
  String get eduDoneBadge => l10n.importDoneCta;
  String get eduCertificateOpen => l10n.coursesCertificateOpen;
  String get eduTypeSchool => l10n.courseTypeSchool;
  String get eduTypeOnline => l10n.lifeTextEduTypeOnline;
  String get eduTypeBook => l10n.courseTypeBook;
  String get eduTypeSelfStudy => l10n.lifeTextEduTypeSelfStudy;

  // ── Odak ──────────────────────────────────────────────────────────
  String get eduFocusTitle => l10n.onboardingFlowEducationReviewFocusLabel;
  String get eduFocusNoCourses => l10n.lifeTextEduFocusNoCourses;
  String eduFocusSessionDots(int done, int total) =>
      l10n.lifeTextEduFocusSessionDots(done, total);
}
