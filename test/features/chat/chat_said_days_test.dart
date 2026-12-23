// L2-058 — the days a chat text says, which the model's days are checked
// against. "dün gece" is also the waking day only for a sleep record.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/chat/local_chat_intent.dart';

final _now = DateTime(2026, 12, 14, 12);
final _today = DateTime(2026, 12, 14);
final _yesterday = DateTime(2026, 12, 13);

void main() {
  test('"dün gece" of a purchase is yesterday only', () {
    final s = saidDays(
      'dün gece 50 lira kahve, bugün 30 lira taksi',
      now: _now,
    );
    expect(s.days, {_yesterday: 1, _today: 1});
    expect(s.open, isFalse);
  });

  test('"dün gece" of a sleep record may be either day', () {
    final s = saidDays('dün gece 7 saat uyudum', now: _now);
    expect(s.days, {_yesterday: 1, _today: 1});
  });

  test('"last night" of a purchase is yesterday only', () {
    final s = saidDays(r'last night spent $20 on dinner', now: _now);
    expect(s.days, {_yesterday: 1});
  });
}
