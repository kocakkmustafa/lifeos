import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/storage/owned_records_provider.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/templates/data/template_registry.dart';

/// Domain entity — a multi-day staged routine bundle (Fabulous Journey
/// style). Faz 2.
class Program {
  final String id;
  final String name;
  final String description;
  final int durationDays;
  final String? source;
  final Map<String, dynamic> metadata;

  const Program({
    required this.id,
    required this.name,
    required this.description,
    required this.durationDays,
    this.source,
    this.metadata = const {},
  });
}

class ProgramDay {
  final String id;
  final String programId;
  final int dayNumber;
  final String title;
  final String instruction;
  final List<String> suggestedTemplateIds;

  const ProgramDay({
    required this.id,
    required this.programId,
    required this.dayNumber,
    required this.title,
    required this.instruction,
    this.suggestedTemplateIds = const [],
  });
}

class ProgramEnrollment {
  final String id;
  final String programId;
  final DateTime startDate;
  final String status; // active | completed | paused | abandoned
  final Set<int> completedDays;

  const ProgramEnrollment({
    required this.id,
    required this.programId,
    required this.startDate,
    required this.status,
    this.completedDays = const {},
  });

  /// 1-indexed current day, capped at programDurationDays.
  ///
  /// Calendar-only comparison: both sides are reduced to their local
  /// y/m/d and compared as UTC dates, so the hour of day and DST
  /// transitions (23h / 25h days) never shift the day count. [startDate]
  /// is the local midnight parsed from the stored `YYYY-MM-DD`.
  int currentDayFor(int durationDays, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final today = DateTime.utc(n.year, n.month, n.day);
    final start = DateTime.utc(startDate.year, startDate.month, startDate.day);
    final dayIndex = today.difference(start).inDays + 1;
    if (dayIndex < 1) return 1;
    if (dayIndex > durationDays) return durationDays;
    return dayIndex;
  }
}

/// Writes Programs / ProgramDays / ProgramEnrollments into the canonical
/// Drift schema (v14+). Also seeds a handful of sample programs the
/// first time the user opens /programs so the screen never looks empty.
class ProgramsRepository {
  ProgramsRepository(this._db, {Uuid? uuid, DateTime Function()? now})
    : _uuid = uuid ?? const Uuid(),
      _now = now ?? DateTime.now;

  final AppDatabase _db;
  final Uuid _uuid;
  final DateTime Function() _now;

  /// Catalogue of every seeded program. Adding a new entry here makes
  /// it appear in `/programs/library` after the next app boot without
  /// any other code change — pure content authoring.
  static const _seedCatalogue = <_SeedProgram>[
    _SeedProgram(
      id: 'seed.morning-reset-21',
      name: '21-Day Sabah Reset',
      description:
          'Üç haftada sabah rutinini sıfırdan kuran kademeli program. '
          'Her gün küçük bir aksiyon ekler; sonunda kalıcı bir sabah '
          'akışın olur.',
      durationDays: 21,
      source: 'LifeOS · Behavioral Design',
    ),
    _SeedProgram(
      id: 'seed.habit-formation-66',
      name: '66-Day Yeni Habit',
      description:
          'University College London (Lally et al.) araştırmasına göre '
          'yeni bir habit\'in otomatikleşmesi ortalama 66 gün sürer. '
          'Bu program 66 günü 3 faza böler: kurulum (1-22), pekiştirme '
          '(23-44), otomatikleşme (45-66).',
      durationDays: 66,
      source: 'Lally et al. (2010)',
    ),
    _SeedProgram(
      id: 'seed.sleep-reset-7',
      name: '7-Day Sleep Reset',
      description:
          'Matthew Walker uyku protokolü temelli 7 günlük reset. '
          'Karanlık, sıcaklık, kafein zamanlaması ve ekran disiplini '
          'üzerine kurulu — bir haftada uyku kalitesi gözle görülür artar.',
      durationDays: 7,
      source: 'Walker · Why We Sleep',
    ),
  ];

  /// Ensure every seeded program in [_seedCatalogue] exists in the DB.
  /// Idempotent — each entry is checked by its deterministic id, so
  /// re-runs only create missing programs (e.g. when a new seed lands
  /// in a future release).
  Future<void> seedDefaultsIfEmpty() async {
    final now = DateTime.now().toUtc();
    for (final seed in _seedCatalogue) {
      final existing = await (_db.select(
        _db.programs,
      )..where((p) => p.id.equals(seed.id))).getSingleOrNull();
      if (existing != null) continue;

      await _db.transaction(() async {
        await _db
            .into(_db.programs)
            .insert(
              RoutinesAreClean.programInsert(
                id: seed.id,
                name: seed.name,
                description: seed.description,
                durationDays: seed.durationDays,
                source: seed.source,
                now: now,
              ),
            );

        final days = _daysFor(seed.id);
        final suggestions = _suggestedTemplatesFor(seed.id);
        for (final d in days) {
          final templateIds = suggestions[d.$1] ?? const <String>[];
          await _db
              .into(_db.programDays)
              .insert(
                ProgramDaysCompanion.insert(
                  id: '${seed.id}.day${d.$1}',
                  programId: seed.id,
                  dayNumber: d.$1,
                  title: d.$2,
                  instruction: d.$3,
                  suggestedTemplateIds: Value(jsonEncode(templateIds)),
                  createdAt: now,
                  updatedAt: now,
                ),
              );
        }
      });
    }
  }

  /// Per-seed-id mapping of `dayNumber → [templateIds]` consumed by
  /// the Faz 2.2 evolver when the user marks the day complete. Maps to
  /// real ids in the existing TemplateRegistry; missing ids are skipped
  /// at runtime, so it's safe to author optimistically.
  static Map<int, List<String>> _suggestedTemplatesFor(String seedId) {
    switch (seedId) {
      case 'seed.morning-reset-21':
        return const {
          // Day 1 hydration is the first concrete habit — surface a
          // generic habit template (Tiny Habits is the lightest entry).
          1: ['tiny_habits'],
          // Mid-program the user is ready for a richer structure.
          14: ['miracle_morning'],
          // Final day graduation suggestion — Atomic Habits as the
          // permanent framework.
          21: ['atomic_habits'],
        };
      case 'seed.habit-formation-66':
        return const {
          1: ['tiny_habits'],
          22: ['atomic_habits'],
          66: ['atomic_habits'],
        };
      case 'seed.sleep-reset-7':
        return const {};
    }
    return const {};
  }

  /// Dispatches per-seed-id to the right day list. Each `_…Days()`
  /// function below holds the full progressive day content.
  static List<(int, String, String)> _daysFor(String seedId) {
    switch (seedId) {
      case 'seed.morning-reset-21':
        return _morningResetDays();
      case 'seed.habit-formation-66':
        return _habitFormation66Days();
      case 'seed.sleep-reset-7':
        return _sleepReset7Days();
    }
    return const [];
  }

  Future<List<Program>> listAllPrograms() async {
    final rows =
        await (_db.select(_db.programs)
              ..where((p) => p.deletedAt.isNull())
              ..orderBy([(p) => OrderingTerm.asc(p.name)]))
            .get();
    return rows.map(_programFromRow).toList();
  }

  Future<Program?> programById(String id) async {
    final row =
        await (_db.select(_db.programs)
              ..where((p) => p.id.equals(id))
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : _programFromRow(row);
  }

  Future<List<ProgramDay>> daysFor(String programId) async {
    final rows =
        await (_db.select(_db.programDays)
              ..where(
                (d) => d.programId.equals(programId) & d.deletedAt.isNull(),
              )
              ..orderBy([(d) => OrderingTerm.asc(d.dayNumber)]))
            .get();
    return rows
        .map(
          (r) => ProgramDay(
            id: r.id,
            programId: r.programId,
            dayNumber: r.dayNumber,
            title: r.title,
            instruction: r.instruction,
            suggestedTemplateIds: _decodeStringList(r.suggestedTemplateIds),
          ),
        )
        .toList();
  }

  Future<List<ProgramEnrollment>> activeEnrollments() async {
    final rows =
        await (_db.selectOwn(_db.programEnrollments)
              ..where((e) => e.deletedAt.isNull() & e.status.equals('active'))
              ..orderBy([(e) => OrderingTerm.desc(e.createdAt)]))
            .get();
    return rows.map(_enrollmentFromRow).toList();
  }

  Future<String> enroll(String programId) => _db.transaction(() async {
    final active =
        await (_db.selectOwn(_db.programEnrollments)
              ..where(
                (e) =>
                    e.programId.equals(programId) &
                    e.deletedAt.isNull() &
                    e.status.equals('active'),
              )
              ..limit(1))
            .getSingleOrNull();
    if (active != null) return active.id;
    final now = DateTime.now().toUtc();
    final id = _uuid.v4();
    // Program day = the user's LOCAL calendar day (LIFE-PRG-01).
    final local = _now().toLocal();
    final startDateStr =
        '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
    await _db
        .into(_db.programEnrollments)
        .insert(
          ProgramEnrollmentsCompanion.insert(
            id: id,
            programId: programId,
            startDate: startDateStr,
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  });

  /// Explicit user restart preserves history and starts a fresh active run.
  /// Automatic enrollment retries continue to use [enroll].
  Future<String> restart(String programId) => _db.transaction(() async {
    final now = DateTime.now().toUtc();
    await (_db.updateOwn(_db.programEnrollments)..where(
          (e) =>
              e.programId.equals(programId) &
              e.deletedAt.isNull() &
              e.status.equals('active'),
        ))
        .write(
          ProgramEnrollmentsCompanion(
            status: const Value('completed'),
            updatedAt: Value(now),
          ),
        );
    return enroll(programId);
  });

  Future<void> markDayCompleted(String enrollmentId, int dayNumber) async {
    final row =
        await (_db.selectOwn(_db.programEnrollments)
              ..where((e) => e.id.equals(enrollmentId))
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return;
    final existing = _decodeIntList(row.completedDaysJson).toSet();
    existing.add(dayNumber);
    final now = DateTime.now().toUtc();
    await (_db.updateOwn(
      _db.programEnrollments,
    )..where((e) => e.id.equals(enrollmentId))).write(
      ProgramEnrollmentsCompanion(
        completedDaysJson: Value(jsonEncode(existing.toList()..sort())),
        updatedAt: Value(now),
      ),
    );
  }

  Future<void> abandonEnrollment(String enrollmentId) async {
    final now = DateTime.now().toUtc();
    await (_db.updateOwn(
      _db.programEnrollments,
    )..where((e) => e.id.equals(enrollmentId))).write(
      ProgramEnrollmentsCompanion(
        status: const Value('abandoned'),
        updatedAt: Value(now),
      ),
    );
  }

  /// Pause an active enrollment. Status flips to 'paused'; startDate
  /// is not touched here. On resume the startDate is shifted forward
  /// by the pause duration so the user picks up the same day they
  /// paused on (no lost days).
  Future<void> pauseEnrollment(String enrollmentId) async {
    final now = _now().toUtc();
    final nowStr = now.toIso8601String();
    final row =
        await (_db.selectOwn(_db.programEnrollments)
              ..where((e) => e.id.equals(enrollmentId))
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return;
    // Stash the pause timestamp in metadata so resume can compute delta.
    // For now the enrollment table doesn't have a metadata column, so
    // we encode pausedAt into a side channel by writing to status and
    // reading back via a parallel timestamp comparison on resume.
    // Simpler: just write status; resume uses today as the pause-end
    // marker and shifts startDate by the days between updatedAt and now.
    await (_db.updateOwn(
      _db.programEnrollments,
    )..where((e) => e.id.equals(enrollmentId))).write(
      ProgramEnrollmentsCompanion(
        status: const Value('paused'),
        updatedAt: Value(now),
      ),
    );
    // Suppress unused — kept for future metadata storage.
    // ignore: unused_local_variable
    final _ = nowStr;
  }

  /// Resume a paused enrollment. Shifts startDate forward by the number
  /// of days the program was paused so `currentDayFor` returns the same
  /// day the user paused on. Status flips back to 'active'.
  Future<void> resumeEnrollment(String enrollmentId) async {
    final row =
        await (_db.selectOwn(_db.programEnrollments)
              ..where((e) => e.id.equals(enrollmentId))
              ..limit(1))
            .getSingleOrNull();
    if (row == null || row.status != 'paused') return;

    final nowLocal = _now().toLocal();
    final now = nowLocal.toUtc();
    // `updatedAt` holds the pause instant (set by pauseEnrollment). Both
    // ends are reduced to their LOCAL y/m/d and subtracted as UTC dates,
    // so 23h / 25h DST days never shift the count (LIFE-PRG-02).
    final pausedLocal = row.updatedAt.toLocal();
    final pauseDays = DateTime.utc(nowLocal.year, nowLocal.month, nowLocal.day)
        .difference(
          DateTime.utc(pausedLocal.year, pausedLocal.month, pausedLocal.day),
        )
        .inDays;
    // Pure calendar arithmetic in UTC; never local `add(Duration)`.
    final start = DateTime.parse(row.startDate);
    final shifted = DateTime.utc(
      start.year,
      start.month,
      start.day,
    ).add(Duration(days: pauseDays < 0 ? 0 : pauseDays));
    final newStartStr =
        '${shifted.year}-${shifted.month.toString().padLeft(2, '0')}-${shifted.day.toString().padLeft(2, '0')}';

    await (_db.updateOwn(
      _db.programEnrollments,
    )..where((e) => e.id.equals(enrollmentId))).write(
      ProgramEnrollmentsCompanion(
        status: const Value('active'),
        startDate: Value(newStartStr),
        updatedAt: Value(now),
      ),
    );
  }

  /// Reuse active template-backed routines on retries and later program days.
  /// Existing names/schedules/metadata remain as the user last edited them.
  /// Returns only the number of newly created routines.
  Future<int> activateSuggestedTemplates({
    required String programId,
    required int dayNumber,
    required RoutineRepository routineRepository,
  }) async {
    final row =
        await (_db.select(_db.programDays)
              ..where(
                (d) =>
                    d.programId.equals(programId) &
                    d.dayNumber.equals(dayNumber) &
                    d.deletedAt.isNull(),
              )
              ..limit(1))
            .getSingleOrNull();
    if (row == null) return 0;
    final ids = _decodeStringList(row.suggestedTemplateIds);
    if (ids.isEmpty) return 0;

    int created = 0;
    for (final id in ids) {
      final template = TemplateRegistry.byId(id);
      if (template == null || TemplateRegistry.isRetired(id)) continue;
      try {
        if (await routineRepository.ensureFromTemplate(template)) created++;
      } catch (_) {
        // Silently skip individual failures; evolver is best-effort.
      }
    }
    return created;
  }

  /// Fetch every enrollment regardless of status — used by the detail
  /// screen so paused programs still show up under "Aktif".
  Future<List<ProgramEnrollment>> allEnrollments() async {
    final rows =
        await (_db.selectOwn(_db.programEnrollments)
              ..where((e) => e.deletedAt.isNull())
              ..orderBy([(e) => OrderingTerm.desc(e.createdAt)]))
            .get();
    return rows.map(_enrollmentFromRow).toList();
  }

  // ── Helpers ──────────────────────────────────────────────────────────

  Program _programFromRow(ProgramData r) {
    Map<String, dynamic> meta = const {};
    try {
      final decoded = jsonDecode(r.metadataJson);
      if (decoded is Map<String, dynamic>) meta = decoded;
    } catch (_) {}
    return Program(
      id: r.id,
      name: r.name,
      description: r.description,
      durationDays: r.durationDays,
      source: r.source,
      metadata: meta,
    );
  }

  ProgramEnrollment _enrollmentFromRow(ProgramEnrollmentData r) {
    return ProgramEnrollment(
      id: r.id,
      programId: r.programId,
      startDate: DateTime.parse(r.startDate),
      status: r.status,
      completedDays: _decodeIntList(r.completedDaysJson).toSet(),
    );
  }

  static List<int> _decodeIntList(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<num>().map((n) => n.toInt()).toList();
      }
    } catch (_) {}
    return const [];
  }

  static List<String> _decodeStringList(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded.whereType<String>().toList();
    } catch (_) {}
    return const [];
  }
}

/// Small static helper so the seed transaction doesn't sprawl into the
/// repo body. Pure construction of a [ProgramsCompanion] from positional
/// args — purely for readability.
class RoutinesAreClean {
  static ProgramsCompanion programInsert({
    required String id,
    required String name,
    required String description,
    required int durationDays,
    String? source,
    required DateTime now,
  }) {
    return ProgramsCompanion.insert(
      id: id,
      name: name,
      description: description,
      durationDays: durationDays,
      source: Value(source),
      createdAt: now,
      updatedAt: now,
    );
  }
}

/// Static seed program metadata. Mirrors the Programs table columns
/// but kept const-friendly so the catalogue evaluates at compile time.
class _SeedProgram {
  final String id;
  final String name;
  final String description;
  final int durationDays;
  final String source;
  const _SeedProgram({
    required this.id,
    required this.name,
    required this.description,
    required this.durationDays,
    required this.source,
  });
}

/// (day#, title, instruction) — 21 days of progressive morning reset.
List<(int, String, String)> _morningResetDays() => const [
  (1, 'Suyu hatırla', 'Uyanır uyanmaz 1 bardak su iç. Tek hedef bu.'),
  (
    2,
    'Telefonu erteleme',
    'İlk 15 dakika telefondan uzak dur. Suyu içtin mi? Devam.',
  ),
  (3, '3 dakika hareket', 'Yataktan çıkar çıkmaz 3 dakika esneme veya yürüme.'),
  (
    4,
    'Pencere aç',
    'Doğal ışık + temiz hava. 2 dakika ön kapıda veya pencerede.',
  ),
  (
    5,
    '1 cümle niyet',
    'Bugünün niyetini yazılı veya sözlü bir cümle olarak ifade et.',
  ),
  (
    6,
    'Aynı saat',
    'Aynı saatte kalk (±15 dk). Vücut tutarlılığa ihtiyaç duyar.',
  ),
  (
    7,
    '7. günü değerlendir',
    'Bir hafta oldu. 1-10 arası nasıl hissediyorsun? Hangi adım kolaydı, hangisi zor?',
  ),
  (
    8,
    '10 dk hareket',
    '3 dk yerine 10 dk hareket. Yürüyüş, esneme veya hafif egzersiz.',
  ),
  (
    9,
    'Kafeini ertele',
    'Uyandıktan 90 dakika sonra kahve/çay. Doğal kortizol pikine zaman tanı.',
  ),
  (10, 'Mini meditasyon', '5 dakika meditasyon veya nefes egzersizi.'),
  (
    11,
    'Gün planı',
    '3 öncelik yaz. Yapamayacağın kadar ekleme; yapacağın 3 şeyi netleştir.',
  ),
  (
    12,
    'Şükran',
    'Dün için minnettar olduğun 1 şey yaz. Beyin pozitif takipte ayarlanır.',
  ),
  (
    13,
    'Kahvaltı kalitesi',
    'Protein + lif içeren bir kahvaltı seç. İşlenmiş şekerden kaçın.',
  ),
  (
    14,
    '2. hafta review',
    'Hangi adım sana en çok katkı sağladı? Hangisini bırakıyorsun?',
  ),
  (
    15,
    '15 dk hareket',
    '15 dk hareket. Yoga, koşu, ev egzersizi — fark etmez. Hareketsiz bitirme.',
  ),
  (16, 'Soğuk duş', '30 saniyelik soğuk duş ile bitir. Uyanıklığa şok.'),
  (17, 'Derin iş', 'Sabah ilk 90 dakika telefon yok, mail yok. Tek odak.'),
  (
    18,
    'Sosyal etkileşim',
    'Bir sevdiğine sabah mesajı/aramaı yap. Bağ kurmak günü değiştirir.',
  ),
  (19, 'Doğa', 'Mümkünse 10 dk dışarıda yürü. Yeşillik + güneş.'),
  (
    20,
    'Düşünce notu',
    'Sabah ilk düşüncelerini bir not defterine 5 dakika yaz.',
  ),
  (
    21,
    '21. gün — kalıcı akış',
    'Programın bitti. Şimdi kendi sabah ritüelini yaz ve devam et.',
  ),
];

/// 7-Day Sleep Reset — Matthew Walker protokolü.
List<(int, String, String)> _sleepReset7Days() => const [
  (
    1,
    'Sabit yatış saati',
    'Bu hafta her gün aynı saatte yat (±15 dk). Vücut sirkadyen ritimi '
        'tutarlılıkla rampaya kuruyor.',
  ),
  (
    2,
    'Kafein 14:00 sonrası yok',
    'Adenosin yarı-ömrü 6 saat. Öğle sonrası kafein gece uykuyu sezdirmeden zayıflatır.',
  ),
  (
    3,
    'Yatak odası serin',
    'Oda sıcaklığı 18-20°C. Vücut çekirdek ısısı düşmeden derin uykuya geçemez.',
  ),
  (
    4,
    '60 dk önce ekran kapalı',
    'Mavi ışık melatonini bastırır. Yatış öncesi 1 saat ekran-kitabı/podcast/journaling.',
  ),
  (
    5,
    'Karartma',
    'Yatak odası mümkün olduğunca karanlık — perdesi yetmiyorsa göz bandı. '
        '50 lux altına in.',
  ),
  (
    6,
    'Alkol & ağır yemek yok',
    'Yatış öncesi 3 saat. Alkol derin uyku ve REM\'i bozuyor; ağır yemek '
        'sindirim ısısı veriyor.',
  ),
  (
    7,
    '7. gün — değerlendirme',
    'Bir hafta oldu. 1-10 arası ortalama uyku kalitesi? Hangi adım en zor? '
        'Devam etmeye değer mi?',
  ),
];

/// 66-Day Habit Formation — Lally et al. protokolü.
/// Faz 1: Setup (1-22), Faz 2: Reinforcement (23-44), Faz 3: Automation (45-66).
List<(int, String, String)> _habitFormation66Days() {
  final base = <(int, String, String)>[];

  // Faz 1 — SETUP (1-22): habit'i tanımla + tetikleyici kur.
  base.addAll([
    (
      1,
      'Habit\'i seç',
      'Hangi habit\'i otomatikleştirmek istiyorsun? Spesifik yaz: "Sabah 7\'de 10 dk meditate" gibi.',
    ),
    (
      2,
      'Tetikleyici tanımla',
      'Bu habit\'i hangi mevcut eyleme bağlayacaksın? "Kahvemi yaparken" / "Diş fırçaladıktan sonra".',
    ),
    (
      3,
      'Ödül belirle',
      'Habit\'i yaptıktan sonra ne hissedeceksin? Küçük bir kutlama da bul: ✓ işaretle, derin bir nefes al.',
    ),
    (
      4,
      '2-dakika kuralı',
      'Bu hafta habit\'in en küçük versiyonunu yap. "30 dk koşu" değil — "ayakkabıyı giy".',
    ),
    (
      5,
      'Görünür yap',
      'Habit\'i tetiklemek için gerekli eşyaları görür yere koy. Kitap masaya, gym kıyafeti yatağın yanına.',
    ),
    (
      6,
      'Bağlam değiştir',
      'Habit zorluysa, ortam değiştir. Telefonsuz oda, başka bir koltuk, sessiz saat.',
    ),
    (
      7,
      'Hafta 1 review',
      '7 günde kaç kere yaptın? Hangisi en zor adımdı? Habit\'i daha küçük yapman gerek mi?',
    ),
  ]);

  for (int d = 8; d <= 21; d++) {
    base.add((
      d,
      'Gün $d — devam',
      'Habit\'i bugün yap. Tetikleyici → habit → kutla. Bugün "neden yaptığını" bir cümleyle yaz.',
    ));
  }
  base.add((
    22,
    'Hafta 3 review',
    '22. gün. Setup fazı bitti. Habit otomatikleşmeye başladı mı? Pekiştirme fazına geçmeye hazır mısın?',
  ));

  // Faz 2 — REINFORCEMENT (23-44): direnç + atlatma + tekrar.
  for (int d = 23; d <= 30; d++) {
    base.add((
      d,
      'Gün $d — pekiştirme',
      'Habit\'i yap. Bugün biraz daha zor bir versiyonunu dene (2 dk → 5 dk).',
    ));
  }
  base.add((
    31,
    'Atlama kuralı',
    'Bir gün atladıysan: "bir kere atladım, iki kere atlama" kuralını uygula. Yarın mutlaka geri dön.',
  ));
  for (int d = 32; d <= 43; d++) {
    base.add((
      d,
      'Gün $d — istikrar',
      'Bugün de yap. Habit\'in artık daha az enerji harcaması gerekiyor. Akışta mısın?',
    ));
  }
  base.add((
    44,
    'Hafta 6 review',
    'Pekiştirme fazı bitti. Habit\'i düşünmeden yapmaya başladın mı? Otomatikleşme fazına geçiyoruz.',
  ));

  // Faz 3 — AUTOMATION (45-66): otomatikleşme + entegrasyon.
  for (int d = 45; d <= 60; d++) {
    base.add((
      d,
      'Gün $d — otomatikleşme',
      'Habit\'i bugün de yap. Artık "habit\'i yapıyorum" demiyorsun, sadece yapıyorsun. Kayda al.',
    ));
  }
  base.add((
    61,
    'Zorluğu artır',
    'Habit\'i bir adım büyüt. 5 dk → 10 dk, 1 sayfa → 3 sayfa. Otomatiklik korunarak yoğunluk artıyor.',
  ));
  for (int d = 62; d <= 65; d++) {
    base.add((
      d,
      'Gün $d — devam',
      'Yeni yoğunlukta yap. Otomatiklik bozulmasın — eski versiyona dönmek hâlâ ok.',
    ));
  }
  base.add((
    66,
    '66. gün — kalıcı habit',
    'Tebrikler. Araştırmaya göre habit artık otomatikleşmiş durumda. Şimdi yeni bir habit eklemek için programı tekrar başlat.',
  ));

  return base;
}

final programsRepositoryProvider = Provider<ProgramsRepository>((ref) {
  // Another person's rows: a list held in memory is old then.
  ref.watch(ownedRecordsProvider);
  final db = ref.watch(appDatabaseProvider);
  return ProgramsRepository(db);
});
