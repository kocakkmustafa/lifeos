// v2 L5 — Varlıklar hatırlatma motoru sözleşmesi.
//
// Dürüstlük iddiaları: km-bazlı hatırlatma bilinmeyen km ile uydurulmaz,
// geçmiş garanti spam üretmez, geçmiş sigorta en fazla 90 gün gösterilir,
// EV'de yağ değişimi şablonu asla yer almaz.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/asset_reminders.dart';

void main() {
  final now = DateTime(2026, 1, 15);

  AssetSnapshot vehicle({
    String id = 'car-1',
    String? fuelType,
    double? mileageKm,
    DateTime? warrantyUntil,
    DateTime? insuranceRenewal,
  }) =>
      AssetSnapshot(
        id: id,
        name: 'Test Araç',
        kind: 'vehicle',
        fuelType: fuelType,
        mileageKm: mileageKm,
        warrantyUntil: warrantyUntil,
        insuranceRenewal: insuranceRenewal,
      );

  group('tarih-bazlı reminder', () {
    test('dueDate geçmişse/bugünse due', () {
      final result = computeAssetDue(
        now: now,
        assets: [vehicle()],
        reminders: [
          AssetReminderInput(
            id: 'r1',
            assetId: 'car-1',
            kind: 'inspection',
            dueDate: now,
          ),
        ],
      );
      expect(result, hasLength(1));
      expect(result.single.status, AssetDueStatus.due);
      expect(result.single.dueInDays, 0);
    });

    test('dueDate pencere içindeyse upcoming', () {
      final result = computeAssetDue(
        now: now,
        assets: [vehicle()],
        reminders: [
          AssetReminderInput(
            id: 'r1',
            assetId: 'car-1',
            kind: 'inspection',
            dueDate: now.add(const Duration(days: 10)),
          ),
        ],
        dateWindowDays: 30,
      );
      expect(result, hasLength(1));
      expect(result.single.status, AssetDueStatus.upcoming);
      expect(result.single.dueInDays, 10);
    });

    test('dueDate pencere dışındaysa listelenmez', () {
      final result = computeAssetDue(
        now: now,
        assets: [vehicle()],
        reminders: [
          AssetReminderInput(
            id: 'r1',
            assetId: 'car-1',
            kind: 'inspection',
            dueDate: now.add(const Duration(days: 45)),
          ),
        ],
        dateWindowDays: 30,
      );
      expect(result, isEmpty);
    });
  });

  group('km-bazlı reminder', () {
    test('mileage hedefi aştıysa due', () {
      final result = computeAssetDue(
        now: now,
        assets: [vehicle(mileageKm: 10500)],
        reminders: [
          const AssetReminderInput(
            id: 'r1',
            assetId: 'car-1',
            kind: 'oil_change',
            dueMileageKm: 10000,
          ),
        ],
      );
      expect(result, hasLength(1));
      expect(result.single.status, AssetDueStatus.due);
      expect(result.single.kmRemaining, -500);
    });

    test('kalan km pencere içindeyse upcoming', () {
      final result = computeAssetDue(
        now: now,
        assets: [vehicle(mileageKm: 9500)],
        reminders: [
          const AssetReminderInput(
            id: 'r1',
            assetId: 'car-1',
            kind: 'oil_change',
            dueMileageKm: 10000,
          ),
        ],
        kmWindow: 1000,
      );
      expect(result, hasLength(1));
      expect(result.single.status, AssetDueStatus.upcoming);
      expect(result.single.kmRemaining, 500);
    });

    test('varlığın mileageKm bilgisi yoksa km-reminder üretilmez', () {
      final result = computeAssetDue(
        now: now,
        assets: [vehicle(mileageKm: null)],
        reminders: [
          const AssetReminderInput(
            id: 'r1',
            assetId: 'car-1',
            kind: 'oil_change',
            dueMileageKm: 10000,
          ),
        ],
      );
      expect(result, isEmpty);
    });
  });

  group('garanti (warrantyUntil)', () {
    test('kalan gün pencere içinde (>0) → upcoming', () {
      final result = computeAssetDue(
        now: now,
        assets: [vehicle(warrantyUntil: now.add(const Duration(days: 15)))],
        reminders: const [],
      );
      expect(result, hasLength(1));
      expect(result.single.reminderKind, 'warranty');
      expect(result.single.status, AssetDueStatus.upcoming);
    });

    test('son gün (kalan 0) → due', () {
      final result = computeAssetDue(
        now: now,
        assets: [vehicle(warrantyUntil: now)],
        reminders: const [],
      );
      expect(result, hasLength(1));
      expect(result.single.reminderKind, 'warranty');
      expect(result.single.status, AssetDueStatus.due);
    });

    test('süresi geçmişse üretilmez (spam olmasın)', () {
      final result = computeAssetDue(
        now: now,
        assets: [
          vehicle(warrantyUntil: now.subtract(const Duration(days: 1)))
        ],
        reminders: const [],
      );
      expect(result, isEmpty);
    });
  });

  group('sigorta (insuranceRenewal)', () {
    test('kalan gün pencere içinde (>0) → upcoming', () {
      final result = computeAssetDue(
        now: now,
        assets: [
          vehicle(insuranceRenewal: now.add(const Duration(days: 20)))
        ],
        reminders: const [],
      );
      expect(result, hasLength(1));
      expect(result.single.reminderKind, 'insurance');
      expect(result.single.status, AssetDueStatus.upcoming);
    });

    test('geçmiş ama 90 gün içinde → due olarak kalır', () {
      final result = computeAssetDue(
        now: now,
        assets: [
          vehicle(insuranceRenewal: now.subtract(const Duration(days: 45)))
        ],
        reminders: const [],
      );
      expect(result, hasLength(1));
      expect(result.single.reminderKind, 'insurance');
      expect(result.single.status, AssetDueStatus.due);
    });

    test('90 günden eski yenileme tarihi listelenmez', () {
      final result = computeAssetDue(
        now: now,
        assets: [
          vehicle(insuranceRenewal: now.subtract(const Duration(days: 120)))
        ],
        reminders: const [],
      );
      expect(result, isEmpty);
    });
  });

  group('bakım şablonları', () {
    test('EV şablonunda oil_change yok', () {
      final templates = maintenanceTemplatesFor(fuelType: 'ev');
      expect(templates.map((t) => t.kind), isNot(contains('oil_change')));
      expect(templates.map((t) => t.kind), contains('battery_12v'));
    });

    test('ICE şablonunda oil_change var', () {
      final templates = maintenanceTemplatesFor(fuelType: 'gasoline');
      expect(templates.map((t) => t.kind), contains('oil_change'));
    });

    test('fuelType null iken klasik (ICE) şablon uygulanır', () {
      final templates = maintenanceTemplatesFor(fuelType: null);
      expect(templates.map((t) => t.kind), contains('oil_change'));
    });
  });

  group('sıralama', () {
    test('due önce, sonra upcoming; her grup içinde en aciliyetli başta', () {
      final result = computeAssetDue(
        now: now,
        assets: [vehicle(id: 'a', mileageKm: 5000), vehicle(id: 'b')],
        reminders: [
          AssetReminderInput(
            id: 'r-upcoming-far',
            assetId: 'b',
            kind: 'inspection',
            dueDate: now.add(const Duration(days: 25)),
          ),
          AssetReminderInput(
            id: 'r-upcoming-near',
            assetId: 'b',
            kind: 'tire_seasonal',
            dueDate: now.add(const Duration(days: 5)),
          ),
          AssetReminderInput(
            id: 'r-due-old',
            assetId: 'a',
            kind: 'oil_change',
            dueDate: now.subtract(const Duration(days: 10)),
          ),
          AssetReminderInput(
            id: 'r-due-recent',
            assetId: 'a',
            kind: 'inspection',
            dueDate: now.subtract(const Duration(days: 1)),
          ),
        ],
      );
      expect(result, hasLength(4));
      expect(result[0].reminderKind, 'oil_change'); // en eski due
      expect(result[1].reminderKind, 'inspection'); // yakın due
      expect(result[2].reminderKind, 'tire_seasonal'); // yakın upcoming
      expect(result[3].reminderKind, 'inspection'); // uzak upcoming
      expect(result[0].status, AssetDueStatus.due);
      expect(result[1].status, AssetDueStatus.due);
      expect(result[2].status, AssetDueStatus.upcoming);
      expect(result[3].status, AssetDueStatus.upcoming);
    });
  });

  group('assetDueFireTime', () {
    test('vade gelecekteyse o günün sabahına kurulur', () {
      final dueDate = DateTime(2026, 2, 1);
      final fire = assetDueFireTime(now: now, dueDate: dueDate);
      expect(fire, DateTime(2026, 2, 1, 9));
    });

    test('vade geçmişse geriye değil, yarına kurulur', () {
      final dueDate = DateTime(2026, 1, 1);
      final fire = assetDueFireTime(now: now, dueDate: dueDate);
      expect(fire.isAfter(now), isTrue);
      expect(fire, DateTime(2026, 1, 16, 9));
    });
  });
}
