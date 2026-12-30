// L2-102 — the vehicle area follows the vehicles of the owner, not any other
// thing saved under assets. Invented values only.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/ritual/ritual_plan.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/ritual/ritual_areas.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart'
    show activeRoutinesProvider;

void main() {
  final now = DateTime(2026, 12, 24, 9);

  PhysicalAssetData thing(String id, String kind) => PhysicalAssetData(
    ownerRef: '',
    id: id,
    name: 'Thing $id',
    kind: kind,
    currency: 'USD',
    createdAt: now,
    updatedAt: now,
  );

  final areas = FutureProvider<Set<RitualArea>>(
    (ref) => ritualAreasInUse(ref, now),
  );

  Future<Set<RitualArea>> inUse(List<PhysicalAssetData> things) async {
    final box = ProviderContainer(
      overrides: [
        assetsListProvider.overrideWith((ref) async => things),
        activeRoutinesProvider.overrideWith((ref) async => const []),
      ],
    );
    addTearDown(box.dispose);
    final keep = box.listen(areas, (_, _) {});
    addTearDown(keep.close);
    return box.read(areas.future);
  }

  test('a vehicle puts the vehicle area in use', () async {
    expect(await inUse([thing('a', 'vehicle')]), {RitualArea.vehicle});
  });

  test('a vehicle among other things still counts', () async {
    expect(await inUse([thing('a', 'appliance'), thing('b', 'vehicle')]), {
      RitualArea.vehicle,
    });
  });

  for (final kind in ['appliance', 'electronics', 'other']) {
    test('a thing of kind "$kind" alone does not', () async {
      expect(await inUse([thing('a', kind)]), isEmpty);
    });
  }

  test('nothing saved: the area is not in use', () async {
    expect(await inUse(const []), isEmpty);
  });
}
