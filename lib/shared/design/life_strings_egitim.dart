// LIFE-UI-06 — Eğitim ekranları ortak metinleri.
//
// ARB'ye YAZILMAZ; TR varsayılan, EN yedek.
//
// DÜRÜSTLÜK: sohbet bugün Eğitim'de yalnız ÇALIŞMA KAYDI (education_log:
// kurs adı + dakika → Drift `study_daily_logs`/`courses`) yazar. Ders, konu,
// ödev, sınav, hedef, not, kitap, rutin, program yazamaz. Bu yüzden
// [studyChatAdd] yalnız o depoyu OKUYAN ekranlarda kullanılır; diğer her
// yerde `chatAsk` ("Sohbette sor") kullanılır ve hiçbir şey vaat edilmez.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsEgitim on LifeStrings {
  String _eg(String t, String e) => tr ? t : e;

  /// Yalnız çalışma kaydı yazan sohbet bağlantısı.
  String get studyChatAdd =>
      _eg('Sohbette çalışma kaydı ekle', 'Add a study log in chat');
}
