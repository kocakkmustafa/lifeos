// "The last 7 days" of the export go along with today; a chosen range stays.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/export/presentation/export_providers.dart';

import '../../helpers/day_turn.dart';

void main() {
  late DayTurn turn;
  late ProviderContainer c;

  setUp(() {
    turn = DayTurn(DateTime(2026, 11, 18, 23, 50));
    c = ProviderContainer(overrides: turn.overrides);
    addTearDown(c.dispose);
    c.listen(exportFiltersProvider, (_, _) {});
  });

  test('a preset ends today, also after midnight', () async {
    c.read(exportFiltersProvider.notifier).setFormat(ExportFormat.values.last);
    expect(c.read(exportFiltersProvider).endDate, DateTime(2026, 11, 18));
    turn.midnight(DateTime(2026, 11, 19));
    await pumpEventQueue();
    final f = c.read(exportFiltersProvider);
    expect(f.startDate, DateTime(2026, 11, 13));
    expect(f.endDate, DateTime(2026, 11, 19));
    expect(f.format, ExportFormat.values.last, reason: 'choices stay');
  });

  test('a chosen range stays', () async {
    c
        .read(exportFiltersProvider.notifier)
        .setCustomRange(DateTime(2026, 11, 2), DateTime(2026, 11, 18));
    turn.comeBack(DateTime(2026, 11, 20, 8));
    await pumpEventQueue();
    final f = c.read(exportFiltersProvider);
    expect(f.startDate, DateTime(2026, 11, 2));
    expect(f.endDate, DateTime(2026, 11, 18));
  });
}
