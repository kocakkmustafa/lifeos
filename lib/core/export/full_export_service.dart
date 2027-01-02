import 'dart:async';
import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:hive_ce/hive.dart';
import 'package:meta/meta.dart';

import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/money_entry_rows.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/core/export/export_value_codec.dart';
import 'package:lifeos/core/database/finance_rollback_point.dart';
import 'package:lifeos/core/export/export_finance_scope.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/owned_boxes.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/guest_legacy_rows.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/journal_store.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/storage/resync_backup_store.dart';
import 'package:lifeos/core/storage/today_focus_box.dart';

/// YENİ-59 dilim 1 · Okunabilir TAM dışa aktarım (çekirdek, ekran yok).
///
/// Tek ZIP: `manifest.json` · `README.txt` · `db/<tablo>.json` (Drift + Brain)
/// · `boxes/<kutu>.json` (kullanıcı Hive kutuları). Şifresizdir ve geri
/// yüklenemez: "okumak ve başka yere götürmek" içindir (geri yükleme taşıma
/// paketi / LIFE-109). Kapsam listesi YENİ-31 sözleşme testiyle aynı
/// kaynaktan doğrulanır (`backup_scope_contract_test.dart`).
///
/// Bellek: Drift tabloları [pageSize] satırlık sayfalarla okunur; bu yalnız
/// SORGU sonucunu sınırlar. Çıktı ise tümüyle RAM'dedir: her tablonun JSON
/// metni bir dizge olarak üretilir, tüm dosyalar `Archive` içinde tutulur ve
/// ZIP tek `Uint8List` olarak kodlanır (tepe bellek ~ JSON toplamı + ZIP).
/// Büyük veride gerçek bellek kullanımı ÖLÇÜLMEDİ; H1'de (gerçek cihaz)
/// ölçülecek, gerekirse dosyaya akıtan yazıma geçilir.
///
/// Hata yalıtımı: bir tablo/kutu açılamaz ya da okunamazsa dışa aktarım
/// çökmez; o tür ZIP'e girmez, manifestte `errors` altına tür adı + hata TİPİ
/// (mesaj/veri yok) yazılır ve `complete` false olur.
class FullExportService {
  FullExportService({
    required this.databases,
    required this.appVersion,
    this.pageSize = 500,
    this.readmeText,
    Future<Box<dynamic>?> Function(String name)? boxOpener,
    DateTime Function()? clock,
    ExportFinanceOwnerScope Function()? financeScope,
    this.brainCellIds,
  }) : _injectedOpener = boxOpener,
       _clock = clock ?? DateTime.now,
       _financeScope = financeScope ?? (() => const NoFinanceOwnerScope());

  static const int formatVersion = 1;

  /// Dökülecek veri tabanları: ad (manifestte `source`) → veri tabanı.
  /// Üretimde `{'app_database': appDb, 'brain_database': brainDb}`.
  final Map<String, GeneratedDatabase> databases;
  final String appVersion;
  final int pageSize;

  /// Kullanıcı dilinde README metni; verilmezse sabit EN+TR [readme].
  final String? readmeText;
  final Future<Box<dynamic>?> Function(String name)? _injectedOpener;
  final DateTime Function() _clock;

  /// YENI-78: ids of the brain cells the current owner may see. Brain rows
  /// (cells, edges, vectors) are exported only for those ids. Not given:
  /// the brain tables come out empty (fail closed). A callback returning
  /// null means "unfiltered" (tests only).
  final Future<Set<String>?> Function(GeneratedDatabase brain)? brainCellIds;

  /// Finans sahibi süzgeci; verilmezse sahip yok sayılır (finans boş çıkar).
  final ExportFinanceOwnerScope Function() _financeScope;

  /// Kutu başına koruma (a): aynı kutuyu dökmek isteyen iki dışa aktarım
  /// sıraya girer (ikinci açış yok). Süreç geneli.
  static final Map<String, Future<void>> _boxLocks = {};

  /// Bu örneğin düz (kayıtsız) açtığı, okuma sonunda kapatılacak kutular.
  final Map<String, Box<dynamic>> _plainOpenedByExport = {};

  /// Dökümü alınan kullanıcı Hive kutuları (sözleşme: `BoxClass.user` eksi
  /// [excludedBoxes]).
  static const List<String> userBoxes = [
    'lifeos',
    'lifeos_categories',
    'lifeos_category_entries',
    'lifeos_category_plans',
    'lifeos_tombstones',
    'lifeos_daily',
    'lifeos_lifestyle',
    'lifeos_events',
    'lifeos_snapshots',
    'app_meta',
    'onboarding_flags',
    'user_identity',
    'user_profile',
    'resync_backups',
    'today_focus',
    'app_meta_personal',
    'weekly_insights',
    'daily_log_entries',
    'daily_summaries',
    'health_daily_entries',
    'health_inventory',
    'health_v2_cache', // L2-018: records the person entered
    'health_baselines_rolling',
    'bloodwork_entries',
    'education_tasks',
    'education_daily_progress',
    'education_daily_completion',
    'education_plans',
    'education_routine_templates',
    'education_settings',
    'education_task_entities',
    'education_trackers',
    'finance_daily_entries',
    'finance_portfolio_assets',
    'finance_portfolio_snapshots',
    'finance_rules',
    'finance_prefs',
    'finance_bridge_journal',
    'lifecenter_entries',
    'lifecenter_alignment_snapshots',
    'life_habits',
    'life_habit_logs',
    'quarterly_plans',
    'nutrition_meal_entries',
    'nutrition_daily_goals',
    'streak_day_statuses',
    'streak_user_status',
    'vehicles_data',
    'ai_memory_facts',
    'ai_feedback',
    'brain_hidden_insights',
    'l3_capture_events',
  ];

  /// Kapsam dışı Hive kutuları ve gerekçeleri (manifeste yazılır).
  static const Map<String, String> excludedBoxes = {
    'secure_settings': 'secret: holds keys and credentials, never exported',
    'box_cipher_registry': 'system: encryption bookkeeping, no user data',
    'hive_encryption_migration': 'system: migration marker, no user data',
    'restore_intent_v1': 'system: restore bookkeeping, no user data',
    'app_health_logs': 'system: operational logs, not user data',
    'conflict_audits':
        'local only: versions of records that lost against another device; '
        'shown in the settings, gone 30 days after they were seen',
    'ai_summary_cache': 'cache: derived, regenerated by the app',
  };

  /// Kapsam dışı Drift tabloları (SQL adı) ve gerekçeleri.
  static const Map<String, String> excludedTables = {
    'vectors': 'derived: embedding vectors, regenerated from the notes',
    // LIFE-099b: yazım günlüğü YALNIZ YEREL (Dayanak §3); önceki değer
    // baytları içerir, dışa aktarıma ve eşitlemeye girmez.
    'write_journals': 'local only: write-ahead journal, never exported/synced',
    'write_journal_steps':
        'local only: write-ahead journal step marks, never exported/synced',
    'record_outbox':
        'local only: sync queue of the new record store; the records it '
        'names are exported from records',
    'legacy_copy_runs':
        'local only: progress of the copy of the old store (counts and '
        'digests); the holds it counts are exported from legacy_holds',
  };

  /// Zaten açıksa açık olanı döner (ikinci kez AÇMAZ). `boxExists` beklerken
  /// başka akış kutuyu açmış olabilir: açmadan hemen önce yeniden bakılır.
  /// Kendi açtığı düz (kayıtsız) kutuyu [_dumpBoxLocked] kapatır; şifreli
  /// açıcıyla açılan kutu açık kalır (bkz. [_dumpBoxLocked]).
  Future<Box<dynamic>?> _defaultBoxOpener(String name) async {
    // Hive CE `box<E>` tipi KATI eşler (`Box<Map>` açıkken `box<dynamic>`
    // HiveError verir): açık kutu da uygulamanın tipiyle alınır.
    // LIFE-252: çağıran [EncryptedBoxOpener.runExclusive] içindedir; göç bu
    // okumayla iç içe geçmez. Önceki dışa aktarımın bıraktığı düz örnek yine
    // düz okunur (göçe sokulmaz).
    if (Hive.isBoxOpen(name)) return _openTyped(name);
    if (!await Hive.boxExists(name)) return null;
    // SALT-OKUR: dışa aktarım hiçbir kutuyu göçe sokmaz, biçimini değiştirmez.
    // `EncryptedBoxOpener.open` defterde olmayan düz kutuyu şifreli göce sokar
    // (yazma) ve uygulamanın bilerek düz açtığı kutuyu (lifeos_daily, ...)
    // sonradan "Recovering corrupted box" silmesine açar.
    final regOpen = Hive.isBoxOpen(_registryBoxName);
    final reg = regOpen
        ? Hive.box<dynamic>(_registryBoxName)
        : await Hive.openBox<dynamic>(_registryBoxName, crashRecovery: false);
    // Defter KAPATILMAZ: açıcı aynı örneği paylaşır (kendi `_registry()`
    // açılışı da onu açık bırakır); kapatmak eşzamanlı göçün yazmasını keserdi.
    final state = reg.get(name.toLowerCase());
    // Defterde şifreli kayıtlı: uygulamanın kendi açıcısı, uygulamanın tipiyle.
    if (state == true) return await _openTyped(name);
    // Göç yarıda (copying/promoting): dokunma; hata olarak raporlanır.
    if (state != null) throw StateError('Box "$name" is mid-migration.');
    // Kayıtsız: uygulama onu düz açar; biz de düz, kurtarmasız, aynı tiple açarız.
    // LIFE-257: bu düz örneği biz açtık; [_dumpBoxLocked] okuma bitince aynı
    // kilit içinde kapatır (açık kalırsa doğrudan `Hive.box` okuyan/yazan kod
    // anahtar varken düz örneğe yazabilirdi).
    // Yukarıdaki await'lerde başka kod kutuyu açmış olabilir: açılışa ARALIKSIZ
    // (await'siz) giden son denetim; açıksa o örnek başkasınındır, kapatılmaz.
    await debugBeforePlainOpen?.call(name);
    if (Hive.isBoxOpen(name)) return _openTyped(name);
    final plain = await _openPlainTyped(name);
    _plainOpenedByExport[name] = plain;
    return plain;
  }

  /// Kayıtsız (düz) kutuyu [boxValueType] tipiyle, göçsüz ve kurtarmasız açar.
  static Future<Box<dynamic>> _openPlainTyped(String name) =>
      switch (boxValueType(name)) {
        'DailySummary' => HiveService.openDailySummariesPlainTyped(),
        'String' => _plain<String>(name),
        'dynamic' => _plain<dynamic>(name),
        _ => _plain<Map>(name),
      };

  static Future<Box<E>> _plain<E>(String name) =>
      Hive.openBox<E>(name, crashRecovery: false);

  static Future<Box<E>> _encrypted<E>(String name) =>
      EncryptedBoxOpener.open<E>(name);

  /// Uygulamanın bir kutuyu açtığı değer tipi. Dışa aktarım açık bıraktığı
  /// kutuyu aynı tiple açmalıdır: sonraki `Hive.box<Map>(ad)` ya da
  /// `EncryptedBoxOpener.open<Map>(ad)` farklı tipte HiveError verir.
  /// Varsayılan `Map`; istisnalar uygulamadaki açılışlarla eşleşir
  /// (`HiveService._openAllBoxes`, `Hive.box(ad)`/`open(ad)` tipsiz çağrılar).
  @visibleForTesting
  static String boxValueType(String name) => switch (name) {
    'daily_summaries' => 'DailySummary',
    'lifeos_events' || 'lifeos_snapshots' => 'String',
    // `LegacyPlainMigration` opens its marker as strings: as a `Map` box it
    // could not be read and held up every copy of the old store.
    'hive_encryption_migration' => 'String',
    'lifeos' ||
    'health_baselines_rolling' ||
    'finance_prefs' ||
    'ai_feedback' ||
    'brain_hidden_insights' ||
    'l3_capture_events' ||
    'user_profile' ||
    'resync_backups' ||
    'today_focus' ||
    'app_meta_personal' => 'dynamic',
    _ => 'Map',
  };

  /// Kutuyu [boxValueType] tipiyle, yalnız şifreli açıcı yoluyla açar.
  static Future<Box<dynamic>> _openTyped(String name) => switch (name) {
    'daily_summaries' => HiveService.openDailySummariesTyped(),
    'lifeos_events' || 'lifeos_snapshots' => _encrypted<String>(name),
    'lifeos' ||
    'health_baselines_rolling' ||
    'finance_prefs' ||
    'ai_feedback' ||
    'brain_hidden_insights' ||
    'l3_capture_events' ||
    'user_profile' ||
    'resync_backups' ||
    'today_focus' ||
    'app_meta_personal' => _encrypted<dynamic>(name),
    _ => _encrypted<Map>(name),
  };

  /// Test dikişi (LIFE-257): düz açılıştan hemen önceki son denetimin önünde.
  @visibleForTesting
  static Future<void> Function(String name)? debugBeforePlainOpen;

  /// Test dikişi (LIFE-257): kendi açtığı düz kutuyu kapatma işlemi.
  @visibleForTesting
  static Future<void> Function(Box<dynamic> box)? debugCloseOwned;

  /// Test dikişi (LIFE-252): kutu açıldıktan sonra, okumadan önce çağrılır.
  @visibleForTesting
  static Future<void> Function(String name)? debugAfterBoxOpened;

  Future<T> _withBoxLock<T>(String name, Future<T> Function() body) async {
    final previous = _boxLocks[name] ?? Future<void>.value();
    final done = Completer<void>();
    final tail = previous.then((_) => done.future);
    _boxLocks[name] = tail;
    await previous;
    try {
      return await body();
    } finally {
      done.complete();
      if (identical(_boxLocks[name], tail)) _boxLocks.remove(name);
    }
  }

  static const String _registryBoxName = 'box_cipher_registry';

  /// SQL adı → döküm; manifest ve test için tablo adları.
  List<({String source, String table})> plannedTables() => [
    for (final e in databases.entries)
      for (final t in e.value.allTables)
        if (!excludedTables.containsKey(t.actualTableName))
          (source: e.key, table: t.actualTableName),
  ];

  /// Tüm dökümü tek ZIP olarak üretir.
  Future<Uint8List> buildZip() async {
    final archive = Archive();
    final files = <Map<String, Object?>>[];

    void add(String path, String text) {
      final bytes = utf8.encode(text);
      archive.addFile(ArchiveFile(path, bytes.length, bytes));
    }

    final errors = <Map<String, Object?>>[];
    // Finans kayıtları yalnız o anki finans sahibinindir (KVKK/GDPR). Sahip
    // yoksa finans türleri boş çıkar; sahip değişirse dışa aktarım iptal olur.
    final scope = _financeScope();
    // LIFE-248: hesap kapsamı başta bir kez yakalanır (kutu açılışı beklerken
    // hesap değişirse sonraki kutular yeni hesaba göre süzülmesin).
    final accountScope = ScopeService.currentScope();
    final ownerRef = scope.ownerRef;

    Map<String, Object?> ownerNote(int excluded) => {
      'owner_filtered': true,
      'owner_excluded_rows': excluded,
      if (ownerRef == null) 'owner_reason': 'no_active_finance_owner',
    };

    for (final e in databases.entries) {
      for (final t in e.value.allTables) {
        final name = t.actualTableName;
        if (excludedTables.containsKey(name)) continue;
        // Sahip sütunu (`owner_ref`) taşıyan her ana veri tabanı tablosu
        // süzülür (7 finans tablosu + yakalama aday/taslakları); yeni sahipli
        // tablo kendiliğinden kapsanır.
        final scoped =
            e.key == 'app_database' &&
            (financeRollbackTables.contains(name) ||
                await _hasOwnerRef(e.value, name));
        // Rows of a person: their own condition, not the finance owner.
        final rowOwner = e.key == 'app_database' && OwnedRows.covers(name)
            ? OwnedRows.condition(name, accountScope)
            : null;
        try {
          final brainFiltered =
              e.key == 'brain_database' && _brainTables.contains(name);
          final ids = brainFiltered ? await brainCellIds?.call(e.value) : null;
          // Rows that follow the account are the account's also while no
          // finance owner is ready.
          final moved = await _movedRows(
            e.value,
            t,
            rowOwner == null
                ? ownerRef
                : FinanceOwnerRefs.forScope(accountScope),
          );
          if (moved != null) {
            // L2-229: the rows as their screens show them now; the old table
            // is not written any more.
            final codec = ExportValueCodec();
            add(
              'db/$name.json',
              jsonEncode([for (final r in moved) codec.encode(r)]),
            );
            files.add({
              'path': 'db/$name.json',
              'type': 'drift_table',
              'source': e.key,
              'rows': moved.length,
              'unserializable_values': codec.unserializable,
              'redacted_keys': codec.redacted,
              'read_from': 'records',
            });
            continue;
          }
          final dump = await dumpTable(
            e.value,
            name,
            ownerScoped: scoped,
            ownerRef: ownerRef,
            rowOwner: rowOwner,
            keep: !brainFiltered || (brainCellIds != null && ids == null)
                ? null
                : _brainKeep(name, ids ?? const <String>{}),
          );
          add('db/$name.json', dump.json);
          files.add({
            'path': 'db/$name.json',
            'type': 'drift_table',
            'source': e.key,
            'rows': dump.rows,
            'unserializable_values': dump.unserializable,
            'redacted_keys': dump.redacted,
            if (rowOwner != null)
              'owner_excluded_rows': dump.excluded
            else if (scoped)
              ...ownerNote(dump.excluded),
            if (brainFiltered && dump.excluded > 0)
              'owner_excluded_rows': dump.excluded,
          });
        } catch (err) {
          // Tablo ZIP'e girmez; yalnız hata TİPİ kaydedilir (mesaj/veri yok).
          errors.add({
            'name': name,
            'type': 'drift_table',
            'error_type': err.runtimeType.toString(),
          });
        }
      }
    }

    for (final name in userBoxes) {
      try {
        if (name == 'finance_daily_entries' && await _moneyMoved(ownerRef)) {
          // L2-229: the day's list reads the records now. They are in the
          // file of their table and of `records`, never a second time here.
          add('boxes/$name.json', '[]');
          files.add({
            'path': 'boxes/$name.json',
            'type': 'hive_box',
            'source': 'hive',
            'rows': 0,
            'read_from': 'records',
          });
          continue;
        }
        final scoped = _financeBoxes.contains(name);
        final dump = await _dumpBox(name, scoped ? scope : null, accountScope);
        add('boxes/$name.json', dump.json);
        files.add({
          'path': 'boxes/$name.json',
          'type': 'hive_box',
          'source': 'hive',
          'rows': dump.rows,
          'present_on_device': dump.present,
          'unserializable_values': dump.unserializable,
          'redacted_keys': dump.redacted,
          if (scoped) ...ownerNote(dump.excluded),
          // LIFE-245: hesap kapsamı süzgeci uygulanan kutularda başka
          // hesabın/misafirin/kapsamsız kaç kaydın dökülmediği.
          if (HiveService.allAccountScopedBoxNames.contains(name) ||
              _scopeKeyedBoxes.contains(name) ||
              name == 'lifeos')
            'scope_excluded_rows': dump.excluded,
        });
      } catch (err) {
        // Örn. defterde kayıtlı ama şifre yok (StateError): kutu atlanır.
        errors.add({
          'name': name,
          'type': 'hive_box',
          'error_type': err.runtimeType.toString(),
        });
      }
    }

    final manifest = <String, Object?>{
      'format': 'lifeos_readable_export',
      'format_version': formatVersion,
      'app_version': appVersion,
      'exported_at': _clock().toUtc().toIso8601String(),
      'encrypted': false,
      'restorable': false,
      'complete': errors.isEmpty,
      'errors': errors,
      'files': files,
      'out_of_scope': [
        for (final e in excludedTables.entries)
          {'name': e.key, 'type': 'drift_table', 'reason': e.value},
        for (final e in excludedBoxes.entries)
          {'name': e.key, 'type': 'hive_box', 'reason': e.value},
      ],
    };
    scope.check();
    if (ScopeService.currentScope() != accountScope) {
      throw const BackupOperationCancelled();
    }
    add('manifest.json', const JsonEncoder.withIndent('  ').convert(manifest));
    final body = readmeText ?? readme;
    add('README.txt', errors.isEmpty ? body : '$incompleteNote$body');

    return Uint8List.fromList(ZipEncoder().encode(archive));
  }

  /// Whether the money entries of [ownerRef] are records now.
  Future<bool> _moneyMoved(String? ownerRef) async {
    final db = databases['app_database'];
    return db is AppDatabase &&
        ownerRef != null &&
        await MoneyEntryRows.holdsIn(db, ownerRef);
  }

  /// The rows of [table] of an owner whose screens read them from the record
  /// store, or null: the table itself is what the screens show.
  static Future<List<Map<String, Object?>>?> _movedRows(
    GeneratedDatabase db,
    TableInfo<Table, Object?> table,
    String? ownerRef,
  ) async {
    if (db is! AppDatabase ||
        ownerRef == null ||
        SingleStoreFamily.ofTable(table.actualTableName) == null) {
      return null;
    }
    final records = SingleStoreRows(db, table);
    return await records.holds(ownerRef)
        ? [
            ...await records.rawRows(ownerRef),
            // What an import kept in the old store is the owner's too.
            ...await records.leftBehind(ownerRef),
          ]
        : null;
  }

  /// Tek Drift tablosunu sayfalı döker; sır adlı sütunlar süzülür
  /// (Hive ile aynı [ExportValueCodec] süzgeci). Test için açıktır.
  ///
  /// [ownerScoped] (finans tabloları): yalnız `owner_ref = [ownerRef]` satırları
  /// okunur; sahip yoksa ya da başka sahibin/sahipsiz arşivin satırıysa dışarıda
  /// kalır ve yalnız SAYISI (`excluded`) döner.
  @visibleForTesting
  Future<
    ({String json, int rows, int unserializable, int redacted, int excluded})
  >
  dumpTable(
    GeneratedDatabase db,
    String table, {
    bool ownerScoped = false,
    String? ownerRef,
    String? rowOwner,
    bool Function(Map<String, Object?> row)? keep,
  }) async {
    final codec = ExportValueCodec();
    final buf = StringBuffer('[');
    var rows = 0;
    var excluded = 0;
    var scanned = 0;
    if (ownerScoped || rowOwner != null) {
      final total = await db
          .customSelect('SELECT COUNT(*) AS n FROM "$table"')
          .getSingle();
      excluded = total.read<int>('n');
    }
    final byRef = ownerScoped && rowOwner == null;
    final noOwner = byRef && (ownerRef == null || ownerRef.isEmpty);
    while (!noOwner) {
      final page = await db
          .customSelect(
            byRef
                ? 'SELECT * FROM "$table" WHERE owner_ref = ? '
                      'ORDER BY rowid LIMIT ? OFFSET ?'
                : 'SELECT * FROM "$table" WHERE ${rowOwner ?? '1'} '
                      'ORDER BY rowid LIMIT ? OFFSET ?',
            variables: [
              if (byRef) Variable.withString(ownerRef!),
              Variable.withInt(pageSize),
              Variable.withInt(scanned),
            ],
          )
          .get();
      for (final r in page) {
        scanned++;
        if (keep != null && !keep(r.data)) continue;
        if (rows > 0 && buf.length > 1) buf.write(',');
        buf.write(jsonEncode(codec.encode(r.data)));
        rows++;
      }
      if (page.length < pageSize) break;
    }
    buf.write(']');
    return (
      json: buf.toString(),
      rows: rows,
      unserializable: codec.unserializable,
      redacted: codec.redacted,
      excluded: keep != null ? scanned - rows : excluded - rows,
    );
  }

  static const _brainTables = {'cells', 'edges', 'vectors'};

  /// Row predicate keeping only graph rows whose cells the owner may see.
  static bool Function(Map<String, Object?>) _brainKeep(
    String table,
    Set<String> ids,
  ) => switch (table) {
    'cells' => (r) => ids.contains(r['id']),
    'edges' =>
      (r) => ids.contains(r['from_cell_id']) && ids.contains(r['to_cell_id']),
    _ => (r) => ids.contains(r['cell_id']),
  };

  /// Finans Hive kutuları: satır kutularında sahip zarfı, anahtarlı kutularda
  /// sahip önekli anahtar aranır (finance_owner_purge ile aynı kurallar).
  static Future<bool> _hasOwnerRef(GeneratedDatabase db, String table) async {
    final cols = await db.customSelect('PRAGMA table_info("$table")').get();
    return cols.any((c) => c.read<String>('name') == 'owner_ref');
  }

  /// Anahtarı doğrudan hesap kapsamı olan kutular (`ScopeService.currentScope`).
  static const _scopeKeyedBoxes = {
    ResyncBackupStore.boxName,
    TodayFocusBox.boxName,
  };

  static const _financeBoxes = {
    'finance_daily_entries',
    'finance_portfolio_assets',
    'finance_rules',
    'finance_bridge_journal',
    'finance_portfolio_snapshots',
    'finance_prefs',
  };
  static const _financeKeyedBoxes = {
    'finance_portfolio_snapshots',
    'finance_prefs',
  };

  static bool _ownedBy(
    ExportFinanceOwnerScope scope,
    String box,
    Object? key,
    Object? value,
  ) => _financeKeyedBoxes.contains(box)
      ? scope.ownsKey(key)
      : scope.ownsRow(value);

  /// YENI-80a: an unscoped legacy memory fact (key == id) is exported only to
  /// the one scope the legacy rule gives it to.
  static bool _isOwnLegacyMemoryFact(
    String box,
    Object? key,
    Object? value,
    String accountScope,
  ) {
    if (box != 'ai_memory_facts' || value is! Map || value['id'] != key) {
      return false;
    }
    // One decision with the people cards (L2-083).
    return GuestLegacyRows.memoryOwnerOf(accountScope) == accountScope;
  }

  Future<
    ({
      String json,
      int rows,
      bool present,
      int unserializable,
      int redacted,
      int excluded,
    })
  >
  _dumpBox(String name, ExportFinanceOwnerScope? scope, String accountScope) =>
      _withBoxLock(
        name,
        () => EncryptedBoxOpener.runExclusive(name, () async {
          try {
            return await _dumpBoxLocked(name, scope, accountScope);
          } finally {
            await _closeOwnPlain(name);
          }
        }),
      );

  /// LIFE-257: yalnız kendi düz açtığımız kutu, aynı kilitte kapanır;
  /// önceden açık kutuya ve şifreli açıcıyla açılana dokunulmaz.
  Future<void> _closeOwnPlain(String name) async {
    final own = _plainOpenedByExport.remove(name);
    if (own != null && own.isOpen) {
      // Kapatma hatası dökümü ya da asıl hatayı ezmez; değer günlüğe
      // yazılmaz.
      try {
        await (debugCloseOwned ?? (b) => b.close())(own);
      } on Object {
        // yut: döküm okunmuştu
      }
    }
  }

  /// L2-045: one box read with the export's own read-only open, under the
  /// same locks: never a migration, a plain box it opened is closed again
  /// in the lock, a box the app opens encrypted is opened with the app's
  /// type and stays open. [read] gets null when the box is not on disk.
  /// A box in the middle of a migration throws (the caller reports it).
  Future<T> readBoxReadOnly<T>(
    String name,
    Future<T> Function(Box<dynamic>? box) read,
  ) => _withBoxLock(
    name,
    () => EncryptedBoxOpener.runExclusive(name, () async {
      try {
        return await read(await (_injectedOpener ?? _defaultBoxOpener)(name));
      } finally {
        await _closeOwnPlain(name);
      }
    }),
  );

  Future<
    ({
      String json,
      int rows,
      bool present,
      int unserializable,
      int redacted,
      int excluded,
    })
  >
  _dumpBoxLocked(
    String name,
    ExportFinanceOwnerScope? scope,
    String accountScope,
  ) async {
    // (a) Yalnız KENDİ düz (kayıtsız) açtığı kutuyu kapatır ([_dumpBox]).
    // Şifreli açıcıyla açılan kutu açık kalır: sahiplik güvenle bilinemez
    // (`EncryptedBoxOpener.open` başkasının bekleyen açılışına katılabilir;
    // kapatma aralığında başka akış aynı örneği alabilir). Zaten açıksa açık
    // olan okunur, kapatılmaz.
    final box = await (_injectedOpener ?? _defaultBoxOpener)(name);
    await debugAfterBoxOpened?.call(name);
    if (box == null) {
      return (
        json: '[]',
        rows: 0,
        present: false,
        unserializable: 0,
        redacted: 0,
        excluded: 0,
      );
    }
    final codec = ExportValueCodec();
    final items = <Object?>[];
    var excluded = 0;
    // L2-021: kullanıcının sildiği ama silmesi henüz bitmemiş kayıtlar.
    final erasing = CaptureEraseIntents.pendingEntryIds(accountScope);
    for (final key in box.keys) {
      if (erasing.contains(key) ||
          erasing.contains('$key'.split('$accountScope::').last)) {
        excluded++;
        continue;
      }
      if (scope != null && !_ownedBy(scope, name, key, box.get(key))) {
        excluded++;
        continue;
      }
      // Yeniden eşitleme yedeği ve bugün odak alanları: anahtar = hesap
      // kapsamı; yalnız geçerli hesabın kaydı dökülür (başka hesap/misafir
      // kaydı sızmaz).
      if (_scopeKeyedBoxes.contains(name) && key != accountScope) {
        excluded++;
        continue;
      }
      // LIFE-245: `<scope>::` anahtarlı hesap kapsamlı kutular (kategoriler,
      // kayıtlar, planlar, profil, seri...): yalnız geçerli hesabın kaydı;
      // kapsamsız, misafir ve başka hesap kaydı dökülmez.
      if (HiveService.allAccountScopedBoxNames.contains(name) &&
          !key.toString().startsWith('$accountScope::') &&
          !_isOwnLegacyMemoryFact(name, key, box.get(key), accountScope) &&
          !OwnedBoxes.isOwnBare(name, key, accountScope)) {
        excluded++;
        continue;
      }
      // LIFE-249: ana kutuda günlük anahtarı yalnız geçerli hesabın; başka
      // hesabın ve kapsamsız eski liste dökülmez.
      // L2-083: the same for the people cards; the bare 1.6.1 key only to
      // the owner of the old memory.
      if (name == 'lifeos' &&
          (!JournalStore.ownedBy(ScopeService.currentScope(), key) ||
              !PeopleCardKeys.ownedBy(accountScope, key))) {
        excluded++;
        continue;
      }
      // YENİ-61c: reddedilen türetilmiş içgörünün içeriksiz "reddedildi"
      // işareti kullanıcı verisi değil; dışa aktarıma girmez.
      if (name == 'ai_memory_facts') {
        final value = box.get(key);
        if (value is Map && value['rejectionMarker'] == true) {
          excluded++;
          continue;
        }
      }
      if (codec.isSensitiveKey(key)) {
        codec.redacted++;
        continue;
      }
      items.add({
        'key': codec.encode(key),
        'value': codec.encode(
          name == 'lifeos' && key == PeopleCardKeys.legacyKey
              // L2-083: a card already taken over is exported once.
              ? PeopleCardKeys.bareNotTakenOver(box, accountScope)
              : PersonalMetaBox.exportable(name, box.get(key), accountScope),
        ),
      });
    }
    return (
      json: jsonEncode(items),
      rows: items.length,
      present: true,
      unserializable: codec.unserializable,
      redacted: codec.redacted,
      excluded: excluded,
    );
  }

  static const String incompleteNote = '''
WARNING / UYARI: THIS EXPORT IS INCOMPLETE. Some data could not be read and is
missing; see "errors" in manifest.json. / BU DÖKÜM EKSİK: bazı veriler
okunamadı ve ZIP'te yok; manifest.json içindeki "errors" listesine bak.

''';

  static const String readme = '''
LifeOS - readable export of all your data
=========================================
This ZIP is a plain, UNENCRYPTED copy of your data, made so you can read it and
take it elsewhere. It contains health and finance information: store it
carefully.
- manifest.json lists every file, its row count and what was left out and why.
- db/<table>.json: one JSON array per database table.
- boxes/<box>.json: one JSON array of {"key", "value"} per app storage box.
- Secrets, keys, caches and system records are NOT included (see manifest).
- This file cannot be restored into the app. Use the encrypted transfer
  package for that.

LifeOS - tüm verilerinin okunabilir dökümü
==========================================
Bu ZIP, verilerinin ŞİFRESİZ düz bir kopyasıdır; okuyabilmen ve başka yere
götürebilmen içindir. Sağlık ve finans bilgisi içerir: dikkatle sakla.
- manifest.json her dosyayı, satır sayısını ve neyin neden dışarıda kaldığını
  listeler.
- db/<tablo>.json: her veri tabanı tablosu için bir JSON dizisi.
- boxes/<kutu>.json: her uygulama kutusu için {"key", "value"} dizisi.
- Sırlar, anahtarlar, önbellekler ve sistem kayıtları DAHİL DEĞİLDİR
  (manifeste bak).
- Bu dosya uygulamaya geri yüklenemez; bunun için şifreli taşıma paketini kullan.
''';
}
