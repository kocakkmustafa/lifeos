// LIFE-UX-05b — Gün Nehri zaman yüzeyi: elle çizilen ay ızgarası, gün hücresi
// ve "Tarihe git" sayfası. Yeni bağımlılık YOK (table_calendar kullanılmaz).
// Haftanın ilk günü Pazartesi. Seçili gün yalnız `nehirSeciliGunProvider`a
// yazılır; `todayDateProvider`'a dokunulmaz.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';

import 'package:lifeos/features/nehir/nehir_c_strings.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/nehir/nehir_sensitive.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Hücre dokunma hedefi (dp). Izgara yatay dolgusu [nehirIzgaraYatay]; 360dp'de
/// (360-24)/7 = 48. 320dp'de 48'e ulaşılamaz: hücre mümkün olan en geniş
/// değeri (genişlik-24)/7 alır (≈42.3dp).
const double nehirHucreMin = 48;
const double nehirIzgaraYatay = 12;

/// Eski tarih seçicinin sınırı: 2000-01-01 .. 2100-12-31.
final DateTime nehirEnErken = DateTime(2000, 1, 1);
final DateTime nehirEnGec = DateTime(2100, 12, 31);

bool nehirAralikta(DateTime g) =>
    !g.isBefore(nehirEnErken) && !g.isAfter(nehirEnGec);

/// Ayın ilk günü, [delta] ay kaydırılmış.
DateTime nehirAyKaydir(DateTime ay, int delta) =>
    DateTime(ay.year, ay.month + delta, 1);

/// [g]'yi [delta] ay kaydırır; gün ay sonunu aşarsa ayın son gününe kısılır
/// (31 Ocak + 1 ay = 28/29 Şubat).
DateTime nehirAyaAtla(DateTime g, int delta) {
  final hedef = nehirAyKaydir(g, delta);
  final son = DateTime(hedef.year, hedef.month + 1, 0).day;
  return DateTime(hedef.year, hedef.month, g.day > son ? son : g.day);
}

/// Ay ızgarası hücreleri: Pazartesi başlangıçlı, boşluklar null, 7'nin katı.
List<DateTime?> nehirAyHucreleri(DateTime ay) {
  final ilk = DateTime(ay.year, ay.month, 1);
  final gunSayisi = DateTime(ay.year, ay.month + 1, 0).day;
  final hucreler = <DateTime?>[
    for (var i = 0; i < ilk.weekday - 1; i++) null,
    for (var d = 1; d <= gunSayisi; d++) DateTime(ay.year, ay.month, d),
  ];
  while (hucreler.length % 7 != 0) {
    hucreler.add(null);
  }
  return hucreler;
}

String nehirHucreAnlami(
  NehirStrings s,
  NehirZ z,
  DateTime g,
  int n, {
  bool bugunMu = false,
}) {
  final b = StringBuffer('${s.dateTitle(g)}, ${s.cellRecords(n)}');
  if (bugunMu) b.write(', ${z.cellToday}');
  return b.toString();
}

class NehirGunHucresi extends StatelessWidget {
  const NehirGunHucresi({
    super.key,
    required this.gun,
    required this.sayi,
    required this.secili,
    required this.bugunMu,
    required this.strings,
    required this.onTap,
    this.ustMetin,
    this.anahtarOnek = 'nehir-hucre-',
  });
  final DateTime gun;
  final int sayi;
  final bool secili;
  final bool bugunMu;
  final NehirStrings strings;
  final VoidCallback onTap;
  final String? ustMetin;
  final String anahtarOnek;

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    // Semantics'e onTap verilir (ekran okuyucu eylemi); InkWell görsel/dokunma
    // tetikleyicisidir ve ExcludeSemantics içinde kalır (tek eylem).
    // Dokunma alanı hücrenin TAMAMIDIR; görsel boşluk iç dolguyla verilir.
    return Semantics(
      button: true,
      selected: secili,
      onTap: onTap,
      label: nehirHucreAnlami(
        strings,
        NehirZ.of(context),
        gun,
        sayi,
        bugunMu: bugunMu,
      ),
      child: ExcludeSemantics(
        child: InkWell(
          key: ValueKey('$anahtarOnek${nehirGunAnahtari(gun)}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(LifeTokens.radiusSm),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: nehirHucreMin),
            child: Padding(
              padding: const EdgeInsets.all(2),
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
                      style: LifeType.caption(
                        context,
                      ).copyWith(color: p.accent),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Elle çizilen ay ızgarası: başlık + ‹ › + hafta günleri + hücreler.
class NehirAyIzgarasi extends StatelessWidget {
  const NehirAyIzgarasi({
    super.key,
    required this.ay,
    required this.secili,
    required this.bugun,
    required this.sayi,
    required this.onGun,
    required this.onAy,
    required this.strings,
    this.anahtarOnek = 'nehir-hucre-',
    this.baslikAnahtari = 'nehir-ay-baslik',
  });
  final DateTime ay;
  final DateTime secili;
  final DateTime bugun;
  final int Function(DateTime) sayi;
  final ValueChanged<DateTime> onGun;
  final ValueChanged<int> onAy;
  final NehirStrings strings;
  final String anahtarOnek;
  final String baslikAnahtari;

  @override
  Widget build(BuildContext context) {
    final z = NehirZ.of(context);
    final p = LifePalette.of(context);
    final hucreler = nehirAyHucreleri(ay);
    final oncekiAktif = nehirAralikta(DateTime(ay.year, ay.month, 0));
    final sonrakiAktif = nehirAralikta(DateTime(ay.year, ay.month + 1, 1));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              key: ValueKey('$baslikAnahtari-onceki'),
              tooltip: z.prevMonth,
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              onPressed: oncekiAktif ? () => onAy(-1) : null,
              icon: Icon(Icons.chevron_left, color: p.accent),
            ),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  strings.monthTitle(ay),
                  key: ValueKey(baslikAnahtari),
                  textAlign: TextAlign.center,
                  style: LifeType.h2(context),
                ),
              ),
            ),
            IconButton(
              key: ValueKey('$baslikAnahtari-sonraki'),
              tooltip: z.nextMonthNav,
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              onPressed: sonrakiAktif ? () => onAy(1) : null,
              icon: Icon(Icons.chevron_right, color: p.accent),
            ),
          ],
        ),
        ExcludeSemantics(
          child: Row(
            children: [
              for (final w in strings.weekdaysShort)
                Expanded(
                  child: Center(
                    child: Text(w, style: LifeType.sectionLabel(context)),
                  ),
                ),
            ],
          ),
        ),
        for (var r = 0; r < hucreler.length ~/ 7; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                Expanded(
                  child: hucreler[r * 7 + c] == null
                      ? const SizedBox(height: nehirHucreMin)
                      : NehirGunHucresi(
                          gun: hucreler[r * 7 + c]!,
                          sayi: sayi(hucreler[r * 7 + c]!),
                          secili: hucreler[r * 7 + c] == secili,
                          bugunMu: hucreler[r * 7 + c] == bugun,
                          strings: strings,
                          anahtarOnek: anahtarOnek,
                          onTap: () => onGun(hucreler[r * 7 + c]!),
                        ),
                ),
            ],
          ),
      ],
    );
  }
}

/// "Tarihe git" sayfası: Bugün/Yarın/Gelecek hafta/Gelecek ay çipleri + ay
/// ızgarası. Gün dokunmak = o güne git (ek onay yok); seçili gün Nehir'e
/// yansır ve gün görünümüne inilir.
Future<void> nehirTariheGit(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // The last week stays above the bar below, also inside the app shell.
    builder: (_) => const SafeArea(top: false, child: _TariheGitSayfasi()),
  );
}

class _TariheGitSayfasi extends ConsumerStatefulWidget {
  const _TariheGitSayfasi();
  @override
  ConsumerState<_TariheGitSayfasi> createState() => _TariheGitDurumu();
}

class _TariheGitDurumu extends ConsumerState<_TariheGitSayfasi> {
  late DateTime _ay;

  @override
  void initState() {
    super.initState();
    final s = ref.read(nehirSeciliGunProvider);
    _ay = DateTime(s.year, s.month, 1);
  }

  void _git(DateTime gun) {
    ref.read(nehirSeciliGunProvider.notifier).sec(gun);
    ref.read(nehirZoomProvider.notifier).sec(NehirZoom.gun);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = NehirStrings.of(context);
    final z = NehirZ.of(context);
    final secili = ref.watch(nehirSeciliGunProvider);
    final bugun = ref.watch(appDayProvider);
    final tum = ref.watch(nehirIndeksProvider).value;
    final ix = ref.watch(nehirHassasProvider) ? tum : tum?.hassassiz();
    final cipler = <(String, String, DateTime)>[
      ('bugun', s.todayButton, bugun),
      ('yarin', z.tomorrow, DateTime(bugun.year, bugun.month, bugun.day + 1)),
      ('hafta', z.nextWeek, DateTime(bugun.year, bugun.month, bugun.day + 7)),
      ('ay', z.nextMonth, nehirAyaAtla(bugun, 1)),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: nehirIzgaraYatay,
        vertical: LifeTokens.space4,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(s.pickDate, style: LifeType.h2(context)),
                ),
              ),
              IconButton(
                key: const ValueKey('nehir-git-kapat'),
                tooltip: z.close,
                constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          Wrap(
            spacing: LifeTokens.space2,
            runSpacing: LifeTokens.space2,
            children: [
              for (final (id, etiket, gun) in cipler)
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: 48,
                    minWidth: 48,
                  ),
                  child: ActionChip(
                    key: ValueKey('nehir-git-cip-$id'),
                    label: Text(etiket),
                    onPressed: () => _git(gun),
                  ),
                ),
            ],
          ),
          const SizedBox(height: LifeTokens.space3),
          NehirAyIzgarasi(
            ay: _ay,
            secili: secili,
            bugun: bugun,
            sayi: (g) => ix?.kayitSayisi(g) ?? 0,
            strings: s,
            anahtarOnek: 'nehir-git-hucre-',
            baslikAnahtari: 'nehir-git-ay',
            onAy: (d) => setState(() => _ay = nehirAyKaydir(_ay, d)),
            onGun: _git,
          ),
        ],
      ),
    );
  }
}
