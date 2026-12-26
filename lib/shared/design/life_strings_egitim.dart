// LIFE-UI-06 — Eğitim ekranları ortak metinleri.
//
// Metinler ARB'dedir (`lifeStrings*` anahtarları, 14 dil).
//
// DÜRÜSTLÜK: sohbet bugün Eğitim'de yalnız ÇALIŞMA KAYDI (education_log:
// kurs adı + dakika → Drift `study_daily_logs`/`courses`) yazar. Ders, konu,
// ödev, sınav, hedef, not, kitap, rutin, program yazamaz. Bu yüzden
// [studyChatAdd] yalnız o depoyu OKUYAN ekranlarda kullanılır; diğer her
// yerde `chatAsk` ("Sohbette sor") kullanılır ve hiçbir şey vaat edilmez.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsEgitim on LifeStrings {
  /// Yalnız çalışma kaydı yazan sohbet bağlantısı.
  String get studyChatAdd => l10n.lifeTextStudyChatAdd;
}
