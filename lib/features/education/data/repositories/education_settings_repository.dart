import 'package:hive_ce/hive.dart';
import 'package:lifeos/features/education/domain/entities/education_settings.dart';
import 'package:lifeos/features/education/data/models/education_settings_model.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';

/// Single-document settings for Education module.
class EducationSettingsRepository {
  final _lifetime = PrivateDataLifetime();
  static const String boxName = 'education_settings';
  static const String _key = 'settings';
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
