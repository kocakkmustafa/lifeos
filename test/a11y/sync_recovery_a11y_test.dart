// LIFE-197 / LIFE-200: kurtarma kodu, eşli cihaz ve eşitleme seçimi ekranları:
// açık ve koyu temada dokunma hedefi (48 dp), etiket, metin karşıtlığı; 2x metin
// ölçeğinde taşma yok; seçim kartları ekran okuyucuya tek seçenek olarak okunur.
import 'dart:ui' show CheckedState;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/sync_recovery/presentation/paired_device_screens.dart';
import 'package:lifeos/features/sync_recovery/presentation/recovery_code_restore_screen.dart';
import 'package:lifeos/features/sync_recovery/presentation/recovery_code_setup_screen.dart';
import 'package:lifeos/features/sync_recovery/presentation/sync_choice_screen.dart';
import 'package:lifeos/features/sync_recovery/presentation/sync_recovery_ui_contract.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../features/sync_recovery/fake_sync_recovery_ui_service.dart';

const _boyut = Size(390, 844);

Widget _uygulama(Widget home, Brightness b, double olcek) => ProviderScope(
  overrides: [
    syncRecoveryUiServiceProvider.overrideWithValue(
      FakeSyncRecoveryUiService(),
    ),
  ],
  child: MaterialApp(
    theme: buildAppTheme(brightness: b),
    locale: const Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(olcek)),
      child: child!,
    ),
    home: home,
  ),
);

typedef _Pompa = Future<void> Function(WidgetTester t, Brightness b, double o);

Future<void> _ac(WidgetTester t, Widget home, Brightness b, double o) async {
  t.view.physicalSize = _boyut;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(_uygulama(home, b, o));
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

final _ekranlar = <String, _Pompa>{
  'Eşitleme seçimi': (t, b, o) =>
      _ac(t, const SyncChoiceScreen(initial: SyncChoice.encrypted), b, o),
  'Kurtarma kodu gösterme': (t, b, o) =>
      _ac(t, const RecoveryCodeSetupScreen(), b, o),
  'Kodla açma': (t, b, o) => _ac(t, const RecoveryCodeRestoreScreen(), b, o),
  'Yeni cihaz eşleme': (t, b, o) => _ac(t, const PairedDeviceNewScreen(), b, o),
  'Eski cihaz onayı': (t, b, o) =>
      _ac(t, const PairedDeviceApproveScreen(), b, o),
};

void main() {
  for (final e in _ekranlar.entries) {
    for (final b in Brightness.values) {
      group('${e.key} · ${b.name}', () {
        final kilavuzlar = <String, AccessibilityGuideline Function()>{
          'Android dokunma hedefi': () => androidTapTargetGuideline,
          'iOS dokunma hedefi': () => iOSTapTargetGuideline,
          'etiketli dokunma hedefi': () => labeledTapTargetGuideline,
          'metin karşıtlığı': () => textContrastGuideline,
        };
        for (final k in kilavuzlar.entries) {
          testWidgets(k.key, (t) async {
            final h = t.ensureSemantics();
            try {
              await e.value(t, b, 1);
              await expectLater(t, meetsGuideline(k.value()));
            } finally {
              h.dispose();
            }
          });
        }
        testWidgets('2x metin ölçeği: taşma yok', (t) async {
          await e.value(t, b, 2);
          expect(t.takeException(), isNull);
        });
      });
    }
  }

  testWidgets('seçim kartı ekran okuyucuya tek, işaretli seçenek olarak okunur', (
    t,
  ) async {
    final h = t.ensureSemantics();
    try {
      await _ac(
        t,
        const SyncChoiceScreen(initial: SyncChoice.encrypted),
        Brightness.light,
        1,
      );
      final data = t
          .getSemantics(find.byKey(const Key('syncChoiceEncrypted')))
          .getSemanticsData();
      expect(data.label, contains('Şifreli eşitlemeyi aç'));
      expect(data.hint, contains('Yula Lab'));
      expect(data.flagsCollection.isChecked, CheckedState.isTrue);
      expect(data.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      final other = t
          .getSemantics(find.byKey(const Key('syncChoiceLocal')))
          .getSemanticsData();
      expect(other.flagsCollection.isChecked, CheckedState.isFalse);
    } finally {
      h.dispose();
    }
  });
}
