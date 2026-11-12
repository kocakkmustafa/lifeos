// LIFE-UX-05f — Değişimler (W9) bileşenleri. Yalnız ÇİZİM + mevcut verilerden
// sayılabilen kısım: zaman farkı bandı (Geçen hafta / Bu ay), kaynak + güven
// çipi zorunlu satır, tutarsızlık satırı bileşeni.
//
// Üreticiler bu dilimde YOK (05g): "geçen haftadan beri" fark hesabı, uyku/hedef
// değişimi, tutarsızlık dedektörü. Bileşenler hazırdır; veri yoksa dürüst boş
// durum çizilir. Kaynaksız satır çizilmez ([DegisimSatiri.kaynak] boş olamaz).
import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Zaman farkı bandı aralığı. `hafta` = son 7 gün, `ay` = ayın 1'inden bugüne.
enum DegisimAraligi { hafta, ay }

/// Güven çipi düzeyi: `sayim` = kayıttan doğrudan sayım; `yuksek`/`aday` =
/// çapraz-alan motorunun hükmü (UI kendi eşiğini uydurmaz).
enum DegisimGuven { sayim, yuksek, aday }

/// Aralığın ilk günü (yerel takvim günü, saat sıfır).
DateTime degisimBaslangic(DegisimAraligi a, DateTime simdi) {
  final bugun = DateTime(simdi.year, simdi.month, simdi.day);
  return switch (a) {
    DegisimAraligi.hafta => DateTime(bugun.year, bugun.month, bugun.day - 6),
    DegisimAraligi.ay => DateTime(simdi.year, simdi.month, 1),
  };
}

/// `YYYY-MM-DD` anahtarlı ölçüm gün haritasından, aralıkta EN AZ BİR kaydı olan
/// gün sayısı. Salt okunur sayım; fark/yorum üretmez.
int degisimKayitGunSayisi(
  Map<String, Map<String, double>> byKindDay,
  DegisimAraligi aralik,
  DateTime simdi,
) {
  final bas = degisimBaslangic(aralik, simdi);
  final son = DateTime(simdi.year, simdi.month, simdi.day);
  final gunler = <String>{};
  for (final gunMap in byKindDay.values) {
    for (final anahtar in gunMap.keys) {
      final d = DateTime.tryParse(anahtar);
      if (d == null) continue;
      final g = DateTime(d.year, d.month, d.day);
      if (!g.isBefore(bas) && !g.isAfter(son)) gunler.add(anahtar);
    }
  }
  return gunler.length;
}

String _guvenMetni(AppLocalizations l, DegisimGuven g) => switch (g) {
  DegisimGuven.sayim => l.nehirChangesConfCounted,
  DegisimGuven.yuksek => l.nehirChangesConfStrong,
  DegisimGuven.aday => l.nehirChangesConfCandidate,
};

/// Kalın metin tercihi açıkken kalınlaşan stil (yeni bileşenlerde zorunlu).
TextStyle _kalin(BuildContext context, TextStyle s) =>
    MediaQuery.boldTextOf(context)
    ? s.copyWith(fontWeight: FontWeight.bold)
    : s;

/// Kaynak/güven çipi: metin + kenar (renk tek ipucu değil).
class DegisimCipi extends StatelessWidget {
  const DegisimCipi({super.key, required this.metin, this.simge});
  final String metin;
  final IconData? simge;

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        border: Border.all(color: p.outline),
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (simge != null) ...[
            Icon(simge, size: 14, color: p.inkSecondary),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              metin,
              style: _kalin(
                context,
                LifeType.caption(context).copyWith(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tek Değişimler satırı. Kaynak ZORUNLU ve boş olamaz; güven çipi her zaman
/// çizilir. Kaynaksız satır çizilmez (assert + çizimde boş kutu).
class DegisimSatiri extends StatelessWidget {
  DegisimSatiri({
    super.key,
    required this.simge,
    required this.metin,
    required this.kaynak,
    required this.guven,
    this.etiket,
  }) : assert(kaynak.trim().isNotEmpty, 'Kaynaksız Değişimler satırı çizilmez');

  final IconData simge;
  final String metin;
  final String kaynak;
  final DegisimGuven guven;

  /// Satır üstü küçük etiket (ör. "Olası ilişki (nedensel değil)").
  final String? etiket;

  @override
  Widget build(BuildContext context) {
    if (kaynak.trim().isEmpty) return const SizedBox.shrink();
    final l = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final guvenMetni = _guvenMetni(l, guven);
    return Semantics(
      container: true,
      label: [?etiket, metin, kaynak, guvenMetni].join(', '),
      child: ExcludeSemantics(
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: p.line)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (etiket != null) ...[
                Text(
                  etiket!,
                  style: _kalin(context, LifeType.sectionLabel(context)),
                ),
                const SizedBox(height: 4),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(simge, size: 18, color: p.inkSecondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      metin,
                      style: _kalin(context, LifeType.body(context)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  DegisimCipi(
                    key: const ValueKey('degisim-kaynak'),
                    metin: kaynak,
                    simge: Icons.source_outlined,
                  ),
                  DegisimCipi(
                    key: const ValueKey('degisim-guven'),
                    metin: guvenMetni,
                    simge: Icons.verified_outlined,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tutarsızlık satırı — YALNIZ çizim bileşeni; üretici (dedektör) 05g'dedir ve
/// bu dilimde hiçbir yerden çağrılmaz. Uyarı simgesi + "Tutarsızlık" etiketi +
/// kenar: renk tek ipucu değil.
class TutarsizlikSatiri extends StatelessWidget {
  const TutarsizlikSatiri({
    super.key,
    required this.metin,
    required this.kaynak,
    this.guven = DegisimGuven.aday,
  });
  final String metin;
  final String kaynak;
  final DegisimGuven guven;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return DegisimSatiri(
      key: const ValueKey('degisim-tutarsizlik'),
      simge: Icons.warning_amber_rounded,
      etiket: l.nehirChangesMismatchLabel,
      metin: metin,
      kaynak: kaynak,
      guven: guven,
    );
  }
}

/// Aralık seçici (Geçen hafta / Bu ay): her seçenek ≥48dp, `selected` semantiği.
class DegisimBandi extends StatelessWidget {
  const DegisimBandi({super.key, required this.secili, required this.onSec});
  final DegisimAraligi secili;
  final ValueChanged<DegisimAraligi> onSec;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final secenekler = <(DegisimAraligi, String)>[
      (DegisimAraligi.hafta, l.nehirChangesPeriodWeek),
      (DegisimAraligi.ay, l.nehirChangesPeriodMonth),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (a, etiket) in secenekler)
          Semantics(
            button: true,
            selected: a == secili,
            label: etiket,
            onTap: () => onSec(a),
            child: ExcludeSemantics(
              child: InkWell(
                key: ValueKey('degisim-aralik-${a.name}'),
                onTap: () => onSec(a),
                borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: 48,
                    minWidth: 48,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: a == secili ? p.accentSoft : null,
                    border: Border.all(
                      color: a == secili ? p.accent : p.outline,
                      width: a == secili ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                  ),
                  child: Text(
                    etiket,
                    style: _kalin(
                      context,
                      LifeType.body(context).copyWith(
                        fontWeight: a == secili
                            ? FontWeight.w700
                            : FontWeight.w400,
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

/// Değişimler bloğu: başlık + aralık bandı + (mevcut veriden) kayıt günü sayımı
/// satırı ya da dürüst boş durum. [kayitGunleri] `YYYY-MM-DD` → değer haritaları.
class NehirDegisimlerBlogu extends StatefulWidget {
  const NehirDegisimlerBlogu({super.key, required this.byKindDay, this.simdi});
  final Map<String, Map<String, double>> byKindDay;

  /// Testte sabit saat; null → `DateTime.now()`.
  final DateTime? simdi;

  @override
  State<NehirDegisimlerBlogu> createState() => _NehirDegisimlerBloguState();
}

class _NehirDegisimlerBloguState extends State<NehirDegisimlerBlogu> {
  DegisimAraligi _aralik = DegisimAraligi.hafta;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final gun = degisimKayitGunSayisi(
      widget.byKindDay,
      _aralik,
      widget.simdi ?? DateTime.now(),
    );
    return Column(
      key: const ValueKey('nehir-degisimler'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.nehirChangesTitle,
          style: _kalin(context, LifeType.sectionLabel(context)),
        ),
        const SizedBox(height: LifeTokens.space2),
        Semantics(
          container: true,
          label: l.nehirChangesPeriodLabel,
          child: DegisimBandi(
            secili: _aralik,
            onSec: (a) => setState(() => _aralik = a),
          ),
        ),
        const SizedBox(height: LifeTokens.space3),
        if (gun == 0)
          Padding(
            key: const ValueKey('degisim-bos'),
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              l.nehirChangesEmpty,
              style: _kalin(
                context,
                LifeType.caption(context).copyWith(color: p.inkSecondary),
              ),
            ),
          )
        else
          DegisimSatiri(
            key: const ValueKey('degisim-kayit-gunu'),
            simge: Icons.event_available_outlined,
            metin: l.nehirChangesRecordDays(gun),
            kaynak: l.nehirChangesSourceRecords,
            guven: DegisimGuven.sayim,
          ),
        Text(
          l.nehirChangesNoDiff,
          key: const ValueKey('degisim-fark-yok'),
          style: _kalin(context, LifeType.caption(context)),
        ),
        const SizedBox(height: LifeTokens.space4),
      ],
    );
  }
}
