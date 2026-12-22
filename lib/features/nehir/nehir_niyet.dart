// LIFE-UX-04 adım B — niyet ayrımı (saf Dart). ADR-D01 Soru 4: yerel kural;
// soru metni asla kayda dönüşmez. `MemoryQuestionParser` tek başına soru
// ölçütü değildir: "yarın 14:00 toplantı" gibi bir KAYIT cümlesini de
// ayrıştırır; bu yüzden soru ipucu (soru işareti/soru sözcüğü) ayrıca aranır.
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/memory/memory_query.dart';
import 'package:lifeos/domain/memory/memory_question_parser.dart';

enum NehirNiyet {
  /// Hafıza sorusu: yalnız onaylı kayıtlardan yanıtlanır.
  hafizaSorusu,

  /// Soru gibi ama yerel hafıza kapsamı dışında: dürüst "yanıtlayamıyorum".
  kapsamDisiSoru,

  /// Kayıt: aday(lar) → onay kartı.
  kayit,

  /// Ne soru ne kayıt olarak anlaşıldı.
  anlasilmadi,
}

const _soruSozcukleri = {
  'mi', // mı/mi
  'mu', // mu/mü
  'kac',
  'hangi',
  'nasil',
  'nerede',
  'kim',
  'neden',
  'nicin',
  'how',
  'what',
  'when',
  'which',
  'where',
  'who',
  'why',
  'any',
  'listele',
};

const _soruObekleri = [
  ' ne kadar ',
  ' ne zaman ',
  ' is there ',
  ' are there ',
  ' do i ',
  ' did i ',
];

/// Metin soru gibi mi (soru işareti ya da soru sözcüğü)?
bool nehirSoruIpucu(String text) {
  // ASCII ?, tam genişlik ？ (ja/zh) ve Arapça ؟
  if (text.contains('?') || text.contains('？') || text.contains('؟')) {
    return true;
  }
  final norm = MemoryQuestionParser.normalize(text);
  final padded = ' $norm ';
  if (_soruObekleri.any(padded.contains)) return true;
  return norm.split(' ').any(_soruSozcukleri.contains);
}

NehirNiyet nehirNiyet(
  String text,
  DateTime now,
  List<CaptureCandidate> adaylar,
) {
  final q = MemoryQuestionParser.parse(text, now);
  final bilinen = adaylar.where((c) => c.kind != CandidateKind.unknown);
  final onaylanabilir = bilinen.any((c) => c.missingFields.isEmpty);
  if (nehirSoruIpucu(text)) {
    return q != null ? NehirNiyet.hafizaSorusu : NehirNiyet.kapsamDisiSoru;
  }
  // İpucu yok, onaylanabilir kayıt da yok ama AÇIK dönem var ("önümüzdeki 14
  // günde faturalarım"): soru. Dönemsiz ("internet faturası 312 TL") kayıttır;
  // eksik tarih kartta sorulur.
  if (q != null && !onaylanabilir && q.period.kind != MemoryPeriodKind.all) {
    return NehirNiyet.hafizaSorusu;
  }
  if (bilinen.isEmpty) return NehirNiyet.anlasilmadi;
  return NehirNiyet.kayit;
}
