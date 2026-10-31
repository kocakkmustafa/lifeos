/// Anlatı → alan girdisi: birleşik ayrıştırma şeması (saf Dart).
///
/// Tasarım: `docs/design/anlati-alan-mentor.md` §3. Hem deterministik L3
/// ayrıştırıcısının hem de online AI ayrıştırmasının çıktısı bu şemaya
/// çevrilir; onay kartı ve alan yazıcıları yalnız bu şemayı görür.
///
/// Dürüstlük kuralları:
/// - Tür kaydı ([kNarrativeKinds]) tek kaynaktır; kayıt dışı tür reddedilir.
/// - Sunucudan gelen öğe istemcide yeniden doğrulanır; geçersiz öğe sessizce
///   düşürülmez, [NarrativeParseResult.rejected] olarak sayılır.
/// - Bu dosya hiçbir şey yazmaz; yazma yalnız kullanıcı onayından sonra olur.
library;

import 'package:lifeos/domain/compute/quick_capture_parser.dart';

enum NarrativeDomain {
  finance,
  health,
  sleep,
  nutrition,
  exercise,
  learning,
  work,
  relationships,
  mood,
  habit,
  note,
}

/// Öğenin kaynağı. Yazarken beyin `Provenance` değerine eşlenir:
/// deterministic → deterministic, aiInferred → aiInferred,
/// userEdited → userStated.
enum NarrativeSource { deterministic, aiInferred, userEdited }

/// Bir türün sözleşmesi: alan, birim, aralık ve değer/metin kuralı.
class NarrativeKindSpec {
  final NarrativeDomain domain;

  /// Beklenen birim; not türlerinde null.
  final String? unit;
  final double? min;
  final double? max;

  /// Değerin aralık dışı sayılacağı alt sınır dahil değilse true (ör. tutar > 0).
  final bool minExclusive;
  final bool integer;

  /// Not türleri: `text` zorunlu, `value` yok.
  final bool textOnly;

  const NarrativeKindSpec({
    required this.domain,
    this.unit,
    this.min,
    this.max,
    this.minExclusive = false,
    this.integer = false,
    this.textOnly = false,
  });
}

/// İlk sürüm tür kaydı (tasarım §3.2). Gateway prompt'u da bu listeyi kullanır.
const Map<String, NarrativeKindSpec> kNarrativeKinds = {
  'expense': NarrativeKindSpec(
    domain: NarrativeDomain.finance,
    unit: 'money',
    min: 0,
    minExclusive: true,
  ),
  'income': NarrativeKindSpec(
    domain: NarrativeDomain.finance,
    unit: 'money',
    min: 0,
    minExclusive: true,
  ),
  'sleep_hours': NarrativeKindSpec(
    domain: NarrativeDomain.sleep,
    unit: 'h',
    min: 0,
    max: 24,
  ),
  'water_ml': NarrativeKindSpec(
    domain: NarrativeDomain.nutrition,
    unit: 'ml',
    min: 0,
    max: 10000,
  ),
  'caffeine_count': NarrativeKindSpec(
    domain: NarrativeDomain.nutrition,
    unit: 'count',
    min: 0,
    max: 30,
    integer: true,
  ),
  'calories': NarrativeKindSpec(
    domain: NarrativeDomain.nutrition,
    unit: 'kcal',
    min: 0,
    max: 10000,
  ),
  'workout_minutes': NarrativeKindSpec(
    domain: NarrativeDomain.exercise,
    unit: 'min',
    min: 0,
    max: 1440,
  ),
  'steps': NarrativeKindSpec(
    domain: NarrativeDomain.exercise,
    unit: 'count',
    min: 0,
    max: 200000,
    integer: true,
  ),
  'study_minutes': NarrativeKindSpec(
    domain: NarrativeDomain.learning,
    unit: 'min',
    min: 0,
    max: 1440,
  ),
  'mood_score': NarrativeKindSpec(
    domain: NarrativeDomain.mood,
    unit: 'score5',
    min: 1,
    max: 5,
    integer: true,
  ),
  'energy_score': NarrativeKindSpec(
    domain: NarrativeDomain.mood,
    unit: 'score5',
    min: 1,
    max: 5,
    integer: true,
  ),
  'work_note': NarrativeKindSpec(domain: NarrativeDomain.work, textOnly: true),
  'relationship_note': NarrativeKindSpec(
    domain: NarrativeDomain.relationships,
    textOnly: true,
  ),
  'free_note': NarrativeKindSpec(domain: NarrativeDomain.note, textOnly: true),
};

const int kNarrativeTextMax = 280;
const int kNarrativeSpanMax = 200;

/// Bu güvenin altındaki öğe kartta vurgulanır ve varsayılan seçili gelmez.
const double kNarrativeLowConfidence = 0.6;

class NarrativeItem {
  final NarrativeDomain domain;
  final String kind;
  final double? value;
  final String? unit;
  final String? text;

  /// Yerel gün (saat bilgisi yok).
  final DateTime date;
  final double confidence;

  /// Öğenin dayandığı anlatı parçası; kartta gösterilir.
  final String span;
  final NarrativeSource source;

  const NarrativeItem({
    required this.domain,
    required this.kind,
    required this.date,
    required this.confidence,
    required this.span,
    required this.source,
    this.value,
    this.unit,
    this.text,
  });

  bool get isLowConfidence => confidence < kNarrativeLowConfidence;

  Map<String, dynamic> toJson() => {
    'domain': domain.name,
    'kind': kind,
    if (value != null) 'value': value,
    if (unit != null) 'unit': unit,
    if (text != null) 'text': text,
    'date': _dayKey(date),
    'confidence': confidence,
    'span': span,
    'source': source.name,
  };
}

/// Ham (sunucu ya da test) haritayı doğrular. Geçersizse null ve [reason]
/// içine kısa bir neden yazar. [today] gelecek tarih reddi için yerel gündür.
NarrativeItem? validateNarrativeItem(
  Map<String, dynamic> raw, {
  required DateTime today,
  required NarrativeSource source,
  List<String>? reason,
}) {
  NarrativeItem? reject(String why) {
    reason?.add(why);
    return null;
  }

  final kind = raw['kind'];
  if (kind is! String) return reject('kind');
  final spec = kNarrativeKinds[kind];
  if (spec == null) return reject('unknown_kind');
  final domain = raw['domain'];
  if (domain != null && domain != spec.domain.name) {
    return reject('domain_mismatch');
  }

  final date = _parseDay(raw['date']);
  if (date == null) return reject('date');
  if (date.isAfter(_day(today))) return reject('future_date');

  final confidence = raw['confidence'];
  if (confidence is! num ||
      !confidence.isFinite ||
      confidence < 0 ||
      confidence > 1) {
    return reject('confidence');
  }

  final span = raw['span'];
  if (span is! String || span.trim().isEmpty) return reject('span');
  if (span.length > kNarrativeSpanMax) return reject('span_length');

  final rawValue = raw['value'];
  final rawText = raw['text'];
  double? value;
  String? text;
  if (spec.textOnly) {
    if (rawValue != null) return reject('value_on_note');
    if (rawText is! String || rawText.trim().isEmpty) return reject('text');
    if (rawText.length > kNarrativeTextMax) return reject('text_length');
    text = rawText.trim();
  } else {
    if (rawValue is! num || !rawValue.isFinite) return reject('value');
    value = rawValue.toDouble();
    final min = spec.min;
    final max = spec.max;
    if (min != null && (spec.minExclusive ? value <= min : value < min)) {
      return reject('range');
    }
    if (max != null && value > max) return reject('range');
    if (spec.integer && value != value.truncateToDouble()) {
      return reject('integer');
    }
    final unit = raw['unit'];
    if (unit != null && unit != spec.unit) return reject('unit');
    if (rawText != null) {
      if (rawText is! String || rawText.length > kNarrativeTextMax) {
        return reject('text');
      }
      text = rawText.trim().isEmpty ? null : rawText.trim();
    }
  }

  return NarrativeItem(
    domain: spec.domain,
    kind: kind,
    value: value,
    unit: spec.unit,
    text: text,
    date: date,
    confidence: confidence.toDouble(),
    span: span.trim(),
    source: source,
  );
}

/// Bir ayrıştırma turunun sonucu: geçerli öğeler, reddedilen sayısı ve en
/// fazla bir açıklayıcı soru (tasarım §3.4).
class NarrativeParseResult {
  final List<NarrativeItem> items;
  final int rejected;
  final String? question;

  const NarrativeParseResult({
    required this.items,
    this.rejected = 0,
    this.question,
  });

  /// Gateway yanıtı `{items: [...], question?: string}`. Bozuk yapı tamamen
  /// reddedilmez; okunabilen öğeler alınır, kalanı [rejected]'a sayılır.
  factory NarrativeParseResult.fromGatewayJson(
    Map<String, dynamic> json, {
    required DateTime today,
  }) {
    final rawItems = json['items'];
    final items = <NarrativeItem>[];
    var rejected = 0;
    if (rawItems is List) {
      for (final raw in rawItems) {
        final item = raw is Map<String, dynamic>
            ? validateNarrativeItem(
                raw,
                today: today,
                source: NarrativeSource.aiInferred,
              )
            : null;
        if (item == null) {
          rejected++;
        } else {
          items.add(item);
        }
      }
    }
    final q = json['question'];
    final question = q is String && q.trim().isNotEmpty ? q.trim() : null;
    return NarrativeParseResult(
      items: items,
      rejected: rejected,
      question: question,
    );
  }
}

/// L3 çıktısını birleşik şemaya çevirir. `unknown` parçalar öğe olmaz; çağıran
/// onları "anlaşılmadı" olarak ayrıca gösterir. L3'ün `confident=false`
/// işareti düşük güvene (0.5) çevrilir; kesin kurallar 0.9 alır.
NarrativeItem? narrativeItemFromCapture(CapturedEntry entry, DateTime day) {
  final amount = entry.amount;
  if (amount == null) return null;
  final String kind;
  switch (entry.type) {
    case CaptureType.expense:
      kind = 'expense';
    case CaptureType.income:
      kind = 'income';
    case CaptureType.water:
      kind = 'water_ml';
    case CaptureType.sleep:
      kind = 'sleep_hours';
    case CaptureType.caffeine:
      kind = 'caffeine_count';
    case CaptureType.workout:
      kind = 'workout_minutes';
    case CaptureType.steps:
      kind = 'steps';
    case CaptureType.mood:
      kind = 'mood_score';
    case CaptureType.unknown:
      return null;
  }
  final raw = entry.raw.length > kNarrativeSpanMax
      ? entry.raw.substring(0, kNarrativeSpanMax)
      : entry.raw;
  return validateNarrativeItem(
    {
      'kind': kind,
      'value': amount,
      'date': _dayKey(day),
      'confidence': entry.confident ? 0.9 : 0.5,
      'span': raw,
    },
    today: day,
    source: NarrativeSource.deterministic,
  );
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

String _dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

final RegExp _dayPattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

DateTime? _parseDay(Object? raw) {
  if (raw is! String) return null;
  final m = _dayPattern.firstMatch(raw);
  if (m == null) return null;
  final y = int.parse(m.group(1)!);
  final mo = int.parse(m.group(2)!);
  final d = int.parse(m.group(3)!);
  final parsed = DateTime(y, mo, d);
  // DateTime 2026-02-30'u sessizce Mart'a taşır; takvim dışı gün reddedilir.
  if (parsed.year != y || parsed.month != mo || parsed.day != d) return null;
  return parsed;
}

/// F1.2 — `narrative_extract` isteğinin metni. Prompt'un "disclosed local
/// reference date" ve "disclosed currency" dediği iki satır burada yazılır;
/// anlatı değiştirilmeden altına eklenir. Hafıza bağlamı gönderilmez (§4).
String narrativeGatewayText({
  required String narrative,
  required DateTime today,
  required String currencyCode,
}) {
  final d = DateTime(today.year, today.month, today.day);
  final iso =
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
  return 'Local reference date: $iso\n'
      'Currency: ${currencyCode.trim().toUpperCase()}\n\n'
      '${narrative.trim()}';
}
