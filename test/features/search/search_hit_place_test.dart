// L2-093 r7: a found record leads to the screen it stands on; a value no
// screen of this version shows has no place (its opened record is it).
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/search/records/search_hit_place.dart';

void main() {
  test('each kind of found record has its screen', () {
    const day = 20261202;
    expect(searchHitPlace('money:tx-1', day), '/finance');
    expect(searchHitPlace('health:h-1', day), '/log/edit?date=2026-12-02');
    expect(searchHitPlace('journal:j-1', day), '/journal');
    expect(searchHitPlace('tracker:e-1', day), '/trackers');
    expect(searchHitPlace('plan:p-1', day), '/trackers');
    expect(searchHitPlace('memory:f-1', day), '/settings/ai-memory');
    expect(searchHitPlace('people:pc-1', day), '/settings/people');
    expect(searchHitPlace('gratitude:2026-12-02', day), '/life/gratitude');
    expect(searchHitPlace('brain:mood:2026-12-02', day), '/today/mood');
    expect(searchHitPlace('brain:onb:disease:0', day), '/brain/setup');
    expect(searchHitPlace('table:routines:r 1', day), '/routines/r%201');
    expect(
      searchHitPlace('table:courses:c-1', day),
      '/education/courses/c-1/edit',
    );
    expect(searchHitPlace('table:physical_assets:p-1', day), '/assets/p-1');
    expect(
      searchHitPlace('table:subscriptions:s-1', day),
      '/finance/subscriptions',
    );
    expect(searchHitPlace('table:finance_budgets:b', day), '/finance/budget');
    expect(searchHitPlace('table:finance_goals:g', day), '/finance/goals');
    expect(searchHitPlace('table:assets:a', day), '/finance/portfolio');
    expect(
      searchHitPlace('table:portfolio_snapshots:a', day),
      '/finance/portfolio',
    );
    expect(searchHitPlace('table:asset_reminders:a', day), '/assets');
    expect(searchHitPlace('table:routine_logs:a', day), '/routines');
    expect(searchHitPlace('table:study_daily_logs:a', day), '/education');
    expect(searchHitPlace('table:long_term_goals:a', day), '/life/goals/new');
  });

  test('no place for a value no screen shows, or a ref of no known form', () {
    expect(searchHitPlace('reminder:rm-1', 1), isNull);
    expect(searchHitPlace('stock:Magnezyum', 1), isNull);
    expect(searchHitPlace('8d1f6a3e-uuid-of-a-record', 1), isNull);
    expect(searchHitPlace('table:unknown_table:x', 1), isNull);
    expect(searchHitPlace('table:', 1), isNull);
  });
}
