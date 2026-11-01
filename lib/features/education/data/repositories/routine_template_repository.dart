import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/features/education/domain/entities/routine_template.dart';
import 'package:lifeos/features/education/data/models/routine_template_model.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// CRUD for weekly routine templates.
/// Uses Hive box education_routine_templates.
class RoutineTemplateRepository {
  final _lifetime = PrivateDataLifetime();
  static const String boxName = 'education_routine_templates';
  static const String activeTemplateIdKey = '_activeTemplateId';
  Box<Map>? _boxCache;

  Future<Box<Map>> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<Box<Map>> _ensureBoxOpen() async {
    _lifetime.checkCurrent();
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) {
      _boxCache = Hive.box<Map>(boxName);
    } else {
      _boxCache = await EncryptedBoxOpener.open<Map>(boxName);
      _lifetime.checkCurrent();
    }
    return _boxCache!;
  }

  bool get isReady =>
      _lifetime.isCurrent &&
      ((_boxCache != null && _boxCache!.isOpen) || Hive.isBoxOpen(boxName));

  Box<Map> get _box {
    _lifetime.checkCurrent();
    if (_boxCache != null && _boxCache!.isOpen) return _boxCache!;
    if (Hive.isBoxOpen(boxName)) return Hive.box<Map>(boxName);
    throw HiveError('Box $boxName not open. Call ensureBoxOpen() first.');
  }

  Future<WeeklyRoutineTemplate> save(WeeklyRoutineTemplate template) =>
      _lifetime.run(() async {
        final box = await _ensureBoxOpen();
        await box.put(template.id, templateToJson(template));
        return template;
      });

  Future<void> setActiveTemplateId(String? id) => _lifetime.run(() async {
    final box = await _ensureBoxOpen();
    await box.put(activeTemplateIdKey, <String, dynamic>{'id': id});
  });

  String? getActiveTemplateId() {
    if (!isReady) return null;
    final v = _box.get(activeTemplateIdKey);
    if (v is! Map) return null;
    final id = v['id'];
    return id is String ? id : null;
  }

  WeeklyRoutineTemplate? getActiveTemplate() {
    final id = getActiveTemplateId();
    if (id == null) return null;
    return get(id);
  }

  WeeklyRoutineTemplate? get(String id) {
    if (!isReady) return null;
    final raw = _box.get(id);
    if (raw == null) return null;
    try {
      return templateFromJson(Map<String, dynamic>.from(raw));
    } catch (_) {
      return null;
    }
  }

  List<WeeklyRoutineTemplate> listAll() {
    if (!isReady) return [];
    final list = <WeeklyRoutineTemplate>[];
    for (final key in _box.keys) {
      if (key == activeTemplateIdKey) continue;
      final raw = _box.get(key);
      if (raw == null) continue;
      try {
        list.add(templateFromJson(Map<String, dynamic>.from(raw)));
      } catch (e) {
        debugPrint('RoutineTemplateRepo: corrupt $key: $e');
      }
    }
    return list;
  }

  Future<void> delete(String id) => _lifetime.run(() async {
    final box = await _ensureBoxOpen();
    await box.delete(id);
    if (getActiveTemplateId() == id) {
      _lifetime.checkCurrent();
      await box.delete(activeTemplateIdKey);
    }
  });
}
