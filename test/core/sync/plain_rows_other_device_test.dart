// L2-234: what a phone does when another device of the account takes away or
// changes a row of the plain tables, and when the server asks for a new sign-in.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

import '../../support/sync_devices_fixture.dart';

String _id(int n) => '23400000-0000-4000-8000-${'$n'.padLeft(12, '0')}';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SyncDevicesFixture f;
  final now = DateTime.now().toUtc();
  setUp(() async {
    f = SyncDevicesFixture();
    await f.start('phone-a');
  });
  tearDown(() => f.stop());

  void plainTracker(String title, DateTime at) => f.server.put({
    'id': _id(1),
    'user_id': SyncDevicesFixture.account,
    'title': title,
    'icon': 'category',
    'color': '#5B8DEF',
    'sort_order': 1,
    'is_archived': false,
    'value_type': 'number',
    'unit': 'km',
    'scale_min': null,
    'scale_max': null,
    'device_id': 'other-device',
    'created_at': at.toIso8601String(),
    'updated_at': at.toIso8601String(),
  }, table: 'trackers');
  void plainEntry(String note, DateTime at) => f.server.put({
    'id': _id(11),
    'user_id': SyncDevicesFixture.account,
    'tracker_id': _id(1),
    'occurred_at': at.toIso8601String(),
    'value_num': 4.5,
    'value_bool': null,
    'value_text': null,
    'note': note,
    'meta': null,
    'device_id': 'other-device',
    'created_at': at.toIso8601String(),
    'updated_at': at.toIso8601String(),
  }, table: 'tracker_entries');
  void rows(String word, DateTime at) {
    plainTracker(word, at);
    plainEntry(word, at);
  }

  Future<void> sync() => SyncService.syncNow(manual: true);
  List<Object?> held() => [
    HiveService.readTracker(_id(1))?['title'],
    HiveService.readEntry(_id(11))?['note'],
  ];

  test('a plain row that is gone takes no record off a phone, also not off a '
      'new one', () async {
    rows('first', now.subtract(const Duration(days: 9)));
    await sync();
    expect(held(), ['first', 'first']);
    f.server.tables['trackers']!.clear();
    f.server.tables['tracker_entries']!.clear();
    for (final phone in ['phone-a', 'phone-b']) {
      await f.use(phone);
      await sync();
      expect(f.status, 'success', reason: '${f.meta['lastSyncError']}');
      expect(held(), ['first', 'first'], reason: phone);
    }
  });

  test('a plain row changed later is taken in by every phone', () async {
    rows('first', now.subtract(const Duration(days: 9)));
    await sync();
    rows('changed', now.subtract(const Duration(days: 2)));
    for (final phone in ['phone-a', 'phone-b']) {
      await f.use(phone);
      await sync();
      expect(held(), ['changed', 'changed'], reason: phone);
    }
  });

  test('a refused sign-in at a plain table ends the run as a sign-in error; '
      'the phone keeps what it holds and goes on afterwards', () async {
    rows('first', now.subtract(const Duration(days: 9)));
    await sync();
    rows('changed', now.subtract(const Duration(days: 2)));
    f.server.answer = (r) async =>
        const {'trackers', 'tracker_entries'}.contains(r.url.pathSegments.last)
        ? SyncMemoryServer.refuse(r, 'LS401', 400)
        : null;
    await sync();
    expect(f.status, 'error');
    expect(f.meta['lastSyncError'], 'auth');
    expect(held(), ['first', 'first']);
    f.server.answer = null;
    await sync();
    expect(held(), ['changed', 'changed']);
  });
}
