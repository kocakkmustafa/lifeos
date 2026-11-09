// LIFE-UX-04 adım A — Gün Nehri ekranı (bayrak arkasında, varsayılan KAPALI).
// Kendi iskelesi ve alt çubuğu vardır; `AppShell`/`LifeMainTabs` değişmez.
// Kaynaklar yalnız doğrulanabilir olanlardır: aktif rutinler ve onaylı adaylar.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/nehir/nehir_alanlar.dart';
import 'package:lifeos/features/nehir/nehir_anlat_sor.dart';
import 'package:lifeos/features/nehir/nehir_ayrinti.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_onay_seridi.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/nehir/nehir_satir_karti.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/tokens.dart';

class NehirScreen extends ConsumerWidget {
  const NehirScreen({super.key});

  Future<void> _tarihSec(BuildContext context, WidgetRef ref) async {
    final secili = ref.read(nehirSeciliGunProvider);
    final secilen = await showDatePicker(
      context: context,
      initialDate: secili,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (secilen == null) return;
    ref.read(nehirSeciliGunProvider.notifier).sec(secilen);
    ref.read(nehirZoomProvider.notifier).sec(NehirZoom.gun);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = NehirStrings.of(context);
    final p = LifePalette.of(context);
    final secili = ref.watch(nehirSeciliGunProvider);
    final zoom = ref.watch(nehirZoomProvider);
    final bugun = nehirBugun();
    final indeks = ref.watch(nehirIndeksProvider);

    return Scaffold(
      backgroundColor: p.bgPrimary,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                LifeTokens.space4,
                LifeTokens.space2,
                LifeTokens.space4,
                LifeTokens.space2,
              ),
              child: LifeGlass(
                level: GlassLevel.control,
                padding: const EdgeInsets.all(LifeTokens.space3),
                child: _Baslik(
                  strings: s,
                  secili: secili,
                  zoom: zoom,
                  onBugun: () {
                    ref.read(nehirSeciliGunProvider.notifier).sec(bugun);
                    ref.read(nehirZoomProvider.notifier).sec(NehirZoom.gun);
                  },
                  onTarih: () => _tarihSec(context, ref),
                  onZoom: (z) => ref.read(nehirZoomProvider.notifier).sec(z),
                ),
              ),
            ),
            NehirOnaySeridi(strings: s),
            const NehirUstKatman(),
            Expanded(
              child: indeks.when(
                skipLoadingOnReload: true,
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(
                  child: Text(s.loadError, style: LifeType.body(context)),
                ),
                data: (ix) => switch (zoom) {
                  NehirZoom.gun => _GunGorunumu(
                    indeks: ix,
                    gun: secili,
                    bugun: bugun,
                    strings: s,
                  ),
                  NehirZoom.hafta => _HaftaGorunumu(
                    indeks: ix,
                    secili: secili,
                    bugun: bugun,
                    strings: s,
                  ),
                  NehirZoom.ay => _AyGorunumu(
                    indeks: ix,
                    secili: secili,
                    bugun: bugun,
                    strings: s,
                  ),
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                LifeTokens.space4,
                LifeTokens.space1,
                LifeTokens.space4,
                0,
              ),
              child: LifeGlass(
                level: GlassLevel.control,
                padding: const EdgeInsets.symmetric(
                  horizontal: LifeTokens.space1,
                ),
                child: NehirAnlatSor(onAlanlar: () => nehirAlanlariAc(context)),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            LifeTokens.space4,
            LifeTokens.space2,
            LifeTokens.space4,
            LifeTokens.space2,
          ),
          child: LifeGlass(
            level: GlassLevel.navigation,
            padding: const EdgeInsets.symmetric(vertical: LifeTokens.space1),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                NehirAnlatCubugu(strings: s),
                _AltCubuk(strings: s),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Baslik extends StatelessWidget {
  const _Baslik({
    required this.strings,
    required this.secili,
    required this.zoom,
    required this.onBugun,
    required this.onTarih,
    required this.onZoom,
  });

  final NehirStrings strings;
  final DateTime secili;
  final NehirZoom zoom;
  final VoidCallback onBugun;
  final VoidCallback onTarih;
  final ValueChanged<NehirZoom> onZoom;

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final baslik = strings.dateTitle(secili);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                button: true,
                label: '${strings.pickDate}: $baslik',
                child: ExcludeSemantics(
                  child: InkWell(
                    key: const ValueKey('nehir-tarih-baslik'),
                    onTap: onTarih,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 44),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          baslik,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: LifeType.h2(context),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
              child: TextButton(
                key: const ValueKey('nehir-bugun'),
                onPressed: onBugun,
                child: Text(strings.todayButton),
              ),
            ),
            IconButton(
              key: const ValueKey('nehir-tarih-ikon'),
              tooltip: strings.pickDate,
              constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
              onPressed: onTarih,
              icon: Icon(Icons.calendar_month_outlined, color: p.accent),
            ),
          ],
        ),
        const SizedBox(height: LifeTokens.space2),
        Semantics(
          container: true,
          label: strings.zoomLabel,
          child: Row(
            children: [
              for (final z in NehirZoom.values)
                Expanded(
                  child: _ZoomSecenegi(
                    zoom: z,
                    etiket: switch (z) {
                      NehirZoom.gun => strings.zoomDay,
                      NehirZoom.hafta => strings.zoomWeek,
                      NehirZoom.ay => strings.zoomMonth,
                    },
                    secili: z == zoom,
                    onTap: () => onZoom(z),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ZoomSecenegi extends StatelessWidget {
  const _ZoomSecenegi({
    required this.zoom,
    required this.etiket,
    required this.secili,
    required this.onTap,
  });
  final NehirZoom zoom;
  final String etiket;
  final bool secili;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    return Semantics(
      button: true,
      selected: secili,
      label: etiket,
      child: ExcludeSemantics(
        child: InkWell(
          key: ValueKey('nehir-zoom-${zoom.name}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(LifeTokens.radiusSm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: secili ? p.accentSoft : Colors.transparent,
                borderRadius: BorderRadius.circular(LifeTokens.radiusSm),
                border: Border.all(color: secili ? p.accent : p.line),
              ),
              child: Center(
                child: Text(
                  etiket,
                  style: LifeType.body(context).copyWith(
                    fontWeight: secili ? FontWeight.w700 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AltCubuk extends StatelessWidget {
  const _AltCubuk({required this.strings});
  final NehirStrings strings;

  @override
  Widget build(BuildContext context) {
    final items = <(String, String?, String)>[
      ('today', null, strings.tabToday),
      ('home', '/home', strings.tabDiscover),
      ('insights', '/insights/cross-domain', strings.tabInsights),
      ('me', '/settings', strings.tabMe),
    ];
    final p = LifePalette.of(context);
    return Row(
      children: [
        for (final (id, rota, etiket) in items)
          Expanded(
            child: Semantics(
              button: true,
              selected: rota == null,
              label: etiket,
              child: ExcludeSemantics(
                child: InkWell(
                  key: ValueKey('nehir-sekme-$id'),
                  onTap: rota == null ? null : () => context.go(rota),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Align(
                      heightFactor: 1,
                      child: Text(
                        etiket,
                        style: LifeType.body(context).copyWith(
                          color: rota == null ? p.inkPrimary : p.inkSecondary,
                          fontWeight: rota == null
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _GunGorunumu extends ConsumerWidget {
  const _GunGorunumu({
    required this.indeks,
    required this.gun,
    required this.bugun,
    required this.strings,
  });
  final NehirIndeks indeks;
  final DateTime gun;
  final DateTime bugun;
  final NehirStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = LifePalette.of(context);
    final satirlar = indeks.satirlar(gun, bugun);
    final bugunMu = gun == bugun;
    final bilgi = bugunMu
        ? null
        : (gun.isBefore(bugun) ? strings.pastInfo : strings.futureInfo);

    // Yazma YALNIZ seçili gün = bugünken (DateTime.now() bugüne gider).
    Future<void> yaz(String id, bool tamamla) async {
      if (nehirGunu(DateTime.now()) != gun) return;
      final repo = ref.read(routineRepositoryProvider);
      if (tamamla) {
        await repo.markCompleted(id, DateTime.now());
      } else {
        await repo.markSkipped(id, DateTime.now());
      }
      ref.invalidate(nehirIndeksProvider);
    }

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: LifeTokens.space4),
      children: [
        if (bilgi != null)
          Padding(
            padding: const EdgeInsets.only(bottom: LifeTokens.space2),
            child: Semantics(
              liveRegion: true,
              child: Text(
                bilgi,
                key: const ValueKey('nehir-gun-bilgi'),
                style: LifeType.caption(
                  context,
                ).copyWith(color: p.inkSecondary),
              ),
            ),
          ),
        if (satirlar.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: LifeTokens.space6),
            child: Column(
              key: const ValueKey('nehir-bos-gun'),
              children: [
                Icon(Icons.water_outlined, color: p.inkTertiary, size: 32),
                const SizedBox(height: LifeTokens.space2),
                Text(strings.emptyDay, style: LifeType.h2(context)),
                const SizedBox(height: LifeTokens.space1),
                Text(
                  strings.emptyDayHint,
                  textAlign: TextAlign.center,
                  style: LifeType.caption(
                    context,
                  ).copyWith(color: p.inkSecondary),
                ),
              ],
            ),
          )
        else ...[
          Text(strings.groupUntimed, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          for (final r in satirlar)
            NehirSatirKarti(
              key: ValueKey(r.id),
              satir: r,
              strings: strings,
              onTap: r.aday == null ? null : () => nehirAyrintiAc(context, r),
              onTamamla: bugunMu && r.rutinId != null
                  ? () => yaz(r.rutinId!, true)
                  : null,
              onAtla: bugunMu && r.rutinId != null
                  ? () => yaz(r.rutinId!, false)
                  : null,
            ),
        ],
        const SizedBox(height: LifeTokens.space4),
        NehirAlanlar(strings: strings),
        const SizedBox(height: LifeTokens.space4),
      ],
    );
  }
}

void _gunuAc(WidgetRef ref, DateTime gun) {
  ref.read(nehirSeciliGunProvider.notifier).sec(gun);
  ref.read(nehirZoomProvider.notifier).sec(NehirZoom.gun);
}

String _hucreAnlami(NehirStrings s, DateTime g, int n) =>
    '${s.dateTitle(g)}, ${n == 0 ? s.noRecords : '$n ${s.recordsUnit}'}';

class _GunHucresi extends StatelessWidget {
  const _GunHucresi({
    required this.gun,
    required this.sayi,
    required this.secili,
    required this.bugunMu,
    required this.strings,
    required this.onTap,
    this.ustMetin,
  });
  final DateTime gun;
  final int sayi;
  final bool secili;
  final bool bugunMu;
  final NehirStrings strings;
  final VoidCallback onTap;
  final String? ustMetin;

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    return Semantics(
      button: true,
      selected: secili,
      label: _hucreAnlami(strings, gun, sayi),
      child: ExcludeSemantics(
        child: InkWell(
          key: ValueKey('nehir-hucre-${nehirGunAnahtari(gun)}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(LifeTokens.radiusSm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 44),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: secili ? p.accentSoft : Colors.transparent,
                borderRadius: BorderRadius.circular(LifeTokens.radiusSm),
                border: Border.all(
                  color: bugunMu ? p.accent : (secili ? p.accent : p.line),
                  width: bugunMu ? 2 : 1,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (ustMetin != null)
                    Text(ustMetin!, style: LifeType.caption(context)),
                  Text('${gun.day}', style: LifeType.body(context)),
                  Text(
                    sayi == 0 ? ' ' : '● $sayi',
                    style: LifeType.caption(context).copyWith(color: p.accent),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HaftaGorunumu extends ConsumerWidget {
  const _HaftaGorunumu({
    required this.indeks,
    required this.secili,
    required this.bugun,
    required this.strings,
  });
  final NehirIndeks indeks;
  final DateTime secili;
  final DateTime bugun;
  final NehirStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = LifePalette.of(context);
    final bas = nehirHaftaBasi(secili);
    final gunler = [
      for (var i = 0; i < 7; i++) DateTime(bas.year, bas.month, bas.day + i),
    ];
    final toplam = gunler.fold<int>(0, (a, g) => a + indeks.kayitSayisi(g));
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: LifeTokens.space4),
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: _GunHucresi(
                    gun: gunler[i],
                    sayi: indeks.kayitSayisi(gunler[i]),
                    secili: gunler[i] == secili,
                    bugunMu: gunler[i] == bugun,
                    strings: strings,
                    ustMetin: strings.weekdaysShort[i],
                    onTap: () => _gunuAc(ref, gunler[i]),
                  ),
                ),
              ),
          ],
        ),
        if (toplam == 0)
          Padding(
            padding: const EdgeInsets.only(top: LifeTokens.space4),
            child: Text(
              strings.emptyWeek,
              key: const ValueKey('nehir-bos-hafta'),
              textAlign: TextAlign.center,
              style: LifeType.caption(context).copyWith(color: p.inkSecondary),
            ),
          ),
      ],
    );
  }
}

class _AyGorunumu extends ConsumerWidget {
  const _AyGorunumu({
    required this.indeks,
    required this.secili,
    required this.bugun,
    required this.strings,
  });
  final NehirIndeks indeks;
  final DateTime secili;
  final DateTime bugun;
  final NehirStrings strings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ilk = DateTime(secili.year, secili.month, 1);
    final gunSayisi = DateTime(secili.year, secili.month + 1, 0).day;
    final bosluk = ilk.weekday - 1;
    final hucreler = <DateTime?>[
      for (var i = 0; i < bosluk; i++) null,
      for (var d = 1; d <= gunSayisi; d++)
        DateTime(secili.year, secili.month, d),
    ];
    while (hucreler.length % 7 != 0) {
      hucreler.add(null);
    }
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: LifeTokens.space4),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: LifeTokens.space2),
          child: Text(
            strings.monthTitle(secili),
            key: const ValueKey('nehir-ay-baslik'),
            style: LifeType.h2(context),
          ),
        ),
        Row(
          children: [
            for (final w in strings.weekdaysShort)
              Expanded(
                child: Center(
                  child: Text(w, style: LifeType.sectionLabel(context)),
                ),
              ),
          ],
        ),
        for (var r = 0; r < hucreler.length ~/ 7; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: hucreler[r * 7 + c] == null
                        ? const SizedBox(height: 48)
                        : _GunHucresi(
                            gun: hucreler[r * 7 + c]!,
                            sayi: indeks.kayitSayisi(hucreler[r * 7 + c]!),
                            secili: hucreler[r * 7 + c] == secili,
                            bugunMu: hucreler[r * 7 + c] == bugun,
                            strings: strings,
                            onTap: () => _gunuAc(ref, hucreler[r * 7 + c]!),
                          ),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
