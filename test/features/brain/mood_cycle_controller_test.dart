import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/cycle_brain_controller.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import '../../helpers/health_value_gate_fake.dart';

BrainService _brain(InMemoryBrainRepository repo) =>
    BrainService(repo: repo, index: InMemorySemanticIndex());

void main() {
  group('MoodBrainController', () {
    late InMemoryBrainRepository repo;
    late MoodBrainController c;
    setUp(() {
      repo = InMemoryBrainRepository();
      c = MoodBrainController(_brain(repo));
    });

    test(
      'submit → mood + energy measurement hücreleri (userStated, clamp)',
      () async {
        await c.submit(
          MoodEntry(
            mood: 4,
            energy: 9, // >5 → 5'e clamp
            factors: const ['uyku', 'iş'],
            date: DateTime(2026, 6, 1),
          ),
        );
        final mood = await repo.cellById('mood:2026-06-01');
        final energy = await repo.cellById('energy:2026-06-01');
        expect(mood!.kind, 'mood');
        expect(mood.data['value'], 4);
        expect(mood.provenance, Provenance.userStated);
        expect(mood.data['factors'], ['uyku', 'iş']);
        expect(energy!.data['value'], 5); // clamp
        expect(energy.kind, 'energy');
        // measurement → dinamik içgörü tarayıcı bunları korele edebilir.
        expect(mood.family, CellFamily.measurement);
      },
    );

    test('entryFor: girildiyse okur, yoksa null', () async {
      expect(await c.entryFor(DateTime(2026, 6, 1)), isNull);
      await c.submit(MoodEntry(mood: 3, energy: 2, date: DateTime(2026, 6, 1)));
      final e = await c.entryFor(DateTime(2026, 6, 1));
      expect(e!.mood, 3);
      expect(e.energy, 2);
    });

    // v2 L-034/L-039 — günlük metni: mood ekranındaki iki metin alanı hiçbir
    // yere yazılmıyordu, Daylio import'unun notu da sink imzasında yoktu.
    test(
      'submit → günlük notu + şükran notu gün hücresinde saklanır',
      () async {
        await c.submit(
          MoodEntry(
            mood: 4,
            energy: 3,
            date: DateTime(2026, 6, 1),
            note: 'Uzun bir gündü ama iyiydi.',
            gratitude: 'Sabah yürüyüşü',
          ),
        );
        final e = await c.entryFor(DateTime(2026, 6, 1));
        expect(e!.note, 'Uzun bir gündü ama iyiydi.');
        expect(e.gratitude, 'Sabah yürüyüşü');
        // Enerji hücresi metin taşımaz — tek yazar mood hücresidir.
        final energy = await repo.cellById('energy:2026-06-01');
        expect(energy!.data.containsKey('note'), isFalse);
      },
    );

    test('boş metin yazılmaz (alan hiç oluşmaz)', () async {
      await c.submit(
        MoodEntry(
          mood: 3,
          energy: 3,
          date: DateTime(2026, 6, 1),
          note: '   ',
          gratitude: '',
        ),
      );
      final mood = await repo.cellById('mood:2026-06-01');
      expect(mood!.data.containsKey('note'), isFalse);
      expect(mood.data.containsKey('gratitude'), isFalse);
      expect((await c.entryFor(DateTime(2026, 6, 1)))!.note, isNull);
    });

    test('submitMoodOnly (import/hızlı kayıt) notu yazar', () async {
      await c.submitMoodOnly(
        2,
        DateTime(2026, 6, 1),
        note: 'Daylio günlüğüm [Spor, Kitap]',
      );
      final e = await c.entryFor(DateTime(2026, 6, 1));
      expect(e!.mood, 2);
      expect(e.note, 'Daylio günlüğüm [Spor, Kitap]');
    });

    // LIFE-P1-01b — Daylio içe aktarımı kullanıcının kaydını SESSİZCE ezmez.
    test(
      'importMood: elle kayıt (4, "elle") varken Daylio (2, "daylio") ezmez',
      () async {
        final day = DateTime(2026, 6, 1);
        await c.submitMoodOnly(4, day, note: 'elle');
        await c.importMood(2, day, note: 'daylio');
        final cell = await repo.cellById('mood:2026-06-01');
        expect(cell!.data['value'], 4);
        expect(cell.data['note'], 'elle');
        expect(cell.data['source'], 'quick_capture');
        final e = await c.entryFor(day);
        expect(e!.mood, 4);
        expect(e.note, 'elle');
      },
    );

    test(
      'importMood: çakışma yoksa Daylio kaydı eklenir; tekrar idempotent',
      () async {
        final day = DateTime(2026, 6, 2);
        await c.importMood(2, day, note: 'daylio');
        var cell = await repo.cellById('mood:2026-06-02');
        expect(cell!.data['value'], 2);
        expect(cell.data['note'], 'daylio');
        await c.importMood(2, day, note: 'daylio');
        cell = await repo.cellById('mood:2026-06-02');
        expect(cell!.data['value'], 2);
        expect(cell.data['note'], 'daylio');
      },
    );

    test(
      'importMood: yalnız BOŞ notu doldurur; faktör/şükran korunur',
      () async {
        final day = DateTime(2026, 6, 3);
        await c.submit(
          MoodEntry(
            mood: 5,
            energy: 3,
            factors: const ['iş'],
            date: day,
            gratitude: 'aile',
          ),
        );
        await c.importMood(1, day, note: 'daylio notu');
        var cell = await repo.cellById('mood:2026-06-03');
        expect(cell!.data['value'], 5);
        expect(cell.data['note'], 'daylio notu');
        expect(cell.data['gratitude'], 'aile');
        expect(cell.data['factors'], ['iş']);
        // Not artık dolu: ikinci içe aktarma ezmez.
        await c.importMood(1, day, note: 'başka');
        cell = await repo.cellById('mood:2026-06-03');
        expect(cell!.data['note'], 'daylio notu');
      },
    );

    test('notsuz yeniden yazım MEVCUT metni ve faktörleri SİLMEZ', () async {
      await c.submit(
        MoodEntry(
          mood: 4,
          energy: 4,
          factors: const ['iş'],
          date: DateTime(2026, 6, 1),
          note: 'yıllarca tuttuğum günlük',
          gratitude: 'aile',
        ),
      );
      // Sonradan hızlı kayıt ("ruh 2") ve notsuz bir check-in gelir.
      await c.submitMoodOnly(2, DateTime(2026, 6, 1));
      var e = await c.entryFor(DateTime(2026, 6, 1));
      expect(e!.mood, 2, reason: 'değer güncellenir');
      expect(e.note, 'yıllarca tuttuğum günlük', reason: 'metin korunur');
      expect(e.gratitude, 'aile');
      expect(e.factors, ['iş'], reason: 'faktörler korunur');

      await c.submit(MoodEntry(mood: 5, energy: 5, date: DateTime(2026, 6, 1)));
      e = await c.entryFor(DateTime(2026, 6, 1));
      expect(e!.note, 'yıllarca tuttuğum günlük');
      expect(e.gratitude, 'aile');
    });

    // Denetim bulgusu: boş metin de "koru" sayılıyordu → kullanıcı yanlışlıkla
    // yazdığı hassas günlüğü temizleyip kaydettiğinde metin silinmiyordu.
    test('kullanıcı alanı temizlerse not GERÇEKTEN silinir', () async {
      await c.submit(
        MoodEntry(
          mood: 3,
          energy: 3,
          date: DateTime(2026, 6, 1),
          note: 'silinmesi gereken hassas metin',
          gratitude: 'aile',
        ),
      );
      // Boş string = "bilerek temizledim"
      await c.submit(
        MoodEntry(
          mood: 3,
          energy: 3,
          date: DateTime(2026, 6, 1),
          note: '',
          gratitude: '',
        ),
      );
      final e = await c.entryFor(DateTime(2026, 6, 1));
      expect(e!.note, isNull);
      expect(e.gratitude, isNull);
    });

    test('null = "metne dokunma" → korunur (silme ile karışmaz)', () async {
      await c.submit(
        MoodEntry(
          mood: 3,
          energy: 3,
          date: DateTime(2026, 6, 1),
          note: 'korunmalı',
        ),
      );
      await c.submit(MoodEntry(mood: 5, energy: 5, date: DateTime(2026, 6, 1)));
      expect((await c.entryFor(DateTime(2026, 6, 1)))!.note, 'korunmalı');
    });

    test('history: notlar geçmiş kayıtlarda da okunur', () async {
      await c.submitMoodOnly(3, DateTime(2026, 6, 1), note: 'ilk gün');
      await c.submitMoodOnly(4, DateTime(2026, 6, 2), note: 'ikinci gün');
      final h = await c.history();
      expect(h.map((e) => e.note), containsAll(['ilk gün', 'ikinci gün']));
    });

    test('aynı gün tekrar → idempotent (üzerine yazar)', () async {
      await c.submit(MoodEntry(mood: 1, energy: 1, date: DateTime(2026, 6, 1)));
      await c.submit(MoodEntry(mood: 5, energy: 4, date: DateTime(2026, 6, 1)));
      final all = await repo.queryCells(kind: 'mood');
      expect(all.length, 1);
      expect(all.first.data['value'], 5);
    });
  });

  group('CycleBrainController.phaseOn (deterministik, 28 gün)', () {
    final p = CycleProfile(
      cycleLength: 28,
      lastPeriodStart: DateTime(2026, 6, 1),
    );
    CyclePhase on(int dayOffset) => CycleBrainController.phaseOn(
      p,
      DateTime(2026, 6, 1).add(Duration(days: dayOffset)),
    );

    test('faz sınırları doğru (ovülasyon = 28−14 = 14)', () {
      expect(on(0), CyclePhase.menstrual);
      expect(on(4), CyclePhase.menstrual);
      expect(on(5), CyclePhase.follicular);
      expect(on(12), CyclePhase.follicular);
      expect(on(13), CyclePhase.ovulation);
      expect(on(14), CyclePhase.ovulation);
      expect(on(15), CyclePhase.ovulation);
      expect(on(16), CyclePhase.luteal);
      expect(on(27), CyclePhase.luteal);
    });

    test('döngü sarması: sonraki döngünün ilk günü tekrar adet', () {
      expect(on(28), CyclePhase.menstrual);
      expect(on(56), CyclePhase.menstrual);
    });
  });

  group('CycleBrainController.submit / profile', () {
    test(
      'profil entity + bugünün faz hücresi yazılır, profile() geri okur',
      () async {
        final repo = InMemoryBrainRepository();
        final c = CycleBrainController(_brain(repo));
        await c.submit(
          CycleProfile(
            cycleLength: 30,
            lastPeriodStart: DateTime(2026, 5, 20),
            regularity: 'düzenli',
            status: 'doğum kontrolü',
          ),
        );
        final prof = await repo.cellById('cycle:profile');
        expect(prof!.kind, 'menstrual_cycle');
        expect(prof.family, CellFamily.entity);
        expect(prof.data['cycleLength'], 30);

        final phaseCells = await repo.queryCells(kind: 'cycle_phase');
        expect(phaseCells.length, 1);
        expect(phaseCells.first.family, CellFamily.measurement);
        expect(phaseCells.first.data['value'], isA<int>());

        final read = await c.profile();
        expect(read!.cycleLength, 30);
        expect(read.regularity, 'düzenli');
        expect(read.status, 'doğum kontrolü');
      },
    );

    test('profil yoksa profile() null', () async {
      final repo = InMemoryBrainRepository();
      expect(await CycleBrainController(_brain(repo)).profile(), isNull);
    });
  });

  test('L2-173: without the consent no mood and no cycle is kept', () async {
    final asked = bindFakeHealthGate();
    final repo = InMemoryBrainRepository();
    final mood = MoodBrainController(_brain(repo));
    final day = DateTime(2026, 6, 1);
    final refused = throwsA(isA<HealthValueNotAllowed>());
    await expectLater(
      mood.submit(MoodEntry(mood: 4, energy: 3, date: day)),
      refused,
    );
    await expectLater(mood.submitMoodOnly(4, day), refused);
    await expectLater(mood.importMood(4, day), refused);
    await expectLater(
      CycleBrainController(
        _brain(repo),
      ).submit(CycleProfile(cycleLength: 28, lastPeriodStart: day)),
      refused,
    );
    expect(await repo.cellCount(), 0);
    expect(asked.asked, hasLength(4));
  });
}
