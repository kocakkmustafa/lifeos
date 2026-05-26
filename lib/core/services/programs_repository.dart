import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';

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
  int currentDayFor(int durationDays) {
    final now = DateTime.now();
    final dayIndex = now.difference(startDate).inDays + 1;
    if (dayIndex < 1) return 1;
    if (dayIndex > durationDays) return durationDays;
    return dayIndex;
  }
}

/// Writes Programs / ProgramDays / ProgramEnrollments into the canonical
/// Drift schema (v14+). Also seeds a handful of sample programs the
/// first time the user opens /programs so the screen never looks empty.
class ProgramsRepository {
  ProgramsRepository(this._db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase _db;
  final Uuid _uuid;

  /// Ensure the canonical sample programs (currently 1: "21-Day Morning
  /// Reset") exist in the DB. Idempotent — checked by deterministic
  /// program id, so re-running won't duplicate.
  Future<void> seedDefaultsIfEmpty() async {
    const sampleId = 'seed.morning-reset-21';
    final existing = await (_db.select(_db.programs)
          ..where((p) => p.id.equals(sampleId)))
        .getSingleOrNull();
    if (existing != null) return;

    final now = DateTime.now().toUtc();
    await _db.transaction(() async {
      await _db.into(_db.programs).insert(RoutinesAreClean.programInsert(
            id: sampleId,
            name: '21-Day Sabah Reset',
            description:
                'Üç haftada sabah rutinini sıfırdan kuran kademeli program. '
                'Her gün küçük bir aksiyon ekler; sonunda kalıcı bir sabah '
                'akışın olur.',
            durationDays: 21,
            source: 'LifeOS · Behavioral Design',
            now: now,
          ));

      // 21 staged days with progressive instructions. Kept inline so
      // future slices can edit them freely without touching call sites.
      final days = _morningResetDays();
      for (final d in days) {
        await _db.into(_db.programDays).insert(ProgramDaysCompanion.insert(
              id: '$sampleId.day${d.$1}',
              programId: sampleId,
              dayNumber: d.$1,
              title: d.$2,
              instruction: d.$3,
              createdAt: now,
              updatedAt: now,
            ));
      }
    });
  }

  Future<List<Program>> listAllPrograms() async {
    final rows = await (_db.select(_db.programs)
          ..where((p) => p.deletedAt.isNull())
          ..orderBy([(p) => OrderingTerm.asc(p.name)]))
        .get();
    return rows.map(_programFromRow).toList();
  }

  Future<Program?> programById(String id) async {
    final row = await (_db.select(_db.programs)
          ..where((p) => p.id.equals(id))
          ..limit(1))
        .getSingleOrNull();
    return row == null ? null : _programFromRow(row);
  }

  Future<List<ProgramDay>> daysFor(String programId) async {
    final rows = await (_db.select(_db.programDays)
          ..where((d) => d.programId.equals(programId) & d.deletedAt.isNull())
          ..orderBy([(d) => OrderingTerm.asc(d.dayNumber)]))
        .get();
    return rows
        .map((r) => ProgramDay(
              id: r.id,
              programId: r.programId,
              dayNumber: r.dayNumber,
              title: r.title,
              instruction: r.instruction,
              suggestedTemplateIds:
                  _decodeStringList(r.suggestedTemplateIds),
            ))
        .toList();
  }

  Future<List<ProgramEnrollment>> activeEnrollments() async {
    final rows = await (_db.select(_db.programEnrollments)
          ..where((e) =>
              e.deletedAt.isNull() & e.status.equals('active'))
          ..orderBy([(e) => OrderingTerm.desc(e.createdAt)]))
        .get();
    return rows.map(_enrollmentFromRow).toList();
  }

  Future<String> enroll(String programId) async {
    final now = DateTime.now().toUtc();
    final id = _uuid.v4();
    final startDateStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    await _db.into(_db.programEnrollments).insert(
          ProgramEnrollmentsCompanion.insert(
            id: id,
            programId: programId,
            startDate: startDateStr,
            createdAt: now,
            updatedAt: now,
          ),
        );
    return id;
  }

  Future<void> markDayCompleted(String enrollmentId, int dayNumber) async {
    final row = await (_db.select(_db.programEnrollments)
          ..where((e) => e.id.equals(enrollmentId))
          ..limit(1))
        .getSingleOrNull();
    if (row == null) return;
    final existing = _decodeIntList(row.completedDaysJson).toSet();
    existing.add(dayNumber);
    final now = DateTime.now().toUtc();
    await (_db.update(_db.programEnrollments)
          ..where((e) => e.id.equals(enrollmentId)))
        .write(ProgramEnrollmentsCompanion(
      completedDaysJson:
          Value(jsonEncode(existing.toList()..sort())),
      updatedAt: Value(now),
    ));
  }

  Future<void> abandonEnrollment(String enrollmentId) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.programEnrollments)
          ..where((e) => e.id.equals(enrollmentId)))
        .write(ProgramEnrollmentsCompanion(
      status: const Value('abandoned'),
      updatedAt: Value(now),
    ));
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

/// (day#, title, instruction) — 21 days of progressive morning reset.
List<(int, String, String)> _morningResetDays() => const [
      (1, 'Suyu hatırla', 'Uyanır uyanmaz 1 bardak su iç. Tek hedef bu.'),
      (2, 'Telefonu erteleme',
          'İlk 15 dakika telefondan uzak dur. Suyu içtin mi? Devam.'),
      (3, '3 dakika hareket',
          'Yataktan çıkar çıkmaz 3 dakika esneme veya yürüme.'),
      (4, 'Pencere aç', 'Doğal ışık + temiz hava. 2 dakika ön kapıda veya pencerede.'),
      (5, '1 cümle niyet',
          'Bugünün niyetini yazılı veya sözlü bir cümle olarak ifade et.'),
      (6, 'Aynı saat',
          'Aynı saatte kalk (±15 dk). Vücut tutarlılığa ihtiyaç duyar.'),
      (7, '7. günü değerlendir',
          'Bir hafta oldu. 1-10 arası nasıl hissediyorsun? Hangi adım kolaydı, hangisi zor?'),
      (8, '10 dk hareket',
          '3 dk yerine 10 dk hareket. Yürüyüş, esneme veya hafif egzersiz.'),
      (9, 'Kafeini ertele',
          'Uyandıktan 90 dakika sonra kahve/çay. Doğal kortizol pikine zaman tanı.'),
      (10, 'Mini meditasyon', '5 dakika meditasyon veya nefes egzersizi.'),
      (11, 'Gün planı',
          '3 öncelik yaz. Yapamayacağın kadar ekleme; yapacağın 3 şeyi netleştir.'),
      (12, 'Şükran',
          'Dün için minnettar olduğun 1 şey yaz. Beyin pozitif takipte ayarlanır.'),
      (13, 'Kahvaltı kalitesi',
          'Protein + lif içeren bir kahvaltı seç. İşlenmiş şekerden kaçın.'),
      (14, '2. hafta review',
          'Hangi adım sana en çok katkı sağladı? Hangisini bırakıyorsun?'),
      (15, '15 dk hareket',
          '15 dk hareket. Yoga, koşu, ev egzersizi — fark etmez. Hareketsiz bitirme.'),
      (16, 'Soğuk duş',
          '30 saniyelik soğuk duş ile bitir. Uyanıklığa şok.'),
      (17, 'Derin iş', 'Sabah ilk 90 dakika telefon yok, mail yok. Tek odak.'),
      (18, 'Sosyal etkileşim',
          'Bir sevdiğine sabah mesajı/aramaı yap. Bağ kurmak günü değiştirir.'),
      (19, 'Doğa', 'Mümkünse 10 dk dışarıda yürü. Yeşillik + güneş.'),
      (20, 'Düşünce notu',
          'Sabah ilk düşüncelerini bir not defterine 5 dakika yaz.'),
      (21, '21. gün — kalıcı akış',
          'Programın bitti. Şimdi kendi sabah ritüelini yaz ve devam et.'),
    ];

final programsRepositoryProvider = Provider<ProgramsRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return ProgramsRepository(db);
});
