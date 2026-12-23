import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
// ignore: depend_on_referenced_packages
import 'package:sqlite3/sqlite3.dart';

import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';

import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';

/// LifeOS v2 "beyin" için ŞİFRELİ [BrainDatabase] açıcısı.
///
/// Beyin kişisel veridir (hücre/kenar grafiği + embedding vektörleri) → düz
/// Drift KULLANILMAZ. Bu factory, ana [AppDatabase] ile **AYNI** sqlite3mc
/// (SQLite3MultipleCiphers) şifreleme desenini ve **AYNI** anahtarı
/// ([EncryptionKeyManager.getOrGenerateKey]) yeniden kullanır:
///
///   * `PRAGMA cipher = 'sqlcipher'` + `PRAGMA legacy = 4` (key'den ÖNCE),
///   * `PRAGMA key = '<escaped>'`,
///   * WAL + `foreign_keys = ON`.
///
/// Ana DB'den FARKLI olarak: beyin DB'si YENİ bir dosyadır (`brain.sqlite`),
/// bu yüzden düz-metin→şifreli göç GEREKMEZ — sadece cipher+key yeterli.
/// (Ana DB'deki [EncryptedDbMigrator] tarihsel plaintext dosyaları taşır;
/// burada öyle bir miras yok.)
///
/// GÜVENLİK/SAĞLAMLIK: Şifreli açılış herhangi bir nedenle başarısız olursa
/// (keychain erişimi yok, dosya bozuk, native hata) uygulamanın AÇILMASINI
/// engellememek için bellek-içi (in-memory) bir [BrainDatabase]'e zarifçe
/// düşülür. Böylece brain o oturum için kalıcı OLMAZ ama uygulama yine çalışır
/// (additif + güvenli entegrasyon ilkesi).
///
/// v2 L-027 — düşüşün SESSİZ olmaması için sonuç [BrainStorageMode] ile
/// birlikte döner; arayüz "şifreli" iddiasını yalnız [BrainStorageMode.encrypted]
/// iken kurar, aksi halde kullanıcıyı açıkça uyarır.
Future<BrainOpenResult> openEncryptedBrainDatabase() async {
  try {
    // L2-013: bu açıcı main()'de, yarım kalmış sıfırlama sürdürülmeden ÖNCE
    // çalışır. O sırada veri tabanı dosyaları gitmiş, eski Hive dosyaları
    // kalmış olabilir: yeni anahtar yazılmaz. Sıfırlama bitince depo yeniden
    // açılır (`reopenAll`).
    if (await SecureWipeService.isResetPending() == true) {
      throw StateError('reset pending');
    }
    final executor = await _openEncryptedExecutor();
    final db = BrainDatabase(executor);
    // Lazy open: bağlantıyı şimdi gerçekten aç ki şifreleme/PRAGMA hataları
    // BURADA (try/catch içinde) yakalansın, ileride sessizce patlamasın.
    await db.customSelect('SELECT 1').getSingle();
    return BrainOpenResult(db, BrainStorageMode.encrypted);
  } catch (e, s) {
    if (kDebugMode) {
      debugPrint(
        '[Brain DB] Encrypted open failed → in-memory fallback. '
        'Error: $e',
      );
      debugPrint(s.toString());
    }
    // Zarif düşüş: bellek-içi beyin (kalıcı değil, ama uygulama açılır).
    // Durum ÇAĞIRANA taşınır — kullanıcı bunu ekranda görecek.
    return BrainOpenResult(
      BrainDatabase(NativeDatabase.memory()),
      BrainStorageMode.inMemoryFallback,
    );
  }
}

/// Şifreli `brain.sqlite` için [QueryExecutor]. Ana [createAppDatabase] ile
/// aynı sqlite3mc kurulum bloğunu kullanır; sadece dosya adı ve göç-yokluğu
/// farklıdır.
Future<QueryExecutor> _openEncryptedExecutor() async {
  final dbFolder = await getApplicationDocumentsDirectory();
  final encryptedFile = File(p.join(dbFolder.path, 'brain.sqlite'));

  // Ana DB ile AYNI anahtar (secure storage; macOS dev'de deterministik
  // fallback). Anahtar üretimi/saklama tek elden EncryptionKeyManager'da.
  //
  // LIFE-142: bu açıcı main()'de, BootScreen'den ÖNCE çalışır; anahtarı ilk
  // üreten çoğu zaman O'dur. Ana ya da beyin şifreli dosyası diskte doluyken
  // anahtar HİÇ yoksa (telefon değişimi) yeni anahtar üretilmez; istisna
  // aşağıdaki zarif düşüşe (in-memory) gider, anahtar yazılmaz.
  final key = await EncryptionKeyManager.getOrGenerateKey(
    encryptedDataPresent: [
      encryptedFile,
      File(p.join(dbFolder.path, 'lifeos_encrypted.sqlite')),
    ].any((f) => f.existsSync() && f.lengthSync() > 0),
  );

  // SQLite temp dizini (ana factory ile aynı; idempotent atama).
  final cachebase = (await getTemporaryDirectory()).path;
  sqlite3.tempDirectory = cachebase;

  return NativeDatabase.createInBackground(
    encryptedFile,
    setup: (db) {
      // sqlite3mc — scheme + v4 KDF/page layout key'den ÖNCE seçilir (ana
      // factory ile birebir aynı; plain SQLite build'inde no-op).
      db.execute("PRAGMA cipher = 'sqlcipher'");
      db.execute('PRAGMA legacy = 4');

      // Şifreleme anahtarı (PRAGMA injection'a karşı escape'li).
      db.execute("PRAGMA key = '${escapeSqlCipherKey(key)}'");

      if (kDebugMode) {
        final rows = db.select('PRAGMA cipher').rows;
        final scheme = (rows.isNotEmpty && rows.first.isNotEmpty)
            ? rows.first.first?.toString()
            : null;
        if (scheme != null && scheme.isNotEmpty) {
          debugPrint('[Brain DB] SQLCipher (sqlite3mc) active: $scheme');
        } else {
          debugPrint('[Brain DB] WARNING: SQLCipher NOT active!');
        }
      }

      db.execute('PRAGMA journal_mode = WAL');
      db.execute('PRAGMA foreign_keys = ON');
    },
  );
}
