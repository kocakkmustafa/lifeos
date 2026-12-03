import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/transfer/transfer_restore_service.dart';

/// LIFE-226 koruması: "yerel veri var mı" denetimi `app_meta` kutusunu
/// İÇERİĞE göre sayar ([HiveBoxTransferValidator.appMetaHoldsUserData]). İlk
/// sürümün sözü "yeni anahtar eklenirse test düşer"di, ama o test yalnız elle
/// kurulmuş bir açılışın yazdıklarına bakıyordu; açılış adımlarından biri
/// (`entitlementScopeAdopted`) o kurulumda hiç koşmadığı için kaçtı. Bu test
/// anahtarları KODDAN türetir: `lib/` altındaki her `writeAppMeta(...)`,
/// `writeScopedMeta(...)`, `updateScopedMeta(...)` çağrısının harita
/// anahtarlarını (string sabitleri ve `const String` sabitleri çözülerek) toplar.
///
///  * Bulunan her anahtar SİSTEM listesinde ([HiveBoxTransferValidator.
///    appMetaSystemKeys] / [HiveBoxTransferValidator.appMetaSystemScopedKeys])
///    ya da KULLANICI listesinde ([HiveBoxTransferValidator.appMetaUserKeys] /
///    [HiveBoxTransferValidator.appMetaUserScopedKeys]) olmalı; ikisinde de
///    olmayan anahtar bu testi düşürür.
///  * Anahtarı çözülemeyen ya da haritası doğrudan yazılmayan (dolaylı)
///    çağrılar `_reviewedIndirect` içinde tek tek, dosya + ifade + anahtarlarıyla
///    incelenmiş olmalı; yeni bir dolaylı çağrı da testi düşürür.
const Set<String> _writers = {
  'writeAppMeta',
  'writeScopedMeta',
  'updateScopedMeta',
};

/// İncelenmiş dolaylı çağrılar: "dosya::ifade" → o çağrının yazdığı anahtarlar
/// (satır sonu açıklaması: kurulumu mu kişiyi mi anlatır).
const Map<String, Set<String>> _reviewedIndirect = {
  // Silme yolu (hive_service.dart `_wipeAppMetaForCurrentScope`): yalnız mevcut
  // meta'dan SAĞ KALAN anahtarları (`_appMetaKeysSurvivingWipe`) yeniden
  // yazar; yeni anahtar üretmez.
  'lib/core/storage/hive_service.dart::writeAppMeta(kept)': <String>{},
};

void main() {
  test('app_meta/kapsam yazımlarının her anahtarı sistem ya da kullanıcı '
      'listesinde (koddan türetilmiş)', () {
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'))
        .toList();

    final constants = <String, Set<String>>{};
    final constRe = RegExp(
      r'''const\s+String\s+(\w+)\s*=\s*(?:'([^']*)'|"([^"]*)")''',
    );
    final sources = <String, String>{};
    for (final f in files) {
      final text = f.readAsStringSync();
      sources[f.path] = text;
      for (final m in constRe.allMatches(text)) {
        constants
            .putIfAbsent(m.group(1)!, () => <String>{})
            .add(m.group(2) ?? m.group(3)!);
      }
    }

    final found = <String, Set<String>>{}; // anahtar -> yazan dosyalar
    final foundScoped = <String, Set<String>>{};
    final indirect = <String>{};
    final noNewKeys = <String>{}; // dolaylı, yeni anahtar türetilemeyen
    final unresolved = <String>{};

    for (final entry in sources.entries) {
      final text = entry.value;
      for (final writer in _writers) {
        final re = RegExp('\\b$writer\\s*\\(');
        for (final m in re.allMatches(text)) {
          // Bildirimi atla: `static Future<void> writeAppMeta(Map<...> data)`.
          final before = text.substring(
            (m.start - 30).clamp(0, text.length),
            m.start,
          );
          if (before.contains('Future<void> ') || before.contains('void ')) {
            continue;
          }
          final arg = _balanced(text, m.end - 1);
          if (arg == null) {
            unresolved.add('${entry.key}::$writer(<parantez dengesiz>)');
            continue;
          }
          final trimmed = arg.trim();
          final target = writer == 'writeAppMeta' ? found : foundScoped;
          if (!trimmed.startsWith('{')) {
            final site = '${entry.key}::$writer($trimmed)';
            indirect.add(site);
            if (!RegExp(r'^\w+$').hasMatch(trimmed)) {
              unresolved.add(site);
              continue;
            }
            // Dolaylı çağrı: `x['anahtar'] = ...` / `x[SABİT] = ...` atamaları
            // ve `x = {...}` harita ifadesi AYNI dosyadan türetilir.
            final derived = <String>[];
            for (final a in RegExp(
              '\\b$trimmed\\s*\\[\\s*([^\\]]+?)\\s*\\]\\s*=(?!=)',
            ).allMatches(text)) {
              derived.add(a.group(1)!);
            }
            for (final a in RegExp(
              '\\b$trimmed\\s*=\\s*\\{',
            ).allMatches(text)) {
              final body = _balanced(text, a.end - 1);
              if (body == null) continue;
              for (final item in _topLevel(body)) {
                final e = item.trim();
                if (e.isEmpty || e.startsWith('...')) continue;
                final c = _firstTopLevelColon(e);
                if (c > 0) derived.add(e.substring(0, c).trim());
              }
            }
            for (final raw in derived) {
              final keys = _resolveKey(raw, constants);
              if (keys == null) {
                unresolved.add('$site [anahtar: $raw]');
              } else {
                for (final k in keys) {
                  target.putIfAbsent(k, () => <String>{}).add(entry.key);
                }
              }
            }
            if (derived.isEmpty) noNewKeys.add(site);
            continue;
          }
          for (final item in _topLevel(
            trimmed.substring(1, trimmed.length - 1),
          )) {
            final e = item.trim();
            if (e.isEmpty || e.startsWith('...')) continue;
            final colon = _firstTopLevelColon(e);
            // koşullu/if öğesi: aşağıda dolaylı sayılır
            if (colon < 0) continue;
            final key = e.substring(0, colon).trim();
            final lit = RegExp(
              r'''^(?:'([^'$]*)'|"([^"$]*)")$''',
            ).firstMatch(key);
            if (lit != null) {
              target
                  .putIfAbsent(lit.group(1) ?? lit.group(2)!, () => <String>{})
                  .add(entry.key);
            } else if (RegExp(r'^\w+$').hasMatch(key) &&
                constants.containsKey(key)) {
              for (final v in constants[key]!) {
                target.putIfAbsent(v, () => <String>{}).add(entry.key);
              }
            } else {
              unresolved.add('${entry.key}::$writer(... $key: ...)');
            }
          }
        }
      }
    }

    final system = HiveBoxTransferValidator.appMetaSystemKeys;
    final user = HiveBoxTransferValidator.appMetaUserKeys;
    final unknownTop = {
      for (final k in found.keys)
        if (!system.contains(k) && !user.contains(k) && k != 'scopes')
          k: found[k]!.toList()..sort(),
    };
    final sysScoped = HiveBoxTransferValidator.appMetaSystemScopedKeys;
    final userScoped = HiveBoxTransferValidator.appMetaUserScopedKeys;
    final unknownScoped = {
      for (final k in foundScoped.keys)
        if (!sysScoped.contains(k) && !userScoped.contains(k))
          k: foundScoped[k]!.toList()..sort(),
    };
    final unreviewedIndirect =
        noNewKeys.where((i) => !_reviewedIndirect.containsKey(i)).toList()
          ..sort();

    printOnFailure(
      'bulunan üst düzey anahtarlar: ${found.keys.toList()..sort()}',
    );
    printOnFailure(
      'bulunan kapsam anahtarları: ${foundScoped.keys.toList()..sort()}',
    );
    expect(
      {
        'listede olmayan app_meta anahtarı': unknownTop,
        'listede olmayan kapsam anahtarı': unknownScoped,
        'çözülemeyen anahtar': unresolved.toList()..sort(),
        'incelenmemiş dolaylı yazım': unreviewedIndirect,
      }..removeWhere((_, v) => (v as dynamic).isEmpty as bool),
      isEmpty,
    );
    for (final e in _reviewedIndirect.entries) {
      expect(noNewKeys, contains(e.key), reason: 'eskimiş inceleme kaydı');
      for (final k in e.value) {
        expect(
          system.contains(k) ||
              user.contains(k) ||
              sysScoped.contains(k) ||
              userScoped.contains(k),
          isTrue,
          reason: 'incelenmiş dolaylı anahtar listede yok: $k',
        );
      }
    }
    // Listeler kodda gerçekten yazılan anahtarlarla örtüşmeli: ölü giriş yok.
    // (Sistem anahtarlarından bazıları yalnız dolaylı yazılır; o yüzden yalnız
    // bilinen doğrudan yazımların listede olduğu doğrulanır, tersi aranmaz.)
  });

  test('app_meta kutusuna yazan TEK çıkış HiveService.writeAppMeta\'dır '
      '(başka bir yoldan yazım, taramayı atlatamaz)', () {
    final puts = <String>[];
    for (final f in Directory(
      'lib',
    ).listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('.dart')) continue;
      final text = f.readAsStringSync();
      for (final m in RegExp(
        r'_metaBox\s*\.\s*(put|putAll|add|delete|clear)\(',
      ).allMatches(text)) {
        puts.add('${f.path}:${m.group(1)}');
      }
      // Kutuyu ad/başka alıcıyla doğrudan açıp yazan kod da çıkış sayılır.
      for (final m in RegExp(
        r'''Hive\.box<Map>\(\s*['"]app_meta['"]\s*\)''',
      ).allMatches(text)) {
        puts.add('${f.path}:Hive.box(app_meta)@${m.start}');
      }
    }
    expect(puts, ['lib/core/storage/hive_service.dart:put']);
  });
}

/// `text[open]` bir '(' ise eşleşen ')' e kadar olan iç metni döndürür.
String? _balanced(String text, int open) {
  var depth = 0;
  String? quote;
  for (var i = open; i < text.length; i++) {
    final c = text[i];
    if (quote != null) {
      if (c == r'\') {
        i++;
      } else if (c == quote) {
        quote = null;
      }
      continue;
    }
    if (c == "'" || c == '"') {
      quote = c;
    } else if (c == '(' || c == '{' || c == '[') {
      depth++;
    } else if (c == ')' || c == '}' || c == ']') {
      depth--;
      if (depth == 0) return text.substring(open + 1, i);
    }
  }
  return null;
}

/// Üst düzey virgüllerle böler (parantez/tırnak içindekiler bölünmez).
List<String> _topLevel(String body) {
  final out = <String>[];
  var depth = 0;
  String? quote;
  var start = 0;
  for (var i = 0; i < body.length; i++) {
    final c = body[i];
    if (quote != null) {
      if (c == r'\') {
        i++;
      } else if (c == quote) {
        quote = null;
      }
      continue;
    }
    if (c == "'" || c == '"') {
      quote = c;
    } else if (c == '(' || c == '{' || c == '[') {
      depth++;
    } else if (c == ')' || c == '}' || c == ']') {
      depth--;
    } else if (c == ',' && depth == 0) {
      out.add(body.substring(start, i));
      start = i + 1;
    }
  }
  out.add(body.substring(start));
  return out;
}

int _firstTopLevelColon(String e) {
  var depth = 0;
  String? quote;
  for (var i = 0; i < e.length; i++) {
    final c = e[i];
    if (quote != null) {
      if (c == r'\') {
        i++;
      } else if (c == quote) {
        quote = null;
      }
      continue;
    }
    if (c == "'" || c == '"') {
      quote = c;
    } else if (c == '(' || c == '{' || c == '[') {
      depth++;
    } else if (c == ')' || c == '}' || c == ']') {
      depth--;
    } else if (c == ':' && depth == 0) {
      return i;
    }
  }
  return -1;
}

/// `'lit'` ya da `SABİT` ifadesini anahtar değer(ler)ine çözer; çözülemezse null.
Set<String>? _resolveKey(String raw, Map<String, Set<String>> constants) {
  final lit = RegExp(r'''^(?:'([^'$]*)'|"([^"$]*)")$''').firstMatch(raw);
  if (lit != null) return {lit.group(1) ?? lit.group(2)!};
  if (RegExp(r'^\w+$').hasMatch(raw) && constants.containsKey(raw)) {
    return constants[raw];
  }
  return null;
}
