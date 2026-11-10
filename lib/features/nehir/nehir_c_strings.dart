// LIFE-UX-05a — Gün Nehri eksen, Gün sonu ve Hızlı kayıt metinleri.
// ARB'ye YAZILMAZ (bkz. nehir_strings.dart notu). TR varsayılan, EN yedek.
import 'package:flutter/widgets.dart';

class NehirC {
  const NehirC(this.tr);
  final bool tr;

  static NehirC of(BuildContext context) =>
      NehirC(Localizations.localeOf(context).languageCode == 'tr');

  String _s(String t, String e) => tr ? t : e;

  // Eksen
  String get axisPast => _s('Geçmiş', 'Past');
  String get axisNow => _s('Şimdi', 'Now');
  String get axisFuture => _s('Gelecek', 'Upcoming');
  String get axisDayEnd => _s('Gün sonu', 'End of day');
  String get axisTimed => _s('Saatli', 'Timed');
  String tomorrowRows(int n) => _s('Yarın · $n satır', 'Tomorrow · $n items');
  String get tomorrowNone =>
      _s('Yarın · plan yok', 'Tomorrow · nothing planned');
  String get emptyPlan => _s('Bugün için plan yok.', 'Nothing planned today.');
  String get saySomething => _s('Şunu söyleyebilirsin:', 'You can say:');
  List<String> get examples => tr
      ? const [
          'Yarın doktor randevum var',
          'Önümüzdeki 14 günde faturalarım?',
          'Garantisi yaklaşan cihazım var mı?',
        ]
      : const [
          'I have a doctor appointment tomorrow',
          'My bills in the next 14 days?',
          'Any device with a warranty ending soon?',
        ];

  // Gün sonu
  String get mood => _s('Ruh hâli', 'Mood');
  String get journalHint => _s(
    'Günlük… bugün aklından neler geçiyor?',
    'Journal… what is on your mind?',
  );
  String get journalSave => _s('Kaydet', 'Save');
  String get journalSaved => _s('Günlük kaydedildi', 'Journal saved');
  String get journalReadOnly => _s(
    'Günlük yalnız bugün yazılır; bu gün için yalnız görüntülenir.',
    'Journal can only be written today; this day is view-only.',
  );
  String get journalNone =>
      _s('Bu gün için günlük yok.', 'No journal for this day.');
  String get more => _s('Daha fazla', 'More');
  String get archive => _s('Arşiv — geçmiş günler', 'Archive — past days');
  String get programs => _s('Programlar', 'Programs');
  String get aiJournal => _s('AI günlük', 'AI journal');
  String get zReport => _s('Z-raporu', 'Z-report');

  // Hızlı kayıt (manuel giriş, ikincil katman)
  String get quickTooltip => _s('Hızlı kayıt', 'Quick entry');
  String get quickTitle => _s('Hızlı kayıt', 'Quick entry');
  String get quickNote => _s(
    'Elle giriş. Ana yol: Anlat ya da sor.',
    'Manual entry. Main way: Tell or ask.',
  );
}
