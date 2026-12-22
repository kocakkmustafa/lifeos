// Geri alma adayları: üzerine yazılmış ruh hâli kaydı aday değildir.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/chat/chat_session_writes.dart';
import 'package:lifeos/features/chat/local_edit_intent.dart';

void main() {
  ChatWrite w(EditKind kind, String label, String day) =>
      ChatWrite(kind: kind, id: '', label: label, day: day);
  List<String> labels(List<ChatWrite> writes, EditKind kind) => [
    for (final x in editCandidates(writes, kind, 'sil')) x.label,
  ];

  test('aynı günün ruh hâli güncellendi: yalnız sonuncusu aday', () {
    final writes = [
      w(EditKind.mood, 'dört', '2026-12-22'),
      w(EditKind.mood, 'iki', '2026-12-22'),
    ];
    expect(labels(writes, EditKind.mood), ['iki']);
    // Sonuncu geri alınınca önceki yeniden geçerlidir.
    writes.removeLast();
    expect(labels(writes, EditKind.mood), ['dört']);
  });

  test('başka günün ruh hâli ve öbür türler ayrı ayrı aday kalır', () {
    expect(
      labels([
        w(EditKind.mood, 'dört', '2026-12-21'),
        w(EditKind.mood, 'iki', '2026-12-22'),
      ], EditKind.mood),
      ['iki', 'dört'],
    );
    expect(
      labels([
        w(EditKind.water, '250 ml', '2026-12-22'),
        w(EditKind.water, '500 ml', '2026-12-22'),
      ], EditKind.water),
      ['500 ml', '250 ml'],
    );
  });
}
