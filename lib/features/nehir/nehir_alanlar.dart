// LIFE-UX-04 adım B — Alanlar derin katmanı: yeni ekran YOK; her giriş mevcut
// alan rotasına `push` ile gider, geri önceki ekrana (nehir) döner.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/education/domain/services/study_log_service.dart'
    show todayStudyLogsProvider;
import 'package:lifeos/features/nehir/nehir_alan_ozet.dart';
import 'package:lifeos/features/nehir/nehir_sensitive.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart'
    show activeRoutinesProvider;
import 'package:lifeos/features/nehir/nehir_b_strings.dart';
import 'package:lifeos/features/nehir/nehir_c_strings.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// (anahtar, rota). Rotalar router'da doğrulandı: finance_routes:11,
/// health_routes:36, education_routes:19, life_routes:26 ve :42, router `/home`.
const nehirAlanRotalari = <(String, String)>[
  ('finance', '/finance'),
  ('health', '/health'),
  ('education', '/education'),
  ('life', '/life-dashboard'),
  ('assets', '/assets'),
];

const nehirKesfetRotasi = '/home';

/// [kesfet] false: the river is itself what `/home` shows, so that row would
/// open a second river above it.
Future<void> nehirAlanlariAc(BuildContext context, {bool kesfet = true}) {
  final router = GoRouter.of(context);
  // `todayStudyLogsProvider` DateTime.now()'ı ilk hesapta yakalar ve
  // `activeRoutinesProvider` autoDispose değildir → gece yarısından sonra eski
  // gün kalabilir. Katman her açılışta ikisini tazeler; başka ekranların
  // davranışı değişmez (aynı kaynak yeniden okunur).
  final kap = ProviderScope.containerOf(context, listen: false);
  kap.invalidate(todayStudyLogsProvider);
  kap.invalidate(activeRoutinesProvider);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) => _AlanlarSayfasi(
      kesfet: kesfet,
      onAc: (rota) {
        Navigator.of(sheetContext).pop();
        router.push(rota);
      },
    ),
  );
}

/// Alanlar derin katmanı: alan satırı + (varsa) mevcut yerel veriden tek satır
/// özet. Satır dokunuşu mevcut alan rotasını `push` eder; kayıtlar taşınmaz.
class _AlanlarSayfasi extends ConsumerWidget {
  const _AlanlarSayfasi({required this.onAc, required this.kesfet});
  final bool kesfet;
  final void Function(String rota) onAc;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = NehirB.of(context);
    final c = NehirC.of(context);
    final p = LifePalette.of(context);
    final tum = ref.watch(nehirAlanOzetProvider).value ?? NehirAlanOzeti.bos;
    final o = ref.watch(nehirHassasProvider) ? tum : tum.hassassiz();
    String etiket(String k) => switch (k) {
      'finance' => b.areaFinance,
      'health' => b.areaHealth,
      'education' => b.areaEducation,
      'life' => b.areaLife,
      _ => b.areaAssets,
    };
    Color renk(String k) => switch (k) {
      'finance' => p.domainFinance,
      'health' => p.domainHealth,
      'education' => p.domainEducation,
      'life' => p.domainLife,
      _ => p.domainVehicle,
    };
    String? ozet(String k) {
      String? pos(int? n, String Function(int) f) =>
          n != null && n > 0 ? f(n) : null;
      return switch (k) {
        'finance' => pos(o.islemBugun, c.areaFinanceToday),
        'health' => pos(o.saglikBugun, c.areaHealthToday),
        'education' => pos(o.calismaDk, c.areaStudyMinutes),
        'life' => pos(o.rutin, c.areaLifeRoutines),
        'assets' => [
          ?pos(o.varlik, c.areaAssetsCount),
          ?pos(o.varlikVade, c.areaAssetsDue),
        ].join(' · ').nullIfEmpty,
        _ => null,
      };
    }

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: LifeTokens.space4,
              ),
              child: Text(b.areasTitle, style: LifeType.sectionLabel(context)),
            ),
            for (final (k, rota) in nehirAlanRotalari)
              _AlanSatiri(
                id: k,
                ad: etiket(k),
                ozet: ozet(k),
                serit: renk(k),
                onTap: () => onAc(rota),
              ),
            if (kesfet)
              _AlanSatiri(
                id: 'discover',
                ad: b.areaDiscover,
                onTap: () => onAc(nehirKesfetRotasi),
              ),
            Padding(
              padding: const EdgeInsets.all(LifeTokens.space4),
              child: Text(c.areasNote, style: LifeType.caption(context)),
            ),
          ],
        ),
      ),
    );
  }
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}

/// Tıklanabilir satır: Semantics dışta (onTap+button+label), InkWell içte
/// ExcludeSemantics; ≥48dp yükseklik, tam genişlik; etiket özeti içerir,
/// "seçili" gibi durum çift okunmaz.
class _AlanSatiri extends StatelessWidget {
  const _AlanSatiri({
    required this.id,
    required this.ad,
    required this.onTap,
    this.ozet,
    this.serit,
  });
  final String id;
  final String ad;
  final String? ozet;
  final Color? serit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      onTap: onTap,
      label: ozet == null ? ad : '$ad, $ozet',
      child: ExcludeSemantics(
        child: InkWell(
          key: ValueKey('nehir-alan-$id'),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 24,
                  margin: const EdgeInsets.only(
                    left: LifeTokens.space4,
                    right: LifeTokens.space3,
                  ),
                  color: serit ?? Colors.transparent,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: LifeTokens.space2,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ad, style: LifeType.body(context)),
                        if (ozet != null)
                          Text(
                            ozet!,
                            key: ValueKey('nehir-alan-ozet-$id'),
                            style: LifeType.caption(context),
                          ),
                      ],
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(right: LifeTokens.space4),
                  child: Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Nehir → Alanlar derin katmanı. Mevcut alan ekranları aynen açılır
/// (`push`: geri Nehir'e döner).
class NehirAlanlar extends StatelessWidget {
  const NehirAlanlar({super.key, required this.strings});
  final NehirStrings strings;

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final alanlar = <(String, String, String)>[
      ('finans', '/finance', strings.areaFinance),
      ('saglik', '/health', strings.areaHealth),
      ('egitim', '/education', strings.areaEducation),
      ('yasam', '/life-dashboard', strings.areaLife),
      ('varlik', '/assets', strings.areaAssets),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(strings.areasTitle, style: LifeType.sectionLabel(context)),
        Wrap(
          spacing: LifeTokens.space2,
          children: [
            for (final (id, rota, ad) in alanlar)
              Semantics(
                button: true,
                label: ad,
                child: ExcludeSemantics(
                  child: ActionChip(
                    key: ValueKey('nehir-alan-$id'),
                    label: Text(ad),
                    side: BorderSide(color: p.line),
                    onPressed: () => context.push(rota),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
