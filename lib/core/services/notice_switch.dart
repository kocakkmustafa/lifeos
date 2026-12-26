import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/notice_store.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';

/// L2-104 — the one switch for every notice of the app; on until the person
/// switches it off. Off cancels what is planned and nothing plans again.
/// On asks the system for the permission and plans at once.
class NoticeSwitch extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async =>
      !NoticeStore.isOff(await SharedPreferences.getInstance());

  /// False: switched on, but the phone does not allow notices.
  Future<bool> set({required bool on}) async {
    final prefs = await SharedPreferences.getInstance();
    await NoticeStore.setOff(prefs, off: !on);
    state = AsyncData(on);
    final notices = ref.read(routineNotificationServiceProvider);
    final allowed = !on || await notices.init();
    // A second tap may have come while the system asked.
    await notices.rehydrateAll();
    return allowed;
  }
}

final noticeSwitchProvider = AsyncNotifierProvider<NoticeSwitch, bool>(
  NoticeSwitch.new,
  retry: (_, _) => null,
);
