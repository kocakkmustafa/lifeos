import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';

/// YENİ-66c — yarım kalabilecek tek kayıt silmesinin KALICI niyeti.
///
/// İlk yıkıcı adımdan ÖNCE yazılıp diske basılır, silme bitince kaldırılır.
/// Süre aşımı, çökme ya da depo hatası niyeti yerinde bırakır; sonraki açılış
/// (ya da hesaba dönüş) işi tamamlar (`CaptureRecordEraser.recover`).
///
/// İÇERİK YOK: yalnız kayıt kimlikleri, tür, gün ve ilerleme. Tutar, not, ölçüm
/// değeri yazılmaz. Yer: zaten açık ve şifreli `secure_settings` kutusu,
/// anahtar `capture_erase_v1::<kapsam>::<işlem>`; hesap silme yalnız kendi
/// anahtarlarını kaldırır (`HiveService.clearScopeData`).
final class CaptureEraseIntent {
  const CaptureEraseIntent({
    required this.kind,
    required this.day,
    this.entryId,
    this.candidateId,
    this.cellRev,
    this.ledger = false,
    this.step = 0,
  });

  /// `EraseKind.name`.
  final String kind;

  /// Yerel gün, `yyyy-MM-dd`.
  final String day;

  /// Ana kaydın kimliği (ruh hâlinde yok: hücre günün kendisidir).
  final String? entryId;
  final String? candidateId;

  /// Beyin hücresinin silme anındaki sürümü (`recordedAt`, ms). Hücre sonradan
  /// yeniden yazıldıysa tanınır ve tahminle silinmez.
  final int? cellRev;

  /// Harcama hücresi silme anında katkı defteri taşıyor muydu.
  final bool ledger;

  /// 0: başladı · 1: ana kayıt gitti · 2: türev hücre de düzeldi.
  final int step;

  static const version = 1;

  Map<String, Object?> _toMap() => {
    'v': version,
    'kind': kind,
    'day': day,
    'entry': entryId,
    'cand': candidateId,
    'rev': cellRev,
    'ledger': ledger,
    'step': step,
  };

  /// null: okunamayan, yarım ya da bilinmeyen sürüm. Tahmin yürütülmez.
  static CaptureEraseIntent? parse(Object? raw) {
    if (raw is! Map || raw['v'] != version) return null;
    final kind = raw['kind'];
    final day = raw['day'];
    final entry = raw['entry'];
    final cand = raw['cand'];
    final rev = raw['rev'];
    final ledger = raw['ledger'];
    final step = raw['step'];
    if (kind is! String ||
        day is! String ||
        !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(day) ||
        (entry != null && (entry is! String || entry.isEmpty)) ||
        (cand != null && (cand is! String || cand.isEmpty)) ||
        (rev != null && rev is! int) ||
        ledger is! bool ||
        step is! int ||
        step < 0 ||
        step > 2) {
      return null;
    }
    return CaptureEraseIntent(
      kind: kind,
      day: day,
      entryId: entry as String?,
      candidateId: cand as String?,
      cellRev: rev as int?,
      ledger: ledger,
      step: step,
    );
  }
}

/// Niyetlerin deposu. Kapsam her çağrıda AÇIK verilir: hesap değişse de niyet
/// başladığı hesabın altında kalır.
class CaptureEraseIntents {
  const CaptureEraseIntents();

  static const String _boxName = 'secure_settings';
  static const _base = 'capture_erase_v1';
  static int _seq = 0;

  static String _prefix(String scope) => '$_base::$scope::';

  /// [box] içinde yalnız [scope]'un niyet anahtarları, eskiden yeniye.
  static List<String> keysOf(Box<dynamic> box, String scope) => [
    for (final k in box.keys)
      if (k is String && k.startsWith(_prefix(scope))) k,
  ]..sort();

  /// Eşzamanlı bakış: [scope]'ta bekleyen var mı. Kutu kapalıysa false (açılış
  /// adımı ve geçiş kancası kutu açıldıktan sonra çalışır).
  static bool hasPending(String scope) =>
      Hive.isBoxOpen(_boxName) &&
      keysOf(Hive.box<dynamic>(_boxName), scope).isNotEmpty;

  /// Eşzamanlı: [scope]'un okunabilen bekleyen niyetleri; kutu kapalıysa null
  /// (bekleyen var mı BİLİNMİYOR).
  static List<CaptureEraseIntent>? pendingNow(String scope) {
    if (!Hive.isBoxOpen(_boxName)) return null;
    final box = Hive.box<dynamic>(_boxName);
    return [
      for (final k in keysOf(box, scope)) ?CaptureEraseIntent.parse(box.get(k)),
    ];
  }

  /// Silmesi başlamış ve bitmemiş ana kayıt kimlikleri (listeleme süzgeci).
  static Set<String> pendingEntryIds(String scope) => {
    for (final x in pendingNow(scope) ?? const <CaptureEraseIntent>[])
      ?x.entryId,
  };

  /// Silinen ana kayıtların kutularını diske basar. Hive silmeyi diske BASMADAN döner:
  /// ilerleme ya da niyetin kalkması onlardan önce kalıcı olursa, güç
  /// kesintisinde satır geri gelir ve onu silecek niyet kalmaz.
  static Future<void> _flushErased() async {
    if (Hive.isBoxOpen('health_daily_entries')) {
      await Hive.box<Map>('health_daily_entries').flush();
    }
    if (Hive.isBoxOpen('finance_daily_entries')) {
      await Hive.box<Map>('finance_daily_entries').flush();
    }
    if (Hive.isBoxOpen('finance_bridge_journal')) {
      await Hive.box<Map>('finance_bridge_journal').flush();
    }
    if (Hive.isBoxOpen('bloodwork_entries')) {
      await Hive.box<Map>('bloodwork_entries').flush();
    }
  }

  Future<Box<dynamic>> _box() async => Hive.isBoxOpen(_boxName)
      ? Hive.box<dynamic>(_boxName)
      : await EncryptedBoxOpener.open<dynamic>(_boxName);

  /// Niyeti yazar ve diske basar. Fırlatırsa silme BAŞLAMAMALIDIR.
  Future<String> begin(String scope, CaptureEraseIntent intent) async {
    final box = await _box();
    final now = DateTime.now().microsecondsSinceEpoch;
    final key = '${_prefix(scope)}$now-${_seq++}';
    try {
      await box.put(key, intent._toMap());
      await box.flush();
    } catch (_) {
      // Kullanıcıya "olmadı" denen silme sonradan kendiliğinden yapılmasın.
      try {
        await box.delete(key);
      } catch (_) {
        // Depo yazılamıyor: asıl hata yükselir.
      }
      rethrow;
    }
    return key;
  }

  /// İlerlemeyi işler; geri yazmaz. Niyet kalkmışsa (hesap silindi) yeniden
  /// yaratmaz.
  Future<void> advance(String key, int step) async {
    final box = await _box();
    final raw = box.get(key);
    if (raw is! Map) return;
    if (raw['step'] case final int now when now >= step) return;
    await _flushErased();
    await box.put(key, {...raw, 'step': step});
    await box.flush();
  }

  Future<void> clear(String key) async {
    final box = await _box();
    await _flushErased();
    await box.delete(key);
    await box.flush();
  }

  Future<List<String>> pending(String scope) async =>
      keysOf(await _box(), scope);

  /// null: okunamayan niyet (yerinde kalır).
  Future<CaptureEraseIntent?> read(String key) async =>
      CaptureEraseIntent.parse((await _box()).get(key));
}
