// LIFE-UX-04 adım B — Alanlar derin katmanı: yeni ekran YOK; her giriş mevcut
// alan rotasına `push` ile gider, geri önceki ekrana (nehir) döner.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/features/nehir/nehir_b_strings.dart';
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

Future<void> nehirAlanlariAc(BuildContext context) {
  final router = GoRouter.of(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final b = NehirB.of(sheetContext);
      final p = LifePalette.of(sheetContext);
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
      Widget satir(String key, String ad, String rota, Color? serit) {
        return Semantics(
          button: true,
          label: ad,
          child: ExcludeSemantics(
            child: InkWell(
              key: ValueKey('nehir-alan-$key'),
              onTap: () {
                Navigator.of(sheetContext).pop();
                router.push(rota);
              },
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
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
                    Expanded(child: Text(ad, style: LifeType.body(context))),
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
                child: Text(
                  b.areasTitle,
                  style: LifeType.sectionLabel(sheetContext),
                ),
              ),
              for (final (k, rota) in nehirAlanRotalari)
                satir(k, etiket(k), rota, renk(k)),
              satir('discover', b.areaDiscover, nehirKesfetRotasi, null),
            ],
          ),
        ),
      );
    },
  );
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
