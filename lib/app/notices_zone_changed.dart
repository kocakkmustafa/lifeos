import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:lifeos/core/services/routine_notification_service.dart';

/// L2-104 — Android tells the app that the phone changed its time zone, also
/// while it is closed. `changed`: the open app plans again. `done`: the work
/// of [noticesAfterZoneChange] is over. iOS has no such call.
const MethodChannel kNoticeZoneChannel = MethodChannel('lifeos.notice.zone');

/// Started by `ZoneChangedReceiver` in an engine of its own while the app is
/// closed. Opens no database and reads no record.
@pragma('vm:entry-point')
Future<void> noticesAfterZoneChange() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  try {
    await AwesomeRoutineNotificationService.movePlanned();
  } catch (e) {
    debugPrint(
      'noticesAfterZoneChange: left to the next start: '
      '${e.runtimeType}',
    );
  }
  await kNoticeZoneChannel.invokeMethod<void>('done');
}

/// Started by the same receiver after an update replaced the closed app.
@pragma('vm:entry-point')
Future<void> noticesAfterUpdate() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  try {
    await AwesomeRoutineNotificationService.listenAfterUpdate();
  } catch (e) {
    debugPrint('noticesAfterUpdate: left to the next start: ${e.runtimeType}');
  }
  await kNoticeZoneChannel.invokeMethod<void>('done');
}
