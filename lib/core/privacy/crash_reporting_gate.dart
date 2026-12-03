import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';

/// Çökme raporu şu an gönderilebilir mi (R3, LIFE-155): yerel bayrak AÇIK
/// **ve** güncel metne bağlı R3 rızası kayıtlı olmalı. Biri yoksa ya da
/// okunamıyorsa KAPALI. Sentry kancaları, açılış ve ayar ekranı aynı kapıyı
/// kullanır.
bool crashReportingAllowed() =>
    HiveService.readCrashReportingEnabled() &&
    ConsentLocal.crashReportingConsented();
