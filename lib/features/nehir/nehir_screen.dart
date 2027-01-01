// LIFE-UX-04 adım A — Gün Nehri ekranı (bayrak arkasında, varsayılan KAPALI).
// `/nehir` yolunda kendi alt çubuğu vardır; başlangıç ekranı olarak (`embedded`)
// `AppShell` içindedir ve alt çubuk kabuğunkidir.
// Kaynaklar yalnız doğrulanabilir olanlardır: aktif rutinler ve onaylı adaylar.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';

import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/finance/domain/providers/finance_owner_providers.dart'
    show financeOwnerEpochProvider;
import 'package:lifeos/features/nehir/nehir_alanlar.dart';
import 'package:lifeos/features/nehir/nehir_anlat_sor.dart';
import 'package:lifeos/features/nehir/nehir_ayrinti.dart';
import 'package:lifeos/features/nehir/nehir_c_strings.dart';
import 'package:lifeos/features/nehir/nehir_eksen.dart';
import 'package:lifeos/features/nehir/nehir_ozet.dart';
import 'package:lifeos/features/nehir/nehir_gun_sonu.dart';
import 'package:lifeos/features/nehir/nehir_hizli.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/nehir/nehir_satir_karti.dart';
import 'package:lifeos/features/nehir/nehir_sensitive.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/features/nehir/nehir_taslak.dart'
    show NehirYanitDurumu, nehirYanitProvider;
import 'package:lifeos/features/nehir/nehir_zaman.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/tokens.dart';

class NehirScreen extends ConsumerWidget {
  const NehirScreen({super.key, this.embedded = false});

  /// L2-224 c: shown as the start screen inside the app shell, whose bar
  /// is the one bar: no bar of its own.
  final bool embedded;

  /// Another account: a fresh input row and an answer of its own. An answer
  /// still under way for the account before then has no place to arrive.
  @override
  Widget build(BuildContext context, WidgetRef ref) => ProviderScope(
    key: ValueKey(ref.watch(financeOwnerEpochProvider)),
    overrides: [nehirYanitProvider.overrideWith(NehirYanitDurumu.new)],
    child: _Nehir(embedded: embedded),
  );
}

class _Nehir extends ConsumerWidget {
  const _Nehir({required this.embedded});
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = NehirStrings.of(context);
    final p = LifePalette.of(context);
    final secili = ref.watch(nehirSeciliGunProvider);
    final zoom = ref.watch(nehirZoomProvider);
    final bugun = ref.watch(appDayProvider);
    final hassas = ref.watch(nehirHassasProvider);
    final indeks = ref
        .watch(nehirIndeksProvider)
        .whenData((ix) => hassas ? ix : ix.hassassiz());

    return Scaffold(
      backgroundColor: p.bgPrimary,
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, c) {
            // At large text (200 %) on a small screen the header and the strip
            // above the day list fill the whole screen: they scroll away with
            // the list (one scroll, NestedScrollView: dragging the list back
            // to its top brings the header back). The ask bar stays pinned.
            final big = MediaQuery.textScalerOf(context).scale(10) > 13;
            final header = Padding(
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
                  onTarih: () => nehirTariheGit(context),
                  onZoom: (z) => ref.read(nehirZoomProvider.notifier).sec(z),
                ),
              ),
            );
            final govde = indeks.when(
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
            );
            return Column(
              children: [
                Expanded(
                  child: big
                      ? NestedScrollView(
                          headerSliverBuilder: (context, _) => [
                            SliverToBoxAdapter(child: header),
                            const SliverToBoxAdapter(child: NehirUstKatman()),
                          ],
                          body: govde,
                        )
                      : Column(
                          children: [
                            header,
                            const NehirUstKatman(),
                            Expanded(child: govde),
                          ],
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
                    child: NehirAnlatSor(
                      onAlanlar: () =>
                          nehirAlanlariAc(context, kesfet: !embedded),
                      onHizli: () => nehirHizliKayitAc(context),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: embedded
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  LifeTokens.space4,
                  LifeTokens.space2,
                  LifeTokens.space4,
                  LifeTokens.space2,
                ),
                child: LifeGlass(
                  level: GlassLevel.navigation,
                  padding: const EdgeInsets.symmetric(
                    vertical: LifeTokens.space1,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [_AltCubuk(strings: s)],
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
    final c = NehirC.of(context);
    final ix = indeks.ekliGun(
      gun,
      nehirSaatliSatirlar(
        ref.watch(nehirSaglikKayitlariProvider(gun)),
        suBasligi: c.summaryWater,
      ),
    );
    final model = NehirOkumaModeli.olustur(
      indeks: ix,
      gun: gun,
      simdi: ref.watch(dayClockProvider)(),
    );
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
        NehirEksen(
          model: model,
          strings: strings,
          gunSonu: Column(
            // Üstündeki satırlar değişince yarım günlük metni kaybolmasın.
            key: const ValueKey('nehir-gun-sonu-kutu'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NehirGunOzeti(indeks: ix, gun: gun),
              const NehirHassasDugmesi(),
              NehirGunSonu(gun: gun, bugunMu: bugunMu),
            ],
          ),
          onOrnek: (m) => ref.read(nehirOnDoldurProvider.notifier).koy(m),
          satirKarti: (r) => NehirSatirKarti(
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
        ),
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
    final z = NehirZ.of(context);
    final bas = nehirHaftaBasi(secili);
    final gunler = [
      for (var i = 0; i < 7; i++) DateTime(bas.year, bas.month, bas.day + i),
    ];
    final toplam = gunler.fold<int>(0, (a, g) => a + indeks.kayitSayisi(g));
    final oncekiAktif = nehirAralikta(
      DateTime(secili.year, secili.month, secili.day - 7),
    );
    final sonrakiAktif = nehirAralikta(
      DateTime(secili.year, secili.month, secili.day + 7),
    );
    void kaydir(int hafta) => ref
        .read(nehirSeciliGunProvider.notifier)
        .sec(DateTime(secili.year, secili.month, secili.day + 7 * hafta));
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: nehirIzgaraYatay),
      children: [
        Row(
          children: [
            IconButton(
              key: const ValueKey('nehir-hafta-onceki'),
              tooltip: z.prevWeek,
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              onPressed: oncekiAktif ? () => kaydir(-1) : null,
              icon: Icon(Icons.chevron_left, color: p.accent),
            ),
            Expanded(
              child: Text(
                '${strings.dateTitle(gunler.first)} – '
                '${strings.dateTitle(gunler.last)}',
                key: const ValueKey('nehir-hafta-baslik'),
                textAlign: TextAlign.center,
                style: LifeType.caption(context),
              ),
            ),
            IconButton(
              key: const ValueKey('nehir-hafta-sonraki'),
              tooltip: z.nextWeekNav,
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              onPressed: sonrakiAktif ? () => kaydir(1) : null,
              icon: Icon(Icons.chevron_right, color: p.accent),
            ),
          ],
        ),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: NehirGunHucresi(
                  gun: gunler[i],
                  sayi: indeks.kayitSayisi(gunler[i]),
                  secili: gunler[i] == secili,
                  bugunMu: gunler[i] == bugun,
                  strings: strings,
                  ustMetin: strings.weekdaysShort[i],
                  onTap: () => _gunuAc(ref, gunler[i]),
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
        _ZamanBaglantisi(
          anahtar: 'nehir-hafta-ozeti',
          etiket: z.weeklySummary,
          rota: '/weekly',
        ),
      ],
    );
  }
}

/// Mevcut ekrana giden satır (Hafta özeti, Aylık Özet). Kapı rotadadır:
/// `/monthly` rotasının Premium kapısı aynen kalır.
class _ZamanBaglantisi extends StatelessWidget {
  const _ZamanBaglantisi({
    required this.anahtar,
    required this.etiket,
    required this.rota,
  });
  final String anahtar;
  final String etiket;
  final String rota;

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: LifeTokens.space3),
      child: Semantics(
        button: true,
        label: etiket,
        onTap: () => context.push(rota),
        child: ExcludeSemantics(
          child: InkWell(
            key: ValueKey(anahtar),
            onTap: () => context.push(rota),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  '$etiket ▸',
                  style: LifeType.body(context).copyWith(color: p.accent),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AyGorunumu extends ConsumerStatefulWidget {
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
  ConsumerState<_AyGorunumu> createState() => _AyGorunumuDurumu();
}

class _AyGorunumuDurumu extends ConsumerState<_AyGorunumu> {
  late DateTime _ay = DateTime(widget.secili.year, widget.secili.month, 1);

  @override
  void didUpdateWidget(_AyGorunumu old) {
    super.didUpdateWidget(old);
    if (old.secili != widget.secili) {
      _ay = DateTime(widget.secili.year, widget.secili.month, 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final z = NehirZ.of(context);
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: nehirIzgaraYatay),
      children: [
        NehirAyIzgarasi(
          ay: _ay,
          secili: widget.secili,
          bugun: widget.bugun,
          sayi: widget.indeks.kayitSayisi,
          strings: widget.strings,
          onAy: (d) => setState(() => _ay = nehirAyKaydir(_ay, d)),
          onGun: (g) => _gunuAc(ref, g),
        ),
        _ZamanBaglantisi(
          anahtar: 'nehir-aylik-ozet',
          etiket: z.monthlyDigest,
          rota: '/monthly',
        ),
      ],
    );
  }
}
