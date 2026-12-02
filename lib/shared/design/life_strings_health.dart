// LIFE-UI-04 — Sağlık ekranları metinleri (ARB'ye yazılmaz; TR + EN).
// Ekranlar gösterir, sohbet yazar: giriş formları yok, yerine sohbet satırı.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsHealth on LifeStrings {
  String _h(String t, String e) => tr ? t : e;

  // Ana Sağlık ekranı
  String get healthTitle => _h('Sağlık', 'Health');
  String get healthReadiness =>
      _h('Hazırlık skoru · bugün', 'Readiness · today');
  String get healthOutOf100 => _h('/ 100', '/ 100');
  String healthConfidence(int pct) => _h('Güven %$pct', 'Confidence $pct%');
  String get healthNoScore => _h(
    'Henüz skor yok. Veri biriktikçe hesaplanır.',
    'No score yet. It is calculated as data builds up.',
  );

  String get areaTraining => _h('Antrenman', 'Training');
  String get areaTrainingSub =>
      _h('Seanslar ve vücut kompozisyonu', 'Sessions and body composition');
  String get areaNutrition => _h('Beslenme', 'Nutrition');
  String get areaNutritionSub => _h('Öğünler ve makrolar', 'Meals and macros');
  String get areaHydration => _h('Su', 'Hydration');
  String get areaHydrationSub =>
      _h('Bugünkü su ve hedef', "Today's water and target");
  String get areaSleep => _h('Uyku', 'Sleep');
  String get areaSleepSub => _h('Süre ve düzen', 'Duration and regularity');
  String get areaMeds => _h('İlaçlar', 'Medications');
  String get areaMedsSub => _h('Bugünün programı', "Today's schedule");
  String get areaBiology => _h('Biyoloji ve vitaller', 'Biology and vitals');
  String get areaBiologySub =>
      _h('Nabız, tansiyon, oksijen', 'Heart rate, blood pressure, oxygen');
  String get areaBloodwork => _h('Kan tahlili', 'Bloodwork');
  String get areaBloodworkSub =>
      _h('Belirteçler ve paneller', 'Markers and panels');
  String get areaBody => _h('Vücut ölçüleri', 'Body measurements');
  String get areaBodySub =>
      _h('Kilo, yağ, çevre ölçüleri', 'Weight, fat, circumferences');
  String get areaStress => _h('Stres ve zihin', 'Stress and mind');
  String get areaStressSub =>
      _h('Stres düzeyi ve nefes', 'Stress level and breathing');
  String get areaChronic => _h('Kronik takip', 'Chronic care');
  String get areaChronicSub => _h(
    'İlaç, ölçüm ve tahlil tek yerde',
    'Meds, measurements and labs in one place',
  );
  String get areaTimeline => _h('Zaman çizelgesi', 'Timeline');
  String get areaTimelineSub =>
      _h('Sağlık olaylarının akışı', 'Flow of health events');
  String get areaHealthAnalytics => _h('Sağlık analitiği', 'Health analytics');
  String get areaHealthAnalyticsSub =>
      _h('Eğilimler ve ayrıntılı analiz', 'Trends and detailed analysis');
  String sessionsValue(int n) => _h('$n seans', '$n sessions');
  String activeMedsValue(int n) => _h('$n aktif', '$n active');

  // Ortak
  String get loading => _h('Yükleniyor', 'Loading');
  String get loadError => _h('Veri yüklenemedi.', 'Could not load data.');
  String get seeAll => _h('Tüm ölçümler', 'All measurements');
  String get bloodworkLink => _h('Kan tahlili', 'Bloodwork');

  // Antrenman
  String get trainingSessions => _h('Son seanslar', 'Recent sessions');
  String get trainingEmpty =>
      _h('Henüz antrenman kaydı yok.', 'No training yet.');
  String get bodyComposition => _h('Vücut kompozisyonu', 'Body composition');
  String get bodyEmpty => _h('Henüz vücut verisi yok.', 'No body data yet.');

  // Beslenme
  String get nutritionToday => _h('Bugünün dengesi', "Today's balance");
  String get nutritionEmpty => _h('Bugün öğün kaydı yok.', 'No meals today.');
  String get meals => _h('Öğünler', 'Meals');
  String get calories => _h('Kalori', 'Calories');
  String get protein => _h('Protein', 'Protein');
  String get carbs => _h('Karbonhidrat', 'Carbs');
  String get fat => _h('Yağ', 'Fat');
  String caloriesOfTarget(int target) =>
      _h('Hedef $target kcal', 'Target $target kcal');

  // Biyoloji
  String get vitals => _h('Vitaller', 'Vitals');
  String get vitalsEmpty => _h('Henüz vital kaydı yok.', 'No vitals yet.');

  // İlaç
  String get medsToday => _h('Bugünün programı', "Today's schedule");
  String get medsEmpty => _h('Bugün için ilaç yok.', 'No medications today.');
  String get taken => _h('Alındı', 'Taken');
  String get pending => _h('Bekliyor', 'Pending');
  String get supplementStack => _h('Takviye listesi', 'Supplement stack');

  // Kronik
  String get chronicTitle => _h('Kronik takip', 'Chronic care');
  String get chronicIntro => _h(
    'Düzenli ilaç, ölçüm ve tahlil takibin tek ekranda.',
    'Your regular medication, measurement and lab tracking in one screen.',
  );

  // Vücut ölçüleri
  String get bodyTitle => _h('Vücut ölçüleri', 'Body measurements');
  String get bodyRecords => _h('Kayıtlar', 'Records');
  String get bodyNone => _h('Henüz ölçüm yok.', 'No measurements yet.');

  // Skor ayrıntısı
  String get scoreTitle => _h('Sağlık skoru', 'Health score');
  String get components => _h('Bileşenler', 'Components');
  String get howTitle =>
      _h('Skor nasıl hesaplanıyor', 'How the score is calculated');
  String get lowConfidence => _h(
    'Güven düşük; skor eksik veriye dayanıyor.',
    'Confidence is low; the score rests on partial data.',
  );

  // PSS-10
  String get pssBody => _h(
    'PSS-10\'u sohbette yanıtlarsın: 10 soruyu sırayla sorarım, sonda toplamı onayına sunarım. Başlatmak için sohbete "PSS-10 yapalım" yaz. Bu bir tanı ya da tıbbi yorum değildir.',
    'You answer PSS-10 in chat: I ask the 10 questions one by one and show the total for your approval at the end. To start, write "let\'s do PSS-10" in chat. This is not a diagnosis or medical interpretation.',
  );
  String get pssSafety => _h(
    'Kendini çok bunalmış ya da güvende değil hissediyorsan sohbette yaz; destek yollarını gösteririz. Acil durumda yerel acil hattını ara.',
    'If you feel overwhelmed or unsafe, write in chat and we will show support options. In an emergency call your local emergency number.',
  );
}
