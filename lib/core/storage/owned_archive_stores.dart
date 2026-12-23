import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/storage/personal_boxes.dart';

/// Personal records without a screen today. They keep their owner, so the
/// export and the account deletion treat them like all others.
abstract final class OwnedArchiveStores {
  static const names = <String>{
    mealsBox,
    nutritionGoalsBox,
    captureEventsBox,
    healthBaselinesBox,
    vehiclesBox,
    PersonalBoxes.legacyDaily,
    eventsBox,
    snapshotsBox,
  };

  static final List<OwnedBox<dynamic>> all = [
    meals,
    nutritionGoals,
    captureEvents,
    healthBaselines,
    vehicles,
    legacyDaily,
    events,
    snapshots,
  ];

  static const String mealsBox = 'nutrition_meal_entries';
  static const String nutritionGoalsBox = 'nutrition_daily_goals';
  static const String captureEventsBox = 'l3_capture_events';
  static const String healthBaselinesBox = 'health_baselines_rolling';
  static const String vehiclesBox = 'vehicles_data';
  static const String eventsBox = 'lifeos_events';
  static const String snapshotsBox = 'lifeos_snapshots';

  static ({E joined, bool whole}) _ownFirst<E>(E own, E bare) =>
      (joined: own, whole: false);

  static final meals = OwnedBox<Map>(
    mealsBox,
    openEncrypted: () => EncryptedBoxOpener.open<Map>(mealsBox),
    claimUnit: 'meals',
    combine: _ownFirst,
  );
  static final nutritionGoals = OwnedBox<Map>(
    nutritionGoalsBox,
    openEncrypted: () => EncryptedBoxOpener.open<Map>(nutritionGoalsBox),
    claimUnit: 'nutritionGoals',
    combine: _ownFirst,
  );

  /// Keys were running numbers in earlier installs.
  static final captureEvents = OwnedBox<dynamic>(
    captureEventsBox,
    openEncrypted: () => EncryptedBoxOpener.open<dynamic>(captureEventsBox),
    claimUnit: 'captureEvents',
    combine: _ownFirst,
  );
  static final healthBaselines = OwnedBox<dynamic>(
    healthBaselinesBox,
    openEncrypted: () => EncryptedBoxOpener.open<dynamic>(healthBaselinesBox),
    claimUnit: 'healthBaselines',
    combine: _ownFirst,
  );
  static final vehicles = OwnedBox<Map>(
    vehiclesBox,
    openEncrypted: () => EncryptedBoxOpener.open<Map>(vehiclesBox),
    claimUnit: 'vehicles',
    combine: _ownFirst,
  );
  static final legacyDaily = OwnedBox<Map>(
    PersonalBoxes.legacyDaily,
    openEncrypted: () => PersonalBoxes.open(PersonalBoxes.legacyDaily),
    claimUnit: 'legacyDaily',
    combine: _ownFirst,
  );

  /// The two boxes of JSON texts are open from the start, without a key.
  static final events = OwnedBox<String>(
    eventsBox,
    openEncrypted: () => Hive.openBox<String>(eventsBox),
    claimUnit: 'events',
    combine: _ownFirst,
  );
  static final snapshots = OwnedBox<String>(
    snapshotsBox,
    openEncrypted: () => Hive.openBox<String>(snapshotsBox),
    claimUnit: 'snapshots',
    combine: _ownFirst,
  );
}
