// L2-167: a routine that cannot be read any more counts as one a health
// platform completes: its kind gives no output, also when the cell itself
// names a way in of the person.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mcp_access.dart';

Cell _routineDay(String kind) => Cell(
  id: 'rt:r1:2026-11-01',
  family: CellFamily.measurement,
  domain: LifeDomain.life,
  kind: kind,
  label: kind,
  occurredAt: DateTime(2026, 11, 1),
  recordedAt: DateTime(2026, 11, 1),
  provenance: Provenance.userStated,
  data: const {'source': 'routine', 'routineId': 'r1'},
);

void main() {
  Future<Set<String>> out(bool? fromHealth) async =>
      (await mcpPlatformHealthKinds([
        _routineDay('sample_kind'),
      ], (_) async => fromHealth)).difference(kMcpPlatformOnlyKinds);

  test('a routine that cannot be found keeps its kind out', () async {
    expect(await out(null), {'sample_kind'});
  });

  test('the same day of a routine the person completes goes', () async {
    // Holds the case above to the unknown routine: nothing else about the
    // cell keeps it out.
    expect(await out(false), isEmpty);
  });
}
