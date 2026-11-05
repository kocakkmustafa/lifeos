import 'dart:convert';

/// Çok turlu mentör sohbeti (kurucu kararı 2026-11-04).
///
/// Sohbet yalnız cihazda, ekran açıkken bellekte tutulur. Bir `ask`
/// isteğine en son turlardan sınırlı bir pencere eklenir; sunucu turları
/// saklamaz (yalnız istek özeti, eskisi gibi). Tur ve bayt sınırlarını
/// sunucu belirler (GET metadata: `maxHistoryMessages`, `maxInputBytes`).
class AiChatTurn {
  const AiChatTurn.user(this.text) : fromUser = true;
  const AiChatTurn.assistant(this.text) : fromUser = false;

  final bool fromUser;
  final String text;

  Map<String, String> toWire() => {
    'role': fromUser ? 'user' : 'assistant',
    'text': text,
  };

  @override
  bool operator ==(Object other) =>
      other is AiChatTurn && other.fromUser == fromUser && other.text == text;

  @override
  int get hashCode => Object.hash(fromUser, text);
}

/// Bir soru ve ona gelen yanıt. Yanıtsız (hata, iptal) soru sohbete girmez:
/// sunucu turların kullanıcı/yanıt sırasıyla gelmesini şart koşar.
class AiChatExchange {
  const AiChatExchange(this.question, this.answer);
  final String question, answer;
}

int _bytes(String s) => utf8.encode(s).length;

/// Yeni soruyla birlikte gönderilecek geçmiş penceresi (eskiden yeniye).
///
/// En yeni çiftten geriye doğru, hem mesaj sayısı ([maxMessages]) hem de
/// soru dahil toplam UTF-8 bayt ([maxBytes]) sınırına sığan çiftler alınır.
/// Pencere bitişiktir: sığmayan ilk çiftte durulur, aradan çift atlanmaz.
/// Boş metinli çiftler zaten [AiChatExchange] olarak eklenmez; burada da
/// savunma olarak atlanmaz, pencere orada biter.
List<AiChatTurn> selectChatWindow(
  List<AiChatExchange> conversation, {
  required String question,
  required int maxMessages,
  required int maxBytes,
}) {
  var budget = maxBytes - _bytes(question);
  final picked = <AiChatExchange>[];
  for (var i = conversation.length - 1; i >= 0; i--) {
    if ((picked.length + 1) * 2 > maxMessages) break;
    final e = conversation[i];
    if (e.question.trim().isEmpty || e.answer.trim().isEmpty) break;
    final cost = _bytes(e.question) + _bytes(e.answer);
    if (cost > budget) break;
    budget -= cost;
    picked.add(e);
  }
  return [
    for (final e in picked.reversed) ...[
      AiChatTurn.user(e.question),
      AiChatTurn.assistant(e.answer),
    ],
  ];
}
