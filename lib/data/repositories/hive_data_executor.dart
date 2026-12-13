/// LIFE-099c2a — tek yazma kapısının Hive veri yürütücüsü (`StoreKind.hive`).
///
/// Hedef adresleme: `target = '<kutuAdı>/<anahtar>'`; ilk `/` kutuyu anahtardan
/// ayırır (anahtar `/` içerebilir, kutu adı içeremez). Her iki parça boş
/// olamaz; biçim bozuksa [FormatException] atılır (yazım olmaz).
///
/// Değer saklama: yük `jsonEncode` ile düz `String` olarak yazılır
/// (`Box<String>`). Böylece Hive'ın tür/adaptör denetimine takılmadan
/// `Map<String, Object?>` yükü bire bir gidip gelir; okuma `jsonDecode`dur.
///
/// Kapsam: yalnız `StoreKind.hive` veri yöntemleri. Diğer depolar [others]
/// yürütücüsüne yönlenir (yoksa [UnsupportedError]); günlük/adım yöntemleri
/// BU sınıfın işi değildir ([UnsupportedError]) — günlük
/// `DriftJournalExecutor`dadır, bu sınıf onun `data` bileşenidir.
///
/// Kutu açıcı ZORUNLU ve enjekte edilir; varsayılan YOKTUR. Üretimde
/// `EncryptedBoxOpener.open<String>` verilmelidir: şifreli kutuyu cipher'sız
/// açmak Hive CE'de içeriği sessizce siler. Hive'ın `init` çağrısı
/// çağıranındır. `read`, kutu diskte yoksa açıcıyı ÇAĞIRMAZ (boş dosya
/// yaratılmaz; null döner). Bu dilimde uygulamaya BAĞLI DEĞİLDİR.
library;

import 'dart:convert';

import 'package:hive_ce/hive.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

typedef HiveBoxOpener = Future<Box<String>> Function(String boxName);
typedef HiveBoxExists = Future<bool> Function(String boxName);

class HiveDataExecutor implements StoreExecutor {
  HiveDataExecutor({
    required this.openBox,
    HiveBoxExists? boxExists,
    this.others,
  }) : _boxExists =
           boxExists ??
           ((n) async => Hive.isBoxOpen(n) || await Hive.boxExists(n));

  final HiveBoxOpener openBox;
  final HiveBoxExists _boxExists;

  /// `hive` dışındaki depoların yürütücüsü (ör. drift/brain veri bileşeni).
  final StoreExecutor? others;

  static bool _ascii(String s) =>
      s.codeUnits.every((c) => c >= 0x20 && c < 0x7f);

  /// Kutu adı biçimi: Hive diskte adı küçük harfe çevirir; büyük harfli ya da
  /// başka karakterli ad aynı dosyaya takma ad olur ve envanter taramasının
  /// (test/core/storage/hive_box_exit_inventory_test.dart) ad biçimiyle
  /// ([a-z0-9_]) uyuşmaz. Bu yüzden yalnız küçük harf, rakam ve `_`.
  static final RegExp _boxName = RegExp(r'^[a-z0-9_]+$');

  /// `'kutu/anahtar'` → (kutu, anahtar). Kutu adı `[a-z0-9_]+`, anahtar
  /// ASCII ve en çok 255 karakter (Hive sınırı). Biçim bozuksa
  /// FormatException.
  static (String box, String key) parseTarget(String target) {
    final i = target.indexOf('/');
    if (i <= 0 || i == target.length - 1) {
      throw FormatException('hive hedefi "kutu/anahtar" olmalı: $target');
    }
    final box = target.substring(0, i);
    final key = target.substring(i + 1);
    if (!_boxName.hasMatch(box)) {
      throw const FormatException('hive kutu adı [a-z0-9_]+ olmalı');
    }
    if (!_ascii(key) || key.length > 255) {
      throw const FormatException('hive hedefi ASCII ve anahtar <=255 olmalı');
    }
    return (box, key);
  }

  Future<Box<String>> _box(String name) => openBox(name);

  StoreExecutor _other(StoreKind store) =>
      others ?? (throw UnsupportedError('yürütücü yok: ${store.name}'));

  @override
  Future<Map<String, Object?>?> read(StoreKind store, String target) async {
    if (store != StoreKind.hive) return _other(store).read(store, target);
    final (boxName, key) = parseTarget(target);
    if (!await _boxExists(boxName)) return null;
    final raw = (await _box(boxName)).get(key);
    if (raw == null) return null;
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw const FormatException('hive değeri nesne değil');
    }
    return Map<String, Object?>.from(decoded);
  }

  @override
  Future<void> write(
    StoreKind store,
    String target,
    Map<String, Object?> payload,
  ) async {
    if (store != StoreKind.hive) {
      return _other(store).write(store, target, payload);
    }
    final (boxName, key) = parseTarget(target);
    await (await _box(boxName)).put(key, jsonEncode(payload));
  }

  @override
  Future<void> delete(StoreKind store, String target) async {
    if (store != StoreKind.hive) return _other(store).delete(store, target);
    final (boxName, key) = parseTarget(target);
    await (await _box(boxName)).delete(key);
  }

  static UnsupportedError _noJournal() =>
      UnsupportedError('günlük yöntemi DriftJournalExecutor\'dadır');

  @override
  Future<void> putJournal(JournalEntry entry) => throw _noJournal();
  @override
  Future<JournalEntry?> getJournal(String journalId) => throw _noJournal();
  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus status) =>
      throw _noJournal();
  @override
  Future<bool> isStepDone(String idempotencyKey, int stepNo) =>
      throw _noJournal();
  @override
  Future<void> markStepDone(String idempotencyKey, int stepNo) =>
      throw _noJournal();
}
