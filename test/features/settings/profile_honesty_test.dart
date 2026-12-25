import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Profil ekranı — canlı denetimde (2026-08-13) bulunan iki kusurun kapısı.
///
/// 1) Kronik hastalık çipleri sabit TÜRKÇE metindi ve Hive'a AYNEN yazılıyordu
///    ('Diyabet', 'Astim', 'Diger'…). 9 dilde yanlış dil; üstelik diakritikler
///    bozuk olduğu için Türkçede de yanlıştı. Depoya lokalize metin yazmak
///    L4'ün açık dersinin ihlaliydi.
/// 2) "Dil" ve "Tema" segment kontrolleri tamamen ÖLÜYDÜ: yalnız widget
///    state'ini değiştiriyorlardı, `_handleSave()` onları kaydetmiyordu bile,
///    ardından koşulsuz "Profil güncellendi" başarı mesajı çıkıyordu.
///    (`honesty_fake_save_test` bunu yakalayamaz: ekran GERÇEK bir persistence
///    çağrısı yapıyor, sadece iki alanı düşürüyordu — DEFTER L-033(b) sınırı.)
/// Yorumları söker. DEFTER L-024'ün dersi: metin tabanlı bir kapı, düzeltmenin
/// KENDİ tarihsel açıklamasına takılır — "artık 'Diyabet' yazmıyoruz" diyen bir
/// yorum satırı, "'Diyabet' geçmesin" kuralını kırar. Kapı KOD'a bakmalı.
String _stripComments(String src) {
  final withoutBlocks = src.replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '');
  return withoutBlocks
      .split('\n')
      .map((line) {
        final trimmed = line.trimLeft();
        if (trimmed.startsWith('///') || trimmed.startsWith('//')) return '';
        return line;
      })
      .join('\n');
}

void main() {
  final source = _stripComments(
    File('lib/features/settings/user_profile_screen.dart').readAsStringSync(),
  );

  group('kronik hastalıklar kararlı anahtar olarak saklanır', () {
    test('seçenek listesi Türkçe GÖRÜNEN metin içermez', () {
      for (final leaked in [
        "'Diyabet'",
        "'Hipertansiyon'",
        "'Astim'",
        "'Astım'",
        "'Kalp'",
        "'Tiroid'",
        "'Diger'",
        "'Diğer'",
      ]) {
        expect(
          source.contains(leaked),
          isFalse,
          reason: '$leaked depoya yazılan lokalize metin olurdu',
        );
      }
    });

    test('kararlı anahtarlar kullanılır', () {
      for (final key in [
        "'diabetes'",
        "'hypertension'",
        "'asthma'",
        "'heart'",
        "'thyroid'",
        "'other'",
      ]) {
        expect(source.contains(key), isTrue, reason: '$key bulunmalı');
      }
    });

    test('etiketler l10n üzerinden çözülür', () {
      expect(source.contains('l10n.profileChronicDiabetes'), isTrue);
      expect(source.contains('l10n.profileChronicOther'), isTrue);
    });

    test('eski Türkçe kayıtlar için GÖÇ yolu vardır', () {
      // Göç olmasaydı mevcut kullanıcıların kayıtlı hastalıkları hiçbir çiple
      // eşleşmez, ekran boş görünür ve ilk kaydetmede SAĞLIK VERİSİ silinirdi.
      expect(source.contains('_normalizeChronicKey'), isTrue);
      expect(
        source.contains("case 'diyabet':"),
        isTrue,
        reason: 'Eski Türkçe değerler tanınmalı',
      );
      expect(
        source.contains('_normalizeChronicKey(e.toString())'),
        isTrue,
        reason: 'Göç, profili YÜKLERKEN uygulanmalı',
      );
    });
  });

  group('ölü Dil/Tema kontrolleri geri gelmemeli', () {
    test('sabit TR/EN ve Dark/Light/System segmentleri yok', () {
      expect(
        source.contains("['TR', 'EN']"),
        isFalse,
        reason: 'Dil seçici kaydedilmiyordu ve uygulanabilir de değildi',
      );
      expect(
        source.contains("['Dark', 'Light', 'System']"),
        isFalse,
        reason: 'app.dart themeMode: ThemeMode.light olarak SABİT',
      );
    });

    test('ilgili ölü state alanları kaldırıldı', () {
      expect(source.contains("String _language"), isFalse);
      expect(source.contains("String _theme"), isFalse);
    });
  });

  group('kaydetme dürüstlüğü', () {
    test('_handleSave gerçekten Hive\'a yazar', () {
      expect(source.contains('HiveService.writeUserProfile'), isTrue);
    });

    test('ekranda gösterilen HER kontrolün karşılığı kaydedilir', () {
      // Kaydedilen alan seti ile ekrandaki alanlar birbirini tutmalı; bir
      // kontrol eklenip `_handleSave`'e yazılmazsa bu test onu yakalamaz ama
      // en azından bilinen dokuz alanın düşmediğini kilitler.
      for (final field in [
        "'name'",
        "'email'",
        "'birthDate'",
        "'gender'",
        "'heightCm'",
        "'weightKg'",
        "'bloodType'",
        "'chronicDiseases'",
        "'allergies'",
      ]) {
        expect(
          source.contains(field),
          isTrue,
          reason: '$field kaydedilen alanlar arasında olmalı',
        );
      }
    });
  });

  group('hedefler: gösterilen alan GERÇEKTEN kaydedilir', () {
    test('kaydedilmeyen beş hedef alanı ekrandan kaldırıldı', () {
      // Altı hedef alanı da düzenlenebilirdi, hiçbiri `_handleSave`'e
      // girmiyordu, ardından yeşil "Profil güncellendi" mesajı çıkıyordu.
      for (final dead in [
        '_calorieGoalController',
        '_sleepGoalController',
        '_exerciseGoalController',
        '_savingsGoalController',
        '_readingGoalController',
      ]) {
        expect(
          source.contains(dead),
          isFalse,
          reason: '$dead lib içinde okuyucusu olmayan ölü bir hedefti',
        );
      }
    });

    test('kalan su hedefi KANONİK tek-yazar yoluna bağlıdır', () {
      expect(source.contains('_waterGoalController'), isTrue);
      expect(
        source.contains('setHydrationGoalMl(ref,'),
        isTrue,
        reason: 'Hem diski hem provider state\'ini güncelleyen tek yol budur',
      );
      expect(
        source.contains('HiveService.readHydrationGoalMl()'),
        isTrue,
        reason: 'Alan kanonik depodan doldurulmalı, sabit varsayılanla değil',
      );
    });

    test('geçersiz su hedefi sessizce 0 yazmaz', () {
      expect(source.contains('waterGoal != null && waterGoal > 0'), isTrue);
    });
  });

  group('avatar uydurma baş harf göstermez', () {
    test("ad boşken sabit 'K' basılmaz", () {
      expect(source.contains(": 'K',"), isFalse);
      expect(source.contains('Icons.person_outline_rounded'), isTrue);
    });
  });

  group('placeholder metni çevrilebilir', () {
    test("sabit 'Sec...' kalmadı", () {
      expect(
        source.contains("'Sec...'"),
        isFalse,
        reason: "Hem İngilizcede yanlış hem Türkçede diakritiksizdi",
      );
      expect(source.contains('l10n.profileFieldSelectPlaceholder'), isTrue);
    });

    test('boş-alan rengi metin karşılaştırmasına değil bayrağa bağlı', () {
      // Eskiden `value == 'Sec...'` ile anlaşılıyordu; metin çevrilir
      // çevrilmez o karşılaştırma sessizce bozulurdu.
      expect(source.contains("value == 'Sec...'"), isFalse);
      expect(source.contains('isPlaceholder'), isTrue);
    });
  });
}
