import 'package:flutter_test/flutter_test.dart';

import '../../helpers/meta_write_scanner.dart';

/// LIFE-226 bekçi taramasının KENDİ sınaması: her kaçak, sentetik bir kaynak
/// parçasıyla yakalanıyor mu (mutasyon gibi: kaçağı yeniden açan değişiklik bu
/// testlerden birini düşürür). Gerçek `lib/` taraması `app_meta_keys_guard_test.dart`ta.
///
/// Kaçaklar (LifeOS Yönetim, bağımsız ikinci gözden geçirme, 2026-12-03):
///  1. koşullu yayma `if (x) ...{'k': v}` atlanıyordu;
///  2. çağrıdan önceki 30 karakterde `void ` varsa gerçek çağrı atlanıyordu
///     (`Future<void> f() => writeAppMeta({...})`);
///  3. aynı değişkende `x['a'] =` + `.addAll(...)` yazımında ikincisi kaçıyordu;
///  4. kutu tanıma yalnız `_metaBox.` ve `Hive.box<Map>('app_meta')`ydi:
///     `Hive.box('app_meta')` ve sabit adla açılış kaçıyordu.
/// Ek (tarayıcı sağlamlaştırılırken bulundu): tür argümanlı harita literali
/// (`x = <String, dynamic>{...}`) hiç görülmüyordu.
WriteScan app(String source) {
  final sources = {'lib/x.dart': source};
  return scanMapWriters(sources, ConstTable.from(sources));
}

WriteScan secure(Map<String, String> sources) => scanKeyWriters(
  sources,
  ConstTable.from(sources),
  writers: const {'writeSecureSetting', '_writeRaw'},
);

List<String> exits(String source, String box) {
  final sources = {'lib/x.dart': source};
  return boxExits(sources, ConstTable.from(sources), box);
}

void main() {
  group('kaçak 1: koşullu ögeler ve yayılımlar', () {
    test('if (x) ...{literal} yakalanır', () {
      final scan = app(r'''
class S {
  static Future<void> save(bool x) async {
    await HiveService.writeAppMeta({'a': 1, if (x) ...{'leak1': 2}});
  }
}
''');
      expect(scan.found.keys, containsAll(['a', 'leak1']));
      expect(scan.unresolved, isEmpty);
    });

    test('if (x) \'k\': v / else \'k2\': v ögeleri yakalanır', () {
      final scan = app(r'''
Future<void> save(bool x) async {
  await writeAppMeta({'a': 1, if (x) 'leak2': 2 else 'leak3': 3});
}
''');
      expect(scan.found.keys, containsAll(['a', 'leak2', 'leak3']));
    });

    test('...(x ? {literal} : {literal}) ve ...?x ? {…} : {…} yakalanır', () {
      final scan = app(r'''
Future<void> save(bool x) async {
  await writeAppMeta({
    ...(x ? {'leak4': 1} : <String, dynamic>{'leak5': 2}),
  });
}
''');
      expect(scan.found.keys, containsAll(['leak4', 'leak5']));
    });

    test('literal olmayan yayılım (...f()) çözülemeyen sayılır', () {
      final scan = app(r'''
Future<void> save() async {
  await writeAppMeta({...build(), 'a': 1});
}
''');
      expect(scan.unresolved, isNotEmpty);
    });

    test('...meta (mevcut haritanın kopyası) yalnız AYNI işlevdeki yazımlardan '
        'anahtar türetir; başka işlevdeki aynı adlı değişken karışmaz', () {
      final scan = app(r'''
Future<void> a() async {
  final meta = readAppMeta() ?? {};
  meta['leak6'] = 1;
  await writeAppMeta({...meta, 'x': 1});
}
Future<void> b() async {
  final meta = <String, dynamic>{};
  meta['baskaIslev'] = 1;
  await writeAppMeta({...meta, 'y': 1});
}
''');
      expect(scan.found.keys, containsAll(['leak6', 'baskaIslev', 'x', 'y']));
      // a() yalnız kendi `meta`sını görür: 'baskaIslev' ona karışmamalı.
      final onlyA = app(r'''
Future<void> a() async {
  final meta = readAppMeta() ?? {};
  await writeAppMeta({...meta, 'x': 1});
}
Future<void> b() async {
  final meta = <String, dynamic>{};
  meta['baskaIslev'] = 1;
}
''');
      expect(onlyA.found.keys, ['x']);
    });

    test('...readAppMeta() kopyadır: yeni anahtar getirmez, çözülemeyen de '
        'sayılmaz', () {
      final scan = app(r'''
Future<void> save() async {
  await HiveService.writeAppMeta({...HiveService.readAppMeta(), 'a': 1});
}
''');
      expect(scan.found.keys, ['a']);
      expect(scan.unresolved, isEmpty);
    });

    test('for (final k in SABİT_KÜME) k: … kümenin elemanlarına açılır', () {
      final scan = app(r'''
class S {
  static const Set<String> _survive = {'a1', 'a2'};
  static Future<void> wipe(Map<String, dynamic> meta) async {
    final kept = <String, dynamic>{
      for (final key in _survive)
        if (meta.containsKey(key)) key: meta[key],
      if (meta.isNotEmpty) 'scopes': meta,
    };
    await writeAppMeta(kept);
  }
}
''');
      expect(scan.found.keys, containsAll(['a1', 'a2', 'scopes']));
      expect(scan.unresolved, isEmpty);
    });
  });

  group('kaçak 2: çağrıdan önceki 30 karakterde "void "', () {
    test('satır içi çağrı (Future<void> f() => writeAppMeta({...})) '
        'yakalanır; gerçek bildirim atlanır', () {
      final scan = app(r'''
class S {
  static Future<void> writeAppMeta(Map<String, dynamic> data) async {
    await _box.put('meta', data);
  }

  Future<void> save() => writeAppMeta({'leak7': 1});
  void other() { writeAppMeta({'leak8': 2}); }
}
''');
      expect(scan.found.keys, ['leak7', 'leak8']);
      expect(scan.unresolved, isEmpty);
    });
  });

  group('kaçak 3: aynı değişkende x[\'a\'] = + addAll', () {
    test('ikisi de yakalanır', () {
      final scan = app(r'''
Future<void> f() async {
  final x = <String, dynamic>{};
  x['leak9'] = 1;
  x.addAll({'leak10': 2});
  await writeAppMeta(x);
}
''');
      expect(scan.found.keys, containsAll(['leak9', 'leak10']));
      expect(scan.unresolved, isEmpty);
    });

    test('literal olmayan addAll çözülemeyen sayılır; putIfAbsent/update '
        'anahtarı yakalanır', () {
      final nonLiteral = app(r'''
Future<void> f(Map<String, dynamic> other) async {
  final x = <String, dynamic>{};
  x.addAll(other);
  await writeAppMeta(x);
}
''');
      expect(nonLiteral.unresolved, isNotEmpty);
      final puts = app(r'''
Future<void> f() async {
  final x = <String, dynamic>{};
  x.putIfAbsent('leak11', () => 1);
  x.update('leak12', (v) => 2);
  await writeAppMeta(x);
}
''');
      expect(puts.found.keys, containsAll(['leak11', 'leak12']));
    });

    test('tür argümanlı literal (x = <String, dynamic>{...}) yakalanır', () {
      final scan = app(r'''
Future<void> f() async {
  final kept = <String, dynamic>{'leak13': 1};
  await writeAppMeta(kept);
}
''');
      expect(scan.found.keys, ['leak13']);
    });
  });

  group('yorumlar', () {
    test('yorumdaki çağrı yazım sayılmaz; yorumdaki kesme işareti taramayı '
        'bozmaz', () {
      final scan = app(r'''
// writeAppMeta({'ghost': 1});
Future<void> f() async {
  // don't break: it's a comment with an apostrophe
  await writeAppMeta({'real': 1});
}
''');
      expect(scan.found.keys, ['real']);
    });
  });

  group('kaçak 4: kutu tanıma', () {
    test('Hive.box(\'app_meta\') doğrudan (genel türsüz) ve zincirle', () {
      expect(
        exits(r'''
Future<void> f() async {
  await Hive.box('app_meta').put('meta', {});
}
''', 'app_meta'),
        ['lib/x.dart:Hive.box(app_meta)', 'lib/x.dart:put'],
      );
    });

    test('Hive.box<Map>(\'app_meta\') ve takma ad üstünden yazma', () {
      expect(
        exits(r'''
class S {
  static Box<Map> get _b => Hive.box<Map>('app_meta');
  static Future<void> w() async { await _b.put('meta', {}); await _b.delete('x'); }
}
''', 'app_meta'),
        [
          'lib/x.dart:Hive.box(app_meta)',
          'lib/x.dart:delete',
          'lib/x.dart:put',
        ],
      );
    });

    test('SABİT adla açılış (const _n = \'app_meta\') yakalanır', () {
      expect(
        exits(r'''
class S {
  static const String _n = 'app_meta';
  static Future<void> w() async {
    final b = await Hive.openBox<Map>(_n);
    await b.putAll({});
    await b.clear();
  }
}
''', 'app_meta'),
        [
          'lib/x.dart:Hive.openBox(app_meta)',
          'lib/x.dart:clear',
          'lib/x.dart:putAll',
        ],
      );
    });

    test('başka kutu adı çıkış sayılmaz; secure_settings için de çalışır', () {
      expect(
        exits(r'''
Future<void> f() async {
  await Hive.box('baska').put('k', 1);
}
''', 'app_meta'),
        isEmpty,
      );
      expect(
        exits(r'''
class S {
  static const String _n = 'secure_settings';
  static Box<dynamic> get _s => Hive.box<dynamic>(_n);
  static Future<void> w() async { await _s.put('k', 1); }
}
''', 'secure_settings'),
        ['lib/x.dart:Hive.box(secure_settings)', 'lib/x.dart:put'],
      );
    });
  });

  group('secure_settings anahtar yazıcıları', () {
    test('literal ve const anahtar yakalanır; null değer (silme) yazım '
        'sayılmaz; _writeRaw da yazıcıdır', () {
      final scan = secure({
        'lib/a.dart': r'''
const String _k = 'ayar.bir';
Future<void> f() async {
  await HiveService.writeSecureSetting(_k, 1);
  await HiveService.writeSecureSetting('ayar.iki', true);
  await HiveService.writeSecureSetting('silinen', null);
  await _writeRaw('ayar.uc', 3);
}
''',
      });
      expect(
        scan.found.keys,
        unorderedEquals(['ayar.bir', 'ayar.iki', 'ayar.uc']),
      );
      expect(scan.unresolved, isEmpty);
      expect(scan.noNewKeys, isEmpty);
    });

    test('değişkenle verilen anahtar dolaylıdır (incelenmeli); başka '
        'dosyadaki aynı adlı sabit YANLIŞ çözülmez', () {
      final scan = secure({
        'lib/a.dart': r'''
Future<void> f(String key, Object? v) async {
  await HiveService.writeSecureSetting(key, v);
}
''',
        'lib/b.dart': r'''
class AppLock { static const String key = 'app_lock.enabled'; }
''',
      });
      expect(scan.noNewKeys, ['lib/a.dart::writeSecureSetting(key)']);
      expect(
        scan.found,
        isEmpty,
        reason: 'app_lock.enabled bu çağrıya karışmaz',
      );
    });

    test('satır içi çağrı (Future<void> f() => writeSecureSetting(...)) '
        'yakalanır, bildirim atlanır', () {
      final scan = secure({
        'lib/a.dart': r'''
class H {
  static Future<void> writeSecureSetting(String key, Object? value) async {}
  void g() => writeSecureSetting('leak', 1);
  Future<void> h() => writeSecureSetting('leak2', 1);
}
''',
      });
      expect(scan.found.keys, unorderedEquals(['leak', 'leak2']));
      expect(scan.noNewKeys, isEmpty);
    });
  });

  // LIFE-230 birleşmesi: main'e özgü kapsam yazıcıları anahtarı BAŞKA dosyadaki
  // `const` ile verir ve değeri tipli literaldir (`<String, int>{}`).
  group('başka dosyadaki sabit ve tipli literal ögesi', () {
    WriteScan appMulti(Map<String, String> sources) =>
        scanMapWriters(sources, ConstTable.from(sources));

    const consts = r'''
const String kHeldKey = 'syncHeld';
''';

    test('içe alınan dosyadaki const anahtar çözülür', () {
      final scan = appMulti({
        'lib/core/guard.dart': consts,
        'lib/core/svc.dart': r'''
import 'package:lifeos/core/guard.dart';
Future<void> f() async {
  await HiveService.updateScopedMeta({kHeldKey: 1});
}
''',
      });
      expect(scan.foundScoped.keys, ['syncHeld']);
      expect(scan.unresolved, isEmpty);
    });

    test('göreli içe alma da çözülür', () {
      final scan = appMulti({
        'lib/core/guard.dart': consts,
        'lib/core/svc.dart': r'''
import 'guard.dart';
Future<void> f() async {
  await HiveService.updateScopedMeta({kHeldKey: 1});
}
''',
      });
      expect(scan.foundScoped.keys, ['syncHeld']);
    });

    test('İÇE ALINMAYAN dosyadaki aynı adlı const çözülmez (yanlış çözülme '
        'yok): çözülemeyen sayılır', () {
      final scan = appMulti({
        'lib/core/guard.dart': consts,
        'lib/core/svc.dart': r'''
Future<void> f() async {
  await HiveService.updateScopedMeta({kHeldKey: 1});
}
''',
      });
      expect(scan.foundScoped, isEmpty);
      expect(scan.unresolved, isNotEmpty);
    });

    // LIFE-247: `for (final k in KÜME) k: …` kümesi başka sınıfın const kümesini
    // yayabilir (`...Sınıf.ad`, iç içe de).
    const claim = r'''
import 'package:lifeos/core/storage/flags.dart';
class Claim {
  static const String metaKey = 'claimKey';
  static const Set<String> installKeys = {...Flags.flagKeys, metaKey};
}
''';
    const flags = r'''
class Flags {
  static const String flagKey = 'flagA';
  static const Set<String> flagKeys = {flagKey, 'flagB'};
}
''';
    String svc(String imports) =>
        '''
$imports
class S {
  static const Set<String> _kept = {'plain', ...Claim.installKeys};
  static Future<void> f() async {
    final kept = <String, dynamic>{for (final key in _kept) key: 1};
    await writeAppMeta(kept);
  }
}
''';

    test('içe alınan sınıfın const küme yayılımı (iç içe dahil) çözülür', () {
      final scan = appMulti({
        'lib/core/storage/flags.dart': flags,
        'lib/core/storage/claim.dart': claim,
        'lib/core/svc.dart': svc(
          "import 'package:lifeos/core/storage/claim.dart';",
        ),
      });
      expect(scan.unresolved, isEmpty);
      expect(
        scan.found.keys,
        unorderedEquals(['plain', 'claimKey', 'flagA', 'flagB']),
      );
    });

    test('İÇE ALINMAYAN dosyadaki aynı ad çözülmez (unresolved)', () {
      final scan = appMulti({
        'lib/core/storage/flags.dart': flags,
        'lib/core/storage/claim.dart': claim,
        'lib/core/svc.dart': svc(''),
      });
      expect(scan.unresolved, isNotEmpty);
      expect(scan.found.keys, isNot(contains('claimKey')));
    });

    test('aynı Sınıf.ad iki içe alınan dosyada tanımlıysa çözülmez '
        '(birini seçmez)', () {
      final scan = appMulti({
        'lib/core/storage/flags.dart': flags,
        'lib/core/storage/claim.dart': claim,
        'lib/core/storage/claim2.dart': claim.replaceFirst(
          "'claimKey'",
          "'baskaKey'",
        ),
        'lib/core/svc.dart': svc(
          "import 'package:lifeos/core/storage/claim.dart';\n"
          "import 'package:lifeos/core/storage/claim2.dart';",
        ),
      });
      expect(scan.unresolved, isNotEmpty);
      expect(scan.found.keys, isNot(contains('baskaKey')));
    });

    test('sınıfsız, literal olmayan ögeli ya da const olmayan küme yayılımı '
        'çözülmez', () {
      String withKept(String kept, String extra) =>
          '''
import 'package:lifeos/core/storage/claim.dart';
$extra
class S {
  static const Set<String> _kept = {$kept};
  static Future<void> f() async {
    final kept = <String, dynamic>{for (final key in _kept) key: 1};
    await writeAppMeta(kept);
  }
}
''';
      for (final c in [
        // Sınıfsız ad.
        (kept: '...installKeys', extra: ''),
        // Literal olmayan öge (çağrı).
        (
          kept: '...Other.keys',
          extra: 'class Other { static const Set<String> keys = {f()}; }',
        ),
        // const olmayan küme.
        (
          kept: '...Other.keys',
          extra: "class Other { static final Set<String> keys = {'x'}; }",
        ),
      ]) {
        final scan = appMulti({
          'lib/core/storage/flags.dart': flags,
          'lib/core/storage/claim.dart': claim,
          'lib/core/svc.dart': withKept(c.kept, c.extra),
        });
        expect(scan.unresolved, isNotEmpty, reason: c.kept + c.extra);
      }
    });

    test('iç içe yayılımın halkası içe alınmamışsa çözülemez', () {
      final scan = appMulti({
        'lib/core/storage/flags.dart': flags,
        'lib/core/storage/claim.dart': claim.replaceFirst(
          "import 'package:lifeos/core/storage/flags.dart';",
          '',
        ),
        'lib/core/svc.dart': svc(
          "import 'package:lifeos/core/storage/claim.dart';",
        ),
      });
      expect(scan.unresolved, isNotEmpty);
    });

    test('tipli literal değer (<String, int>{}) ögeyi bölmez; anahtar '
        'yakalanır, çözülemeyen kalmaz', () {
      final scan = app(r'''
const String kHeld = 'syncHeld';
Future<void> f() async {
  await HiveService.updateScopedMeta({
    kHeld: <String, int>{},
    'other': Map<String, List<int>>.from({}),
  });
}
''');
      expect(scan.foundScoped.keys, unorderedEquals(['syncHeld', 'other']));
      expect(scan.unresolved, isEmpty);
    });

    test('karşılaştırma (a < b) tip argümanı sayılmaz: sonraki anahtar '
        'yine görülür', () {
      final scan = app(r'''
Future<void> f(int a, int b) async {
  await HiveService.updateScopedMeta({'x': a < b, 'leak': 1});
}
''');
      expect(scan.foundScoped.keys, unorderedEquals(['x', 'leak']));
    });
  });
}
