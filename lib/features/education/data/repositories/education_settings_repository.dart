import 'package:lifeos/features/education/domain/entities/education_settings.dart';
import 'package:lifeos/features/education/data/models/education_settings_model.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/owned_view.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// Single-document settings for Education module.
class EducationSettingsRepository {
  final _lifetime = PrivateDataLifetime();
  static const String boxName = OwnedRecordStores.educationSettingsBox;
  static const String _key = 'settings';

  /// The records of the account this repository was made for.
  final _view = OwnedRecordStores.educationSettings.view(
    ScopeService.currentScope(),
  );

  Future<OwnedView<Map>> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<OwnedView<Map>> _ensureBoxOpen() async {
    _lifetime.checkCurrent();
    await _view.open();
    _lifetime.checkCurrent();
    return _view;
  }

  Future<EducationSettings> get() => _lifetime.run(() async {
    final box = await _ensureBoxOpen();
    final raw = box.get(_key);
    if (raw == null) return const EducationSettings();
    try {
      return settingsFromJson(Map<String, dynamic>.from(raw));
    } catch (_) {
      return const EducationSettings();
    }
  });

  Future<void> save(EducationSettings s) => _lifetime.run(() async {
    final box = await _ensureBoxOpen();
    await box.put(_key, settingsToJson(s));
  });
}
