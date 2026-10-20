import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/storage/hive_service.dart';

@immutable
class LocalePreferences {
  const LocalePreferences({this.locale, this.isLoaded = true});
  final Locale? locale;
  final bool isLoaded;

  factory LocalePreferences.fromMeta(Map<String, dynamic>? meta) =>
      LocalePreferences(locale: AppLocale.fromStoredTag(meta?['uiLocaleTag']));
}

final localePreferencesProvider =
    StateNotifierProvider<LocaleController, LocalePreferences>(
      (ref) => LocaleController(),
    );

class LocaleController extends StateNotifier<LocalePreferences> {
  LocaleController({
    LocalePreferences? initial,
    LocalePreferences Function()? read,
    Future<void> Function(LocalePreferences)? persist,
  }) : _read = read ?? _readStored,
       _persist = persist ?? _save,
       super(initial ?? const LocalePreferences(isLoaded: false));

  final LocalePreferences Function() _read;
  final Future<void> Function(LocalePreferences) _persist;
  bool _saving = false;

  static LocalePreferences _readStored() {
    if (!HiveService.isInitialized) {
      throw StateError('Locale storage is not initialized.');
    }
    return LocalePreferences.fromMeta(HiveService.readAppMeta());
  }

  /// BootScreen owns the first read after Hive initialization/migrations.
  bool hydrateFromStorage() {
    if (!mounted) return false;
    if (state.isLoaded) return true;
    try {
      final value = _read();
      if (!value.isLoaded) return false;
      state = value;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Recompute context-free localized readers after an OS locale change.
  /// This never persists an implicit system choice or opens storage.
  void refreshDeviceLocale() {
    if (mounted) {
      state = LocalePreferences(locale: state.locale, isLoaded: state.isLoaded);
    }
  }

  static Future<void> _save(LocalePreferences value) async {
    final latest = HiveService.readAppMeta() ?? {};
    await HiveService.writeAppMeta({
      ...latest,
      'uiLocaleTag': value.locale?.toLanguageTag(),
    });
  }

  Future<bool> select(String? tag) async {
    if (!mounted || !state.isLoaded || _saving) return false;
    final locale = AppLocale.fromStoredTag(tag);
    if (tag != null && locale == null) return false;
    _saving = true;
    final next = LocalePreferences(locale: locale);
    try {
      await _persist(next);
      if (mounted) state = next;
      return true;
    } catch (_) {
      return false;
    } finally {
      _saving = false;
    }
  }
}
