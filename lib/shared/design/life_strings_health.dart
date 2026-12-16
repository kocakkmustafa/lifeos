// LIFE-UI-04 — Sağlık ekranları metinleri. Ana ekran ve ortak metinler ARB'dedir
// (`healthStrings*`, LIFE-019 life_strings dilim 4a); kalanı dilim 4b'de taşınır
// (şimdilik TR + EN, `_h`).
// Ekranlar gösterir, sohbet yazar: giriş formları yok, yerine sohbet satırı.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsHealth on LifeStrings {
  String _h(String t, String e) => tr ? t : e;

  // Ana Sağlık ekranı
  String get healthTitle => l10n.healthStringsHealthTitle;
  String get healthReadiness => l10n.healthStringsHealthReadiness;
  String get healthOutOf100 => l10n.healthStringsHealthOutOf100;
  String healthConfidence(int pct) => l10n.healthStringsHealthConfidence(pct);
  String get healthNoScore => l10n.healthStringsHealthNoScore;

  String get areaTraining => l10n.healthStringsAreaTraining;
  String get areaTrainingSub => l10n.healthStringsAreaTrainingSub;
  String get areaNutrition => l10n.healthStringsAreaNutrition;
  String get areaNutritionSub => l10n.healthStringsAreaNutritionSub;
  String get areaHydration => l10n.healthStringsAreaHydration;
  String get areaHydrationSub => l10n.healthStringsAreaHydrationSub;
  String get areaSleep => l10n.healthStringsAreaSleep;
  String get areaSleepSub => l10n.healthStringsAreaSleepSub;
  String get areaMeds => l10n.healthStringsAreaMeds;
  String get areaMedsSub => l10n.healthStringsAreaMedsSub;
  String get areaBiology => l10n.healthStringsAreaBiology;
  String get areaBiologySub => l10n.healthStringsAreaBiologySub;
  String get areaBloodwork => l10n.healthStringsAreaBloodwork;
  String get areaBloodworkSub => l10n.healthStringsAreaBloodworkSub;
  String get areaBody => l10n.healthStringsAreaBody;
  String get areaBodySub => l10n.healthStringsAreaBodySub;
  String get areaStress => l10n.healthStringsAreaStress;
  String get areaStressSub => l10n.healthStringsAreaStressSub;
  String get areaChronic => l10n.healthStringsAreaChronic;
  String get areaChronicSub => l10n.healthStringsAreaChronicSub;
  String get areaTimeline => l10n.healthStringsAreaTimeline;
  String get areaTimelineSub => l10n.healthStringsAreaTimelineSub;
  String get areaHealthAnalytics => l10n.healthStringsAreaHealthAnalytics;
  String get areaHealthAnalyticsSub => l10n.healthStringsAreaHealthAnalyticsSub;
  String sessionsValue(int n) => l10n.healthStringsSessionsValue(n);
  String activeMedsValue(int n) => l10n.healthStringsActiveMedsValue(n);

  // Ortak
  String get loading => l10n.healthStringsLoading;
  String get loadError => l10n.healthStringsLoadError;
  String get seeAll => l10n.healthStringsSeeAll;
  String get bloodworkLink => l10n.healthStringsBloodworkLink;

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
