import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/consent/ai_task_consent.dart';

/// İstemcideki görev tabanı tablosu sunucudakiyle AYNI olmalı
/// (`supabase/functions/ai-gateway/handler.ts`, `TASK_FLOOR`). Sunucu cevabı
/// tabloyu vermediği için fark ancak burada yakalanır.
void main() {
  test('aiTaskFloor sunucudaki TASK_FLOOR ile aynı', () {
    final src = File(
      'supabase/functions/ai-gateway/handler.ts',
    ).readAsStringSync();
    final block = RegExp(
      r'export const TASK_FLOOR[^=]*=\s*\{(.*?)\n\};',
      dotAll: true,
    ).firstMatch(src);
    expect(block, isNotNull, reason: 'TASK_FLOOR bloğu bulunamadı');
    final server = <String, Set<String>>{};
    for (final m in RegExp(
      r'(\w+):\s*\[([^\]]*)\]',
    ).allMatches(block!.group(1)!)) {
      server[m.group(1)!] = {
        for (final c in m.group(2)!.split(','))
          if (c.trim().isNotEmpty) c.trim().replaceAll('"', ''),
      };
    }
    final client = {
      for (final e in aiTaskFloor.entries)
        e.key: {for (final c in e.value) c.wire},
    };
    expect(client, server);
  });
}
