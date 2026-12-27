/// L2-085 — the owner's correction rules, kept in the personal meta of its
/// scope (key [correctionRulesKey], encrypted box `app_meta_personal`):
/// another account on the same phone reads only its own, a deleted account
/// takes its rules with it, export and backup carry them like the other
/// personal keys.
library;

import 'package:hive_ce/hive.dart';
import 'package:lifeos/application/story/correction_learning.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/data/story/story_origin_memory.dart' show storyScopeOf;
import 'package:lifeos/domain/story/correction_rule.dart';

/// Personal meta key. Value: one flat map, rule id -> rule JSON.
const String correctionRulesKey = 'correction_rules';

/// Changes run one after another (read, change, write), so two quick taps
/// never lose one.
class PersonalMetaCorrectionRuleStore implements CorrectionRuleStore {
  const PersonalMetaCorrectionRuleStore({
    this.read = PersonalMetaBox.read,
    this.write = PersonalMetaBox.write,
    this.isOpen = _boxOpen,
    this.ensureOpen = PersonalMetaBox.ensureOpen,
  });

  /// [PersonalMetaBox.read]; tests give their own.
  final Map<String, dynamic> Function({String? scope}) read;

  /// [PersonalMetaBox.write]; tests give their own.
  final Future<void> Function(Map<String, dynamic> data, {String? scope}) write;

  /// Closed, a read gives nothing and a write would replace every rule: no
  /// change runs then.
  final bool Function() isOpen;

  /// Asked when the box is closed; false = it does not open now.
  final Future<bool> Function() ensureOpen;

  static bool _boxOpen() => Hive.isBoxOpen(PersonalMetaBox.boxName);

  static Future<void> _queue = Future<void>.value();

  Map<String, Object?> _stored(String scope) {
    final raw = read(scope: scope)[correctionRulesKey];
    return raw is Map
        ? {for (final e in raw.entries) '${e.key}': e.value}
        : <String, Object?>{};
  }

  @override
  Future<List<CorrectionRule>> rules(String ownerRef) async {
    await _queue; // a change in flight is read after it stands
    if (!isOpen() && !await ensureOpen()) return const [];
    return [
      for (final v in _stored(storyScopeOf(ownerRef)).values)
        if (CorrectionRule.fromJson(v) case final r?)
          if (r.ownerRef == ownerRef) r,
    ];
  }

  @override
  Future<void> put(CorrectionRule rule) =>
      _change(rule.ownerRef, (rows) => rows[rule.id] = rule.toJson());

  @override
  Future<void> remove(String ownerRef, String ruleId) =>
      _change(ownerRef, (rows) => rows.remove(ruleId));

  Future<void> _change(String ownerRef, void Function(Map<String, Object?>) f) {
    final scope = storyScopeOf(ownerRef);
    final done = _queue.then((_) async {
      if (!isOpen() && !await ensureOpen()) {
        throw StateError('Personal meta box is not open.');
      }
      final rows = _stored(scope);
      f(rows);
      await write({correctionRulesKey: rows}, scope: scope);
    });
    // The queue goes on after a failure; the caller sees the failure.
    _queue = done.then<void>((_) {}, onError: (Object _) {});
    return done;
  }
}
