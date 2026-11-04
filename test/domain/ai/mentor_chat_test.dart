import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/ai/mentor_chat.dart';

// Çok turlu mentör (2026-11-04): istekle giden geçmiş penceresinin sınırları.
void main() {
  const a = AiChatExchange('q1', 'a1');
  const b = AiChatExchange('q2', 'a2');
  const c = AiChatExchange('q3', 'a3');

  List<AiChatTurn> window(
    List<AiChatExchange> conv, {
    String question = 'now',
    int maxMessages = 8,
    int maxBytes = 1000,
  }) => selectChatWindow(
    conv,
    question: question,
    maxMessages: maxMessages,
    maxBytes: maxBytes,
  );

  test('boş sohbet ya da 0 sınırı → tek tur (pencere yok)', () {
    expect(window(const []), isEmpty);
    expect(window(const [a, b], maxMessages: 0), isEmpty);
    expect(window(const [a, b], maxMessages: 1), isEmpty);
  });

  test('eskiden yeniye, user/assistant sırasıyla', () {
    expect(window(const [a, b]), const [
      AiChatTurn.user('q1'),
      AiChatTurn.assistant('a1'),
      AiChatTurn.user('q2'),
      AiChatTurn.assistant('a2'),
    ]);
    expect(
      [
        for (final t in window(const [a, b, c])) t.toWire()['role'],
      ],
      ['user', 'assistant', 'user', 'assistant', 'user', 'assistant'],
    );
  });

  test('mesaj sınırı en yeni çiftleri tutar', () {
    expect(window(const [a, b, c], maxMessages: 4), const [
      AiChatTurn.user('q2'),
      AiChatTurn.assistant('a2'),
      AiChatTurn.user('q3'),
      AiChatTurn.assistant('a3'),
    ]);
    // Odd bound never splits a pair.
    expect(window(const [a, b, c], maxMessages: 5), hasLength(4));
  });

  test('bayt bütçesi soruyu da sayar (UTF-8, tam sınır)', () {
    // 'now' = 3, each pair = 4 bytes → 3 + 4 + 4 = 11.
    expect(window(const [a, b], maxBytes: 11), hasLength(4));
    expect(window(const [a, b], maxBytes: 10), hasLength(2));
    expect(window(const [a, b], maxBytes: 6), isEmpty);
    // 'ı' is 2 bytes in UTF-8.
    const tr = AiChatExchange('ı', 'ı');
    expect(window(const [tr], question: 'ı', maxBytes: 6), hasLength(2));
    expect(window(const [tr], question: 'ı', maxBytes: 5), isEmpty);
  });

  test('pencere bitişiktir: sığmayan çiftte durur, atlamaz', () {
    final big = AiChatExchange('Q' * 500, 'A' * 500);
    expect(window([a, big, c], maxBytes: 100), const [
      AiChatTurn.user('q3'),
      AiChatTurn.assistant('a3'),
    ]);
  });

  test('boş yanıtlı çift pencereyi keser', () {
    expect(window(const [a, AiChatExchange('q2', '  '), c]), hasLength(2));
  });
}
