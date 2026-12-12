import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

import 'package:lifeos/core/database/sqlcipher_key_escape.dart';

/// LIFE-142: şifreli veri tabanı dosyaları için taşıma yardımcıları.
///
/// Ana DB ve brain DB aynı sqlite3mc ayarıyla açılır (`cipher=sqlcipher`,
/// `legacy=4`, `PRAGMA key`). Burada yalnız kapalı (uygulamanın bağlantısı
/// kapatılmış) dosyalar üzerinde çalışılır.
class TransferDatabaseException implements Exception {
  const TransferDatabaseException(this.reason);
  final String reason;

  @override
  String toString() => 'TransferDatabaseException($reason)';
}

enum TransferDbState {
  /// Dosya yok.
  absent,

  /// Anahtarla açılamıyor / bozuk / şifresiz değil: ASLA silinmez, yana alınır.
  unreadable,

  /// Anahtarla açılıyor, bütün tablolar AÇILIP sayılabildi ve kullanıcı verisi
  /// yok: yana alınır. Tek istisna: ilk açılışın kendiliğinden yazdığı,
  /// tamamlanmamış varsayılan `onboarding_states` satırı
  /// (bkz. [TransferDatabase.classify], LIFE-226).
  readableEmpty,

  /// Anahtarla açılıyor ve kullanıcı verisi var: ASLA ezilmez.
  readableFull,
}

abstract final class TransferDatabase {
  static const String _sqliteMagic = 'SQLite format 3\u0000';

  static Database _open(File file, String key, {required bool readOnly}) {
    final db = sqlite3.open(
      file.path,
      mode: readOnly ? OpenMode.readOnly : OpenMode.readWrite,
    );
    try {
      db.execute("PRAGMA cipher = 'sqlcipher'");
      db.execute('PRAGMA legacy = 4');
      db.execute("PRAGMA key = '${escapeSqlCipherKey(key)}'");
      // Anahtarın doğruluğu ilk gerçek okumada anlaşılır.
      db.select('SELECT count(*) FROM sqlite_master');
      return db;
    } catch (_) {
      db.close();
      rethrow;
    }
  }

  static bool isPlaintextSqlite(File file) {
    final raf = file.openSync();
    try {
      final head = raf.readSync(16);
      return head.length == 16 && String.fromCharCodes(head) == _sqliteMagic;
    } finally {
      raf.closeSync();
    }
  }

  /// Şifreli, [key] ile açılan, bütünlüğü sağlam bir dosyanın `user_version`ı.
  /// Aksi halde [TransferDatabaseException].
  static int inspect(File file, String key) {
    try {
      if (!file.existsSync() || file.lengthSync() == 0) {
        throw const TransferDatabaseException('missing');
      }
      if (isPlaintextSqlite(file)) {
        throw const TransferDatabaseException('not encrypted');
      }
      final db = _open(file, key, readOnly: true);
      try {
        if (db.select('PRAGMA integrity_check').single.values.single != 'ok') {
          throw const TransferDatabaseException('integrity');
        }
        return db.select('PRAGMA user_version').single.values.single as int;
      } finally {
        db.close();
      }
    } on TransferDatabaseException {
      rethrow;
    } catch (e) {
      throw TransferDatabaseException('open: ${e.runtimeType}');
    }
  }

  /// Açılış kodunun (`DatabaseBootManager` Step 3 → `OnboardingRepository.
  /// normalize`) taze kurulumda kendiliğinden yazdığı varsayılan satırın tablosu.
  static const String onboardingTable = 'onboarding_states';

  /// Dosyayı sınıflandırır; HİÇBİR ŞEY değiştirmez (salt-okur açılış).
  /// [key] null ise (anahtar kayıtlı değil) mevcut dosya `unreadable` sayılır.
  ///
  /// LIFE-226: [pristineOnboardingIsEmpty] doğruysa (yalnız ana veri tabanı için)
  /// `onboarding_states` tablosundaki TAMAMLANMAMIŞ onboarding satırı kullanıcı
  /// verisi sayılmaz: `version_completed = 0`, `completed_at` boş, `exit_mode`
  /// 'none'/'finish_later' (izin listesi), tek satır ve `id = 1` (`last_step` ve diğer alanlara
  /// BAKILMAZ: "Yedeğim var" onboarding'in bir adımındadır). Başka HERHANGİ bir
  /// tabloda tek satır ya da tamamlanmış/beklenmedik onboarding satırı
  /// `readableFull`dur. "Boş" hükmü yalnız bütün tablolar açılıp sayılabildiğinde
  /// verilir; sayım sırasındaki her hata `readableFull` (ezilmez) demektir.
  static TransferDbState classify(
    File file,
    String? key, {
    bool pristineOnboardingIsEmpty = false,
    void Function(String name)? onFullBecause,
  }) {
    // "Dolu" hükmünü doğuran AD bildirilir (yalnız tablo/dosya adı; satır
    // DEĞERİ asla). Günlük, ret anında hangi tablonun yüzünden reddedildiğini
    // cihazda teşhis edilebilir kılar (LIFE-226 kararı (c)).
    final fileName = file.uri.pathSegments.last;
    void why(String reason) => onFullBecause?.call('sqlite:$fileName:$reason');
    if (!file.existsSync()) return TransferDbState.absent;
    if (file.lengthSync() == 0) return TransferDbState.readableEmpty;
    if (key == null || isPlaintextSqlite(file)) {
      return TransferDbState.unreadable;
    }
    // Salt-okur açılış WAL'lı dosyada -shm yazamayıp başarısız olabilir;
    // okunabilir dolu veriyi yanlışlıkla "okunamaz" saymamak için ikinci
    // deneme okuma-yazma kipinde (yine hiçbir satıra dokunulmaz).
    Database db;
    try {
      try {
        db = _open(file, key, readOnly: true);
      } catch (_) {
        db = _open(file, key, readOnly: false);
      }
    } catch (e) {
      // YALNIZ "anahtar yanlış / dosya veri tabanı değil / bozuk" okunamaz
      // sayılır. Kilit, G/Ç, izin gibi geçici hatalarda okunabilir dolu veri
      // olabilir: güvenli yön "dolu" (ezilmez).
      if (_isNotReadable(e)) return TransferDbState.unreadable;
      why('open-error');
      return TransferDbState.readableFull;
    }
    try {
      final tables = db
          .select(
            "SELECT name FROM sqlite_master WHERE type='table' "
            // `_` LIKE'ta jokerdir; `sqlite\_%` yalnız gerçek sistem tablolarını
            // dışlar (gözden geçiren KÜÇÜK-2): `sqliteXdata` gibi kullanıcı
            // tablosu sayım dışı kalmasın.
            r"AND name NOT LIKE 'sqlite\_%' ESCAPE '\'",
          )
          .map((r) => r['name'] as String)
          .toList();
      for (final table in tables) {
        if (pristineOnboardingIsEmpty && table == onboardingTable) {
          if (!_onboardingRowsArePristine(db)) {
            why('table:$onboardingTable:not-pristine');
            return TransferDbState.readableFull;
          }
          continue;
        }
        final quoted = table.replaceAll('"', '""');
        final rows = db.select('SELECT 1 FROM "$quoted" LIMIT 1');
        if (rows.isNotEmpty) {
          why('table:$table');
          return TransferDbState.readableFull;
        }
      }
      return TransferDbState.readableEmpty;
    } catch (_) {
      // Açıldı ama okunurken hata: anahtar doğru, veri var sayılır.
      why('read-error');
      return TransferDbState.readableFull;
    } finally {
      db.close();
    }
  }

  /// `onboarding_states` içeriği yalnız tamamlanmamış varsayılan satırdan mı
  /// oluşuyor? Sütun eksikliği, tür sapması ya da okuma hatası (istisna) DOLU
  /// sayılır: çağıranın `catch`i `readableFull` döndürür.
  static bool _onboardingRowsArePristine(Database db) {
    final rows = db.select(
      'SELECT id, version_completed, completed_at, exit_mode '
      'FROM $onboardingTable',
    );
    if (rows.length > 1) return false;
    for (final row in rows) {
      if (row['id'] != 1) return false;
      if (row['version_completed'] != 0) return false;
      if (row['completed_at'] != null) return false;
      // İZİN LİSTESİ (gözden geçiren KÜÇÜK-1): yalnız bilinen tamamlanmamış
      // değerler; bilinmeyen/metin olmayan değer DOLU sayılır.
      final exitMode = row['exit_mode'];
      if (exitMode is! String || !pristineExitModes.contains(exitMode)) {
        return false;
      }
    }
    return true;
  }

  /// Onboarding'in tamamlanmadığını gösteren `exit_mode` değerleri
  /// (`OnboardingExitMode.none` / `.finishLater`).
  static const Set<String> pristineExitModes = {'none', 'finish_later'};

  // SQLITE_NOTADB (26): yanlış anahtar ya da şifreli/başka dosya; SQLITE_CORRUPT (11).
  static bool _isNotReadable(Object e) =>
      e is SqliteException && (e.resultCode == 26 || e.resultCode == 11);

  /// WAL'ı ana dosyaya katar (`TRUNCATE`); `-wal` boş değilse iptal.
  /// Uygulamanın bağlantıları KAPALI olmalıdır.
  static void checkpoint(File file, String key) {
    try {
      final db = _open(file, key, readOnly: false);
      try {
        db.execute('PRAGMA wal_checkpoint(TRUNCATE)');
      } finally {
        db.close();
      }
    } catch (e) {
      throw TransferDatabaseException('checkpoint: ${e.runtimeType}');
    }
    final wal = File('${file.path}-wal');
    if (wal.existsSync() && wal.lengthSync() > 0) {
      throw const TransferDatabaseException('wal not empty');
    }
  }
}
