import 'package:flutter/widgets.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/storage/hive_service.dart';

/// Context-free notification/widget readers follow the stored UI override.
/// An unopened store follows the full ordered device preference list. This
/// never initializes storage or persists an implicit system selection.
Locale storedOrDeviceLocale(List<Locale> deviceLocales) {
  final stored = AppLocale.fromStoredTag(
    HiveService.readAppMeta()?['uiLocaleTag'],
  );
  return AppLocale.resolve(
    stored == null ? deviceLocales : [stored],
    AppLocale.supported,
  );
}
