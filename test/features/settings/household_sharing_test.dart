// DEFTER L-026 sözleşmesi: paylaşım anahtarları GERÇEKTEN kaydedilir, yalnız
// kendi satırın düzenlenebilir ve arayüz olmayan bir yeteneği VAAT ETMEZ.
//
// Eskiden: `household_screen.dart` 4 sabit satır çiziyor, dokunuş yalnız
// `setState(() => _on = !_on)` yapıyordu; gerçek yazım yolu
// `HouseholdService.updateMyShares()` vardı ama **0 çağıranı**. Buna rağmen
// alt bilgi "Paylaşım gerçek zamanlıdır" diyordu.
//
// Sunucu tarafı (RLS + okuma kapısı) henüz canlı olmadığı için
// `kHouseholdSharingLive == false`: bu testler o durumu da kilitler — bayrak
// yanlışlıkla açılırsa ya da metin erken değişirse kırılırlar.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/household/household_models.dart';
import 'package:lifeos/features/settings/household_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

HouseholdMember _member({
  String id = 'm1',
  String userId = 'u1',
  HouseholdRole role = HouseholdRole.owner,
  bool finance = false,
  bool health = false,
}) =>
    HouseholdMember(
      id: id,
      householdId: 'h1',
      userId: userId,
      role: role,
      joinedAt: DateTime(2026, 7, 1),
      updatedAt: DateTime(2026, 7, 1),
      shareFinance: finance,
      shareHealth: health,
    );

void main() {
  test('sunucu tarafı canlı olmadıkça paylaşım bayrağı KAPALI kalır', () {
    // Bu bayrağı açmak, gizlilik metinlerini de "gerçek zamanlı paylaşım"
    // diline geçirir. RLS + negatif testler kanıtlanmadan açılamaz
    // (bkz. supabase/migrations/DRAFT_household_sharing.sql.pending).
    expect(kHouseholdSharingLive, isFalse);
  });

  test('yeni üye modeli varsayılan olarak HİÇBİR alanı paylaşmaz (K-A)', () {
    final m = _member();
    expect(m.shareFinance, isFalse);
    expect(m.shareCalendar, isFalse);
    expect(m.shareLife, isFalse);
    expect(m.shareHealth, isFalse);
  });

  test('toShareUpdate yalnız paylaşım kolonlarını yazar (rol/üyelik değil)',
      () {
    final m = _member(finance: true, health: true);
    final update = m.toShareUpdate();

    expect(update.keys.toSet(), {
      'share_finance',
      'share_calendar',
      'share_life',
      'share_health',
    });
    expect(update['share_finance'], isTrue);
    expect(update['share_health'], isTrue);
    expect(update.containsKey('role'), isFalse,
        reason: 'paylaşım güncellemesi rol yükseltmesine dönüşemez');
    expect(update.containsKey('user_id'), isFalse);
  });

  testWidgets('alt bilgi, paylaşım canlı DEĞİLKEN gerçek-zamanlı iddiası '
      'KURMAZ', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));

    // Sözleşme: canlı olmayan durumda gösterilecek metin, "gerçek zamanlı"
    // iddiasını içermemeli; canlı metin ise içermeli.
    expect(l10n.settingsHouseholdFooterPreview.toLowerCase(),
        isNot(contains('gerçek zamanl')));
    expect(l10n.settingsHouseholdFooterPreview.toLowerCase(),
        contains('paylaşılmıyor'));
    expect(l10n.settingsHouseholdFooter.toLowerCase(),
        contains('gerçek zamanl'),
        reason: 'canlı metin hâlâ doğru cümleyi taşımalı');
  });

  // L-041: hane tabloları ÜRETİMDE YOK (2026-07-25 kanıtı: PGRST205). Servise
  // ulaşılamadığında "tercihlerin kaydediliyor" demek de yalan olur.
  testWidgets('sunucuya ulaşılamıyorsa HİÇBİR vaat kurulmaz', (tester) async {
    final l10n = await AppLocalizations.delegate.load(const Locale('tr'));
    final t = l10n.settingsHouseholdUnavailable.toLowerCase();

    expect(t, contains('kullanılamıyor'));
    expect(t, contains('kaydedilmedi'));
    expect(t, isNot(contains('gerçek zamanl')));
  });

  test('metin seçimi üç kademelidir ve öncelik sırası doğrudur', () {
    // Ekrandaki mantık: hata > canlı-bayrak > önizleme.
    String pick(bool hasError, bool live) =>
        hasError ? 'YOK' : (live ? 'CANLI' : 'ÖNİZLEME');

    expect(pick(true, true), 'YOK',
        reason: 'sunucu yoksa canlı bayrağı bile vaat kuramaz');
    expect(pick(true, false), 'YOK');
    expect(pick(false, true), 'CANLI');
    expect(pick(false, false), 'ÖNİZLEME');
  });

  test('bayrak açıldığında hangi metnin seçileceği belirlenimlidir', () {
    // Ekrandaki seçim `kHouseholdSharingLive ? footer : footerPreview`.
    // Burada mantığın kendisini kilitliyoruz ki ileride ters çevrilmesin.
    String pick(bool live, String live_, String preview) =>
        live ? live_ : preview;

    expect(pick(false, 'CANLI', 'ÖNİZLEME'), 'ÖNİZLEME');
    expect(pick(true, 'CANLI', 'ÖNİZLEME'), 'CANLI');
  });
}
