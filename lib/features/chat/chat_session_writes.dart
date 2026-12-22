// LIFE-UI-08e — sohbetin BU OTURUMDA yazdığı kayıtların günlüğü (yalnız bellek).
// Düzelt/sil yalnız buradaki kayıtlara uygulanır; başka kayıt aday değildir.
import 'package:lifeos/features/chat/local_edit_intent.dart';
import 'package:lifeos/features/chat/local_health_intent.dart' show foldTr;

class ChatWrite {
  ChatWrite({
    required this.kind,
    required this.id,
    required this.label,
    this.dose = '',
    this.target,
    this.unit = '',
    this.day = '',
    this.amount,
    this.raw = '',
    this.candidateId,
    this.ownerRef = '',
  });

  /// med | habit | goal | gratitude
  final EditKind kind;

  /// İlaç/alışkanlık/hedef kimliği; şükranda boş.
  final String id;

  /// Kullanıcıya gösterilen ad (ilaç adı, alışkanlık adı, hedef başlığı,
  /// şükran metni).
  final String label;
  String dose;
  double? target;
  final String unit;

  /// Şükran günü (yyyy-MM-dd).
  final String day;

  /// LIFE-UI-11 (su/uyku/harcama/gelir/ruh hâli/tahlil): silmek için kaydın
  /// yazılırken bilinen değerleri. `id` tahlilde tahlil satır kimliğidir.
  final double? amount;
  final String raw;
  final String? candidateId;
  final String ownerRef;

  /// Silmesi başladı ama bitmedi: kalanı sonraki açılışta silinir.
  bool eraseStarted = false;

  /// Süren düzelt/sil onayı; sonraki onay onu bekler.
  Future<void>? running;
}

/// En yeni önce. Bir günün tek ruh hâli vardır: üzerine yazılmış olan aday
/// değildir, sonuncusu geri alınınca yeniden aday olur.
List<ChatWrite> _pool(List<ChatWrite> writes, EditKind kind) {
  final moodDays = <String>{};
  return [
    for (final w in writes.reversed)
      if ((kind == EditKind.any || w.kind == kind) &&
          (w.kind != EditKind.mood || moodDays.add(w.day)))
        w,
  ];
}

/// Cümlede ADI geçen kayıtlar (en yeni önce); ad yoksa boş.
List<ChatWrite> namedCandidates(
  List<ChatWrite> writes,
  EditKind kind,
  String foldedText,
) => [
  for (final w in _pool(writes, kind))
    if (foldTr(w.label).trim().length >= 3 &&
        foldedText.contains(foldTr(w.label).trim()))
      w,
];

/// Ad eşleşmesi varsa yalnız o kayıtlar; yoksa türün (ya da son yazım türünün)
/// kayıtları. Çağıran, ad yokken yalnız net bir gösterge varsa çağırır.
List<ChatWrite> editCandidates(
  List<ChatWrite> writes,
  EditKind kind,
  String foldedText,
) {
  final named = namedCandidates(writes, kind, foldedText);
  return named.isNotEmpty ? named : _pool(writes, kind);
}
