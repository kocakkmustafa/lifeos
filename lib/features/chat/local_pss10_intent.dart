// LIFE-UI-08d — PSS-10 sohbet akışı için saf Dart tanıma/puanlama yardımcıları.
//
// Ağ yok, AI yok, yazma yok. Madde sözü burada DEĞİL, ARB'dedir (tr/en).
// Yanıt uydurulmaz: yalnız 0–4 rakamı ya da beş seçenek etiketi kabul edilir;
// başka her şey geçersizdir ve aynı madde yeniden sorulur.
import 'package:lifeos/features/chat/local_health_intent.dart' show foldTr;
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';

final _start = RegExp(
  r'\bpss[\s-]?10\b|stres testi|stres olcegi|algilanan stres|'
  r'perceived stress|stress test|stress scale',
);

/// Açık PSS-10 isteği ("PSS-10 yapalım", "stres testi", "perceived stress scale").
bool wantsPss10(String text) => _start.hasMatch(foldTr(text));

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
int? parsePss10Answer(String text) {
  final n = _norm(text);
  if (RegExp(r'^[0-4]$').hasMatch(n)) return int.parse(n);
  return _words[n];
}

/// Standart PSS-10: 4., 5., 7., 8. madde ters puanlanır (0 tabanlı 3,4,6,7).
/// Kaynak: PSS10Result.computeTotal (tek doğruluk noktası). 0–40.
int pss10Total(List<int> answers) => PSS10Result.computeTotal(answers);
