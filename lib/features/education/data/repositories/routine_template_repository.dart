import 'package:flutter/foundation.dart';
import 'package:lifeos/features/education/domain/entities/routine_template.dart';
import 'package:lifeos/features/education/data/models/routine_template_model.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/owned_view.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// CRUD for weekly routine templates.
/// Uses Hive box education_routine_templates.
class RoutineTemplateRepository {
  final _lifetime = PrivateDataLifetime();
  static const String boxName = OwnedRecordStores.routineTemplatesBox;
  static const String activeTemplateIdKey = '_activeTemplateId';

  /// The records of the account this repository was made for.
  final _view = OwnedRecordStores.routineTemplates.view(
    ScopeService.currentScope(),
  );

  Future<OwnedView<Map>> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<OwnedView<Map>> _ensureBoxOpen() async {
    _lifetime.checkCurrent();
    await _view.open();
    _lifetime.checkCurrent();
    return _view;
  }

  bool get isReady => _lifetime.isCurrent && _view.isOpen;

  OwnedView<Map> get _box {
    _lifetime.checkCurrent();
    return _view;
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
