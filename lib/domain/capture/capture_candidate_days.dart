import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';

typedef CaptureDayReader = CaptureDay Function(String raw, {bool sleep});

/// Mesajın bir parçası. [record]: günü aranan kayıt; [document]: vadesi olan
/// belge (vadesi kaydın günü değildir, yalnız geçmiş günü sayılır); [ahead]:
/// randevu ya da garanti, çözülemeyen günü öbür kayıtları açmaz.
typedef CaptureDayPart = ({
  String raw,
  bool record,
  bool document,
  bool ahead,
  bool sleep,
});

/// Parçaların günü, girişle aynı sırada. Sıra: parçanın kendi günü; ondan önce
/// tek başına söylenen gün ("dün, 50 lira"); tek kayıttan sonra tek başına
/// söylenen gün ("50 lira, dün"); mesaj başka bir günden söz
/// ediyorsa ya da gün çözülemediyse [ask] (sessizce bugün SAYILMAZ). Gün hiç
/// geçmiyorsa ya da düz "bugün" ise [date] null, [ask] false; [named] ikisini
/// ayırır.
typedef ResolvedDay = ({DateTime? date, bool ask, bool named});

List<ResolvedDay> resolveCaptureDays(
  List<CaptureDayPart> parts, {
  required CaptureDayReader dayOf,
}) {
  final elsewhere = parts.any((p) {
    final d = dayOf(p.raw, sleep: p.sleep);
    return p.document ? d.past && !(p.ahead && d.open) : d.elsewhere;
  });
  // Tek kayıt var ve gün onun ardından tek başına söylendi.
  final last = parts.isEmpty ? null : parts.last;
  final trailing =
      last != null &&
          !last.record &&
          !last.document &&
          parts.where((p) => p.record).length == 1 &&
          parts.where((p) => dayOf(p.raw, sleep: p.sleep).mentioned).length ==
              1 &&
          dayOf(last.raw).dateOnly
      ? last.raw
      : null;
  String? carried = trailing;
  return [
    for (final p in parts)
      () {
        var day = dayOf(p.raw, sleep: p.sleep);
        if (!p.record) {
          if (!p.document && day.dateOnly) carried = p.raw;
          return (date: null, ask: false, named: false);
        }
        if (!day.mentioned && carried != null) {
          day = dayOf(carried!, sleep: p.sleep);
        }
        if (day.open || (!day.mentioned && elsewhere)) {
          return (date: null, ask: true, named: day.mentioned);
        }
        return (date: day.date, ask: false, named: day.mentioned);
      }(),
  ];
}

// "3 gün önce, 450 TL harcadım": the 3 belongs to the day, not to an amount.
final _ago = RegExp(
  r'\d+\s+(?:gün|gun|hafta|days?|weeks?)\s+(?:önce|once|evvel|ago)(?!\p{L})',
  unicode: true,
  caseSensitive: false,
);

/// Miktar yorumu güvenli mi. `parseCaptureCandidates` günü bilinmeyen satırın
/// güvenini de düşürür; günü kendisi okuyan yüzey onu saymaz.
/// [now]: metnin yazıldığı gün (varsayılan duvar saati).
/// [languageCode]: metni ilk okuyan dil; "1.500 EUR" ancak onunla tek okunur.
bool captureAmountSure(
  CaptureCandidate c, {
  String? languageCode,
  DateTime? now,
}) {
  if (c.provenance.confidence >= CaptureCandidate.reviewThreshold) return true;
  if (c.provenance.confidence <= CaptureCandidate.contextDoubt) return false;
  var parts = parseQuickCapture(c.raw, languageCode: languageCode, now: now);
  // "balık aldım, 420 lira tuttu" tek adaydır: virgül onu yeniden bölmez.
  if (parts.length > 1 &&
      parts
              .where((e) => RegExp(r'\d').hasMatch(e.raw.replaceAll(_ago, ' ')))
              .length <=
          1) {
    parts = parseQuickCapture(
      c.raw.replaceAll(RegExp(r',(?!\d)'), ' '),
      languageCode: languageCode,
      now: now,
    );
  }
  return parts.length == 1 && parts.single.confident;
}
