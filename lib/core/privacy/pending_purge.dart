import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:shared_preferences/shared_preferences.dart';

/// Tamamlanamayan hesap rıza silmelerinin yeniden deneme kuyruğu (LIFE-232).
///
/// Silme yapılamadığında (ör. `secure_settings` kutusu kapalı/okunamıyor) hesap
/// kimliği düz SharedPreferences'a YAZILMAZ: yalnız onun özeti (SHA-256) tutulur.
/// Sonraki açılışta kutu açılınca, kayıtta bilinen hesaplardan özeti eşleşen
/// silinir ve kuyruktan çıkar. Özet geri çevrilemez; kuyruk silinen hesabın
/// kimliğini sızdırmaz.
abstract final class PendingPurgeQueue {
  static const key = 'consent.purge_pending.v1';

  /// Testler değiştirir.
  @visibleForTesting
  static Future<SharedPreferences> Function() prefs =
      SharedPreferences.getInstance;

  static String digest(String account) =>
      sha256.convert(utf8.encode('lifeos.consent.purge:$account')).toString();

  /// Girdi biçimi: `<özet>@<kuyruğa alınma anı, UTC ms>`. Eski biçim (damgasız,
  /// yalnız `<özet>`) okunur: damgası null sayılır.
  static const _sep = '@';

  static (String, DateTime?) _parse(String entry) {
    final i = entry.indexOf(_sep);
    if (i < 0) return (entry, null);
    final ms = int.tryParse(entry.substring(i + 1));
    return (
      entry.substring(0, i),
      ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true),
    );
  }

  static String _entry(String d, DateTime? at) =>
      at == null ? d : '$d$_sep${at.toUtc().millisecondsSinceEpoch}';

  /// [account] için silme beklediğini, kuyruğa alındığı an [at] ile kalıcı
  /// yazar (yeniden denemede yalnız bu andan ESKİ olaylar silinir). Aynı hesap
  /// zaten kuyruktaysa İLK damga korunur. `false`: yazılamadı (kalan sınır: bu
  /// süreçte yeniden deneme kaybolur, çağıran yine "silindi" demez).
  static Future<bool> add(String account, {DateTime? at}) async {
    if (account.isEmpty) return false;
    try {
      final p = await prefs();
      final d = digest(account);
      final all = <String>[
        for (final e in p.getStringList(key) ?? const <String>[])
          if (_parse(e).$1 != d) e,
      ];
      final existing = [
        for (final e in p.getStringList(key) ?? const <String>[])
          if (_parse(e).$1 == d) e,
      ];
      all.add(existing.isNotEmpty ? existing.first : _entry(d, at));
      return await p.setStringList(key, all..sort());
    } catch (_) {
      return false;
    }
  }

  /// Bekleyen özetler ve damgaları (eski biçimli girdinin damgası null).
  /// Okunamazsa boş (yeniden deneme yapılacak bir şey bilinmez).
  static Future<Map<String, DateTime?>> pendingStamps() async {
    try {
      final p = await prefs();
      return {
        for (final e in p.getStringList(key) ?? const <String>[])
          _parse(e).$1: _parse(e).$2,
      };
    } catch (_) {
      return {};
    }
  }

  /// Bekleyen özetler.
  static Future<Set<String>> pending() async =>
      (await pendingStamps()).keys.toSet();

  static Future<void> remove(String digestValue) async {
    try {
      final p = await prefs();
      final all = [
        for (final e in p.getStringList(key) ?? const <String>[])
          if (_parse(e).$1 != digestValue) e,
      ];
      if (all.isEmpty) {
        await p.remove(key);
      } else {
        await p.setStringList(key, all..sort());
      }
    } catch (_) {}
  }
}
