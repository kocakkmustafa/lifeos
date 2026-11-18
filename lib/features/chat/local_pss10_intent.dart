// LIFE-UI-08d — PSS-10 sohbet akışı için saf Dart tanıma/puanlama yardımcıları.
//
// Ağ yok, AI yok, yazma yok. Madde sözü burada DEĞİL, ARB'dedir (tr/en).
// Yanıt uydurulmaz: yalnız 0–4 rakamı ya da beş seçenek etiketi kabul edilir;
// başka her şey geçersizdir ve aynı madde yeniden sorulur.
import 'package:lifeos/features/chat/local_health_intent.dart' show foldTr;
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';

// Genel "stres testi / stress test" TETİK DEĞİL (kardiyak stres testi vb.).
final _start = RegExp(
  r'\bpss[\s-]?10\b|\bpss\b|stres olcegi|algilanan stres|'
  r'perceived stress scale|perceived stress',
);

// Silme/düzeltme/geçmiş-sonuç fiilleri varken tetik iptal (kayıt işlemleri
// düzelt/sil yoluna aittir; "yaptırdım" tıbbi bir testi anlatır).
final _veto = RegExp(
  r'\bsil|\bsilsene|duzelt|degistir|guncelle|yaptirdim|yaptirdik|sonuc|'
  r'\bdelete|\bremove|\bedit\b|\bcorrect|\bresults?\b|\bhad\b|\btook\b',
);

/// Açık PSS-10 isteği ("PSS-10 yapalım", "algılanan stres ölçeği",
/// "perceived stress scale"); sil/düzelt/sonuç/yaptırdım fiilleriyle başlamaz.
bool wantsPss10(String text) {
  final f = foldTr(text);
  return _start.hasMatch(f) && !_veto.hasMatch(f);
}

const _cancelWords = {
  'iptal',
  'iptal et',
  'vazgec',
  'vazgectim',
  'cancel',
  'stop',
  'quit',
};

bool isPss10Cancel(String text) => _cancelWords.contains(_norm(text));

String _norm(String t) => foldTr(
  t,
).replaceAll(RegExp(r'[.!?,]+$'), '').replaceAll(RegExp(r'\s+'), ' ').trim();

// 0 Hiçbir zaman · 1 Neredeyse hiç · 2 Bazen · 3 Oldukça sık · 4 Çok sık
const _words = <String, int>{
  'hicbir zaman': 0,
  'asla': 0,
  'never': 0,
  'neredeyse hic': 1,
  'almost never': 1,
  'bazen': 2,
  'sometimes': 2,
  'oldukca sik': 3,
  'fairly often': 3,
  'cok sik': 4,
  'very often': 4,
};

/// 0–4 ya da seçenek etiketi; aksi hâlde null (geçersiz → yeniden sor).
///
/// [localizedLabels]: ekranda gösterilen yerelleştirilmiş seçenek etiketleri
/// (0..4 sırasıyla); kullanıcı kendi dilindeki etiketi aynen yazabilir.
int? parsePss10Answer(String text, {List<String> localizedLabels = const []}) {
  final n = _norm(text);
  if (RegExp(r'^[0-4]$').hasMatch(n)) return int.parse(n);
  final w = _words[n];
  if (w != null) return w;
  for (var i = 0; i < localizedLabels.length && i < 5; i++) {
    if (_norm(localizedLabels[i]) == n) return i;
  }
  return null;
}

/// Standart PSS-10: 4., 5., 7., 8. madde ters puanlanır (0 tabanlı 3,4,6,7).
/// Kaynak: PSS10Result.computeTotal (tek doğruluk noktası). 0–40.
int pss10Total(List<int> answers) => PSS10Result.computeTotal(answers);
