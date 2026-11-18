// LIFE-UI-06 — Programlar ve Program ayrıntısı metinleri (tuval E7).
//
// ARB'ye YAZILMAZ; TR varsayılan, EN yedek.
//
// DÜRÜSTLÜK: sohbet bugün program katılma/değiştirme/ilerleme yazmaz. Bu
// yüzden Program ekranları yalnız "Sohbette sor" (chatAsk) bağlantısı
// kullanır; ekle/değiştir vaadi yoktur. Başlat/duraklat/devam/bırak/bugünü
// tamamla düğmeleri yerel yürütme eylemleridir (veri girişi değil).
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsProgram on LifeStrings {
  String _pg(String t, String e) => tr ? t : e;

  String get programsTitle => _pg('Programlar', 'Programs');
  String get programTitle => _pg('Program', 'Program');
  String get programActiveSection => _pg('Sürdürdüklerin', 'In progress');
  String get programLibrarySection => _pg('Keşfet', 'Discover');
  String get programDaysSection => _pg('Günler', 'Days');
  String get programLoadFailed =>
      _pg('Program yüklenemedi.', 'Could not load the program.');
  String get programNoneTitle => _pg('Henüz program yok', 'No programs yet');
  String get programNoneNote =>
      _pg('Kullanılabilir program bulunamadı.', 'No programs are available.');
  String get programChatNote => _pg(
    'Programlar hakkında sohbette soru sorabilirsin.',
    'You can ask questions about programs in the chat.',
  );
  String get programUnknown => _pg('Bilinmeyen program', 'Unknown program');

  String programDuration(int days) =>
      _pg('${_n(days)} gün', '${_n(days)} days');
  String programDayOf(int day, int total) =>
      _pg('Gün ${_n(day)} / ${_n(total)}', 'Day ${_n(day)} / ${_n(total)}');
  String programDoneOf(int done, int total) => _pg(
    '${_n(done)}/${_n(total)} gün tamamlandı',
    '${_n(done)}/${_n(total)} days done',
  );
  String programDayLabel(int day) => _pg('Gün ${_n(day)}', 'Day ${_n(day)}');
  String programWeekLetter(int week) =>
      _pg('Hafta $week · Mektubun', 'Week $week · Your letter');

  String get programStart => _pg('Programa başla', 'Start program');
  String get programStartedTag => _pg('Başladı', 'Started');
  String get programPause => _pg('Programı duraklat', 'Pause program');
  String get programResume => _pg('Devam et', 'Resume');
  String get programRestart => _pg('Programı tekrar başlat', 'Restart program');
  String get programAbandon => _pg('Programı bırak', 'Leave program');
  String get programCompleteToday => _pg('Bugünü tamamla', 'Complete today');
  String get programTodayDone => _pg('Bugün tamamlandı', 'Today is done');
  String get programTodayLabel => _pg('Bugün', 'Today');
  String get programPausedTag => _pg('Duraklatıldı', 'Paused');
  String get programFinishedTag => _pg('Tamamlandı', 'Finished');
  String get programStatusDone => _pg('tamam', 'done');
  String get programStatusPending => _pg('bekliyor', 'pending');
  String get programStatusToday => _pg('bugün', 'today');

  String programStartedSnack(String name) =>
      _pg('“$name” başladı.', '“$name” started.');
  String programResumedSnack(String name) =>
      _pg('“$name” devam ediyor.', '“$name” resumed.');
  String programPausedSnack(String name) => _pg(
    '“$name” duraklatıldı. İstediğin zaman devam edebilirsin.',
    '“$name” paused. You can resume any time.',
  );
  String programRestartedSnack(String name) =>
      _pg('“$name” yeniden başladı.', '“$name” restarted.');
  String programStoppedSnack(String name) =>
      _pg('“$name” durduruldu.', '“$name” stopped.');
  String programDayDoneSnack(int day) =>
      _pg('Gün ${_n(day)} tamamlandı.', 'Day ${_n(day)} done.');
  String programDayDoneRoutinesSnack(int day, int count) => _pg(
    'Gün ${_n(day)} tamamlandı · $count rutin eklendi.',
    'Day ${_n(day)} done · $count routines added.',
  );

  String get programAbandonTitle => _pg('Programı bırak?', 'Leave program?');
  String programAbandonBody(String name) => _pg(
    '“$name” durdurulacak. İlerlemen kayıtlı kalır, yeniden başlayabilirsin.',
    '“$name” will stop. Your progress is kept and you can start again.',
  );
  String get programCancel => _pg('Vazgeç', 'Cancel');
  String get programAbandonConfirm => _pg('Bırak', 'Leave');
  String programPausedNote(String name) => _pg(
    '“$name” duraklatıldı. Devam ettiğinde kaldığın günden sürer.',
    '“$name” is paused. When you resume, it continues from where you were.',
  );
  String programFinishedSummary(int done, int total, int pct, int missed) =>
      _pg(
        '${_n(done)}/${_n(total)} gün tamamladın (%$pct)'
            '${missed > 0 ? ' · $missed gün atladın' : ''}.',
        '${_n(done)}/${_n(total)} days done ($pct%)'
            '${missed > 0 ? ' · $missed days skipped' : ''}.',
      );
  String get programRoutineAsk => _pg(
    'Bu programdan kalıcı bir rutin kurmak için sohbette sor.',
    'To build a lasting routine from this program, ask in the chat.',
  );

  String get programLetterPreparing =>
      _pg('Mektup hazırlanıyor', 'Preparing the letter');

  /// Sonlu, negatif olmayan tam sayı (NaN/∞ güvenli).
  static String _n(num v) => (v.isFinite && v > 0) ? '${v.round()}' : '0';
}
