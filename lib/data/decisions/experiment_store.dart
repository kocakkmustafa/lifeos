/// L2-224a — the personal experiment the owner started and agreed to,
/// stored per owner in the personal meta of the owner's scope (encrypted box
/// `app_meta_personal`). Only names of the app's closed list, the start day
/// and the consent are kept; absent, unreadable, no consent or a closed box
/// all mean no experiment.
library;

import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/decisions/experiment.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';

/// Personal meta key. Value: [ExperimentPlan.toStored], or an empty map
/// once the person stopped.
const String experimentsKey = 'experiments';

class ExperimentStore {
  const ExperimentStore({
    this.read = PersonalMetaBox.read,
    this.write = PersonalMetaBox.write,
    this.isOpen = _boxOpen,
    this.ensureOpen = PersonalMetaBox.ensureOpen,
  });

  /// [PersonalMetaBox.read]; tests give their own.
  final Map<String, dynamic> Function({String? scope}) read;

  /// [PersonalMetaBox.write]; tests give their own.
  final Future<void> Function(Map<String, dynamic> data, {String? scope}) write;

  /// Whether the box is open; closed = no experiment.
  final bool Function() isOpen;

  /// Before a stop: it needs no earlier reading, so a closed box is opened
  /// first and the stop is never refused as unread.
  final Future<bool> Function() ensureOpen;

  static bool _boxOpen() => Hive.isBoxOpen(PersonalMetaBox.boxName);

  /// The experiment of the owner of [scope], or null. Never throws.
  ExperimentPlan? current({required String scope}) {
    try {
      if (!isOpen()) return null;
      return ExperimentPlan.fromStored(read(scope: scope)[experimentsKey]);
    } catch (_) {
      return null;
    }
  }

  /// Starts [plan] for the owner of [scope]; the person agreed before this
  /// is called. Throws (nothing kept) without the data key.
  Future<void> start(ExperimentPlan plan, {required String scope}) =>
      write({experimentsKey: plan.toStored()}, scope: scope);

  /// Stops the experiment of [scope]: nothing of it is kept.
  Future<void> stop({required String scope}) async {
    if (!isOpen()) await ensureOpen();
    await write({experimentsKey: const <String, Object>{}}, scope: scope);
  }
}
