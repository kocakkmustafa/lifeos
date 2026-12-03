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

  /// [account] için silme beklediğini kalıcı yazar. `false`: yazılamadı (kalan
  /// sınır: bu süreçte yeniden deneme kaybolur, çağıran yine "silindi" demez).
  static Future<bool> add(String account) async {
    if (account.isEmpty) return false;
    try {
      final p = await prefs();
      final all = {...?p.getStringList(key), digest(account)};
      return await p.setStringList(key, all.toList()..sort());
    } catch (_) {
      return false;
    }
  }

  /// Bekleyen özetler. Okunamazsa boş (yeniden deneme yapılacak bir şey bilinmez).
  static Future<Set<String>> pending() async {
    try {
      final p = await prefs();
      return {...?p.getStringList(key)};
    } catch (_) {
      return {};
    }
  }

  static Future<void> remove(String digestValue) async {
    try {
      final p = await prefs();
      final all = {...?p.getStringList(key)}..remove(digestValue);
      if (all.isEmpty) {
        await p.remove(key);
      } else {
        await p.setStringList(key, all.toList()..sort());
      }
    } catch (_) {}
  }
}
