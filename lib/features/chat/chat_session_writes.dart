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
}

/// Aday listesi (en yeni önce). Kullanıcı bir ad yazdıysa ve adı geçen kayıtlar
/// varsa yalnız onlar; aksi hâlde türün tümü.
List<ChatWrite> editCandidates(
  List<ChatWrite> writes,
  EditKind kind,
  String foldedText,
) {
  final all = [
    for (final w in writes.reversed)
      if (kind == EditKind.any || w.kind == kind) w,
  ];
  final named = [
    for (final w in all)
      if (foldTr(w.label).trim().length >= 3 &&
          foldedText.contains(foldTr(w.label).trim()))
        w,
  ];
  return named.isNotEmpty ? named : all;
}
