// LIFE-UX-04 adım B — niyet ayrımı (saf Dart). ADR-D01 Soru 4: yerel kural;
// soru metni asla kayda dönüşmez.
//
// L2-053: soru / plan / kayıt / değişiklik / olumsuzluk kararı burada
// VERİLMEZ; tek yer `routeMessage`tır (lib/domain/routing). Bu dosya yalnız
// yönlendiricinin sonucunu Nehir'in yanıtına çevirir: sorulan kısım hafıza
// sorusu mu kapsam dışı mı, kayıt parçalarından aday çıktı mı.
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/compute/quick_capture_clear.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureDayOf;
import 'package:lifeos/domain/memory/memory_query.dart';
import 'package:lifeos/domain/memory/memory_question_parser.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/features/nehir/nehir_abonelik.dart';

enum NehirNiyet {
  /// Hafıza sorusu: yalnız onaylı kayıtlardan yanıtlanır.
  hafizaSorusu,

  /// Soru gibi ama yerel hafıza kapsamı dışında: dürüst "yanıtlayamıyorum".
  kapsamDisiSoru,

  /// Kayıt: aday(lar) → onay kartı.
  kayit,

  /// Plan, istek, koşul: hiçbir şey yazılmaz.
  plan,

  /// Olmadığı söylendi: hiçbir şey yazılmaz.
  olumsuz,

  /// Önceki bir kaydın değişikliği: yeni kayıt açılmaz, kayıt sorulur.
  degisiklik,

  /// Ne soru ne kayıt olarak anlaşıldı.
  anlasilmadi,
}

/// Bir mesajın Nehir'deki ayrımı. Karışık mesaj ("dün 300 lira harcadım, bu ay
/// ne kadar oldu?") iki sonuç verir: kayıt adayları VE soru.
class NehirAyrim {
  const NehirAyrim({
    required this.yol,
    required this.adaylar,
    this.soru,
    this.soruMetni,
  });

  final RoutedMessage yol;

  /// Yalnız kayıt parçalarından çıkan adaylar.
  final List<CaptureCandidate> adaylar;

  /// Sorulan kısım: [NehirNiyet.hafizaSorusu] ya da
  /// [NehirNiyet.kapsamDisiSoru]; soru yoksa null.
  final NehirNiyet? soru;

  /// Yanıt yoluna giden metin.
  final String? soruMetni;

  bool get kayitVar => adaylar.any((c) => c.kind != CandidateKind.unknown);

  /// Kayıt ve soru yoksa kullanıcıya gösterilen tek yanıt.
  NehirNiyet get yanit {
    if (soru != null) return soru!;
    if (kayitVar) return NehirNiyet.kayit;
    for (final r in yol.routes) {
      switch (r) {
        case MessageRoute.plan:
          return NehirNiyet.plan;
        case MessageRoute.negation:
          return NehirNiyet.olumsuz;
        case MessageRoute.change:
          return NehirNiyet.degisiklik;
        case MessageRoute.record:
        case MessageRoute.question:
          continue;
      }
    }
    return NehirNiyet.anlasilmadi;
  }
}

String _sade(String s) => s.toLowerCase().replaceAll(_isaretsiz, '');
final _isaretsiz = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);

/// Aday yalnız kayıt parçalarından mı geliyor? Ayrıştırıcı komşu parçaları
/// birleştirebilir ("Markete gittim, 300 lira tuttu.", belge + tarih), bu
/// yüzden adayın dokunduğu parçalara bakılır: en az bir kayıt parçası, hiç
/// soru, plan, değişiklik ya da olumsuz parça yok ("kahve aldım ama yarın 200
/// lira harcayacağım" planın tutarını kayıt yapmaz).
bool _kayitParcasinda(String raw, RoutedMessage yol) {
  final r = _sade(raw);
  if (r.isEmpty) return false;
  var kayit = false;
  for (final p in yol.parts) {
    final t = _sade(p.text);
    if (t.isEmpty || !(r.contains(t) || t.contains(r))) continue;
    // A day word of a question ("Bugün, ne kadar?") or a two-letter "ok?"
    // inside the record's text is no sign of that part.
    if (p.route != MessageRoute.record &&
        (t.length < 4 || captureDayOf(p.text, now: DateTime(2000)).dateOnly)) {
      continue;
    }
    if (p.route != MessageRoute.record) return false;
    kayit = true;
  }
  return kayit;
}

/// Ayrıştırıcının gördüğü metin: yönlendiricinin parçaları '; ' ile; kayıt
/// olmayan, yalnız gün olan parça ("Dün, ne kadar harcadım?") çıkar ki günü
/// başka bir kayda taşınmasın. Kaydın başka parçada söylenen günü
/// ([RoutedPart.day]) önüne yazılır, sohbetteki gibi.
String _ayriMetin(RoutedMessage yol) => [
  for (final p in yol.parts)
    if (p.route == MessageRoute.record && p.day != null)
      '${p.day} ${p.text}'
    else if (p.route == MessageRoute.record ||
        !captureDayOf(p.text, now: DateTime(2000)).dateOnly)
      p.text,
].join('; ');

/// [adayla]: kayıt metninden (ve onun dilinden) aday çıkarır; Nehir'de
/// `parseCaptureCandidates` + `nehirGunleri`.
NehirAyrim nehirAyir(
  String text,
  DateTime now, {
  String? dil,
  required List<CaptureCandidate> Function(String metin, String dil) adayla,
}) => captureReadWhole(text, () => _ayir(text, now, dil: dil, adayla: adayla));

NehirAyrim _ayir(
  String text,
  DateTime now, {
  String? dil,
  required List<CaptureCandidate> Function(String metin, String dil) adayla,
}) {
  final yol = routeMessage(text, appLanguage: dil);
  final kayitMetni = yol.recordText;
  final adaylar = kayitMetni == null
      ? const <CaptureCandidate>[]
      : !yol.onlyRecords
      // Karışık mesaj: ayrıştırıcı bütün parçaları görür (plandan sonraki
      // tutar sorulur, "said no thanks" fiyatı kayıt yapmaz, vade günü
      // faturaya gider, başka parçadaki gün kaydı sorar: L2-058'in ikinci
      // korumaları), ama yönlendiricinin sınırlarında ayrılmış olarak: soru
      // kayıtla aynı parçada kalıp kaydı düşürmez ("Dün 300 lira harcadım.
      // Bu ay ne kadar oldu?"). Yalnız kayıt parçalarının içindeki adaylar
      // kalır.
      ? [
          for (final c in adayla(_ayriMetin(yol), yol.recordLanguage))
            if (_kayitParcasinda(c.raw, yol)) c,
        ]
      : adayla(kayitMetni, yol.recordLanguage);
  var soruMetni = yol.questionText;
  if (soruMetni == null && !yol.has(MessageRoute.change)) {
    // Soru işareti ya da soru sözcüğü yok, onaylanabilir kayıt da yok ama
    // AÇIK dönem var ("önümüzdeki 14 günde faturalarım"): soru. Dönemsiz
    // ("internet faturası 312 TL") kayıttır; eksik tarih kartta sorulur.
    final q = MemoryQuestionParser.parse(text, now);
    final onaylanabilir = adaylar.any(
      (c) => c.kind != CandidateKind.unknown && c.missingFields.isEmpty,
    );
    if (q != null && !onaylanabilir && q.period.kind != MemoryPeriodKind.all) {
      return NehirAyrim(
        yol: yol,
        adaylar: const [],
        soru: NehirNiyet.hafizaSorusu,
        soruMetni: text,
      );
    }
  }
  NehirNiyet? soru;
  if (soruMetni != null) {
    soru = MemoryQuestionParser.parse(soruMetni, now) != null
        ? NehirNiyet.hafizaSorusu
        : NehirNiyet.kapsamDisiSoru;
  }
  return NehirAyrim(
    yol: yol,
    adaylar: soru != null
        ? adaylar
        : nehirAbonelikOner(text, adaylar, now: now, dil: yol.recordLanguage),
    soru: soru,
    soruMetni: soruMetni,
  );
}

/// Tek sonuçlu kısa yol (testler ve örnek çipleri): [adaylar] mesajın
/// tamamından çıkarılmıştır; yalnız kayıt parçalarına düşenler sayılır.
NehirNiyet nehirNiyet(
  String text,
  DateTime now,
  List<CaptureCandidate> adaylar, {
  String? dil,
}) => nehirAyir(
  text,
  now,
  dil: dil,
  adayla: (metin, _) => [
    for (final c in adaylar)
      if (metin == text || metin.contains(c.raw)) c,
  ],
).yanit;
