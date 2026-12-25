// LIFE-UI-00: Gümüş Erik tema temeli — token değerleri, kontrast, cam kuralları,
// çubuk, hareket, bileşen kiti.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/motion.dart';
import 'package:lifeos/shared/design/tokens.dart';

double _oran(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + .05 : y + .05) / (x > y ? y + .05 : x + .05);
}

Widget _app(
  Widget child, {
  Brightness brightness = Brightness.light,
  bool highContrast = false,
  bool reduceGlass = false,
  bool lowPower = false,
  bool disableAnimations = false,
}) => MaterialApp(
  theme: buildAppTheme(brightness: brightness),
  home: MediaQuery(
    data: MediaQueryData(
      highContrast: highContrast,
      disableAnimations: disableAnimations,
    ),
    child: AuroraSettings(
      reduceGlass: reduceGlass,
      lowPower: lowPower,
      child: Scaffold(body: Center(child: child)),
    ),
  ),
);

int _blurSayisi(WidgetTester t) => t
    .widgetList<BackdropFilter>(find.byType(BackdropFilter))
    .where((w) => w.enabled)
    .length;

void main() {
  group('token değerleri (tablo, aynen)', () {
    const l = LifePalette.light, d = LifePalette.dark;
    test('açık', () {
      expect(l.bgPrimary, const Color(0xFFEDEFF3));
      expect(l.inkPrimary, const Color(0xFF15171C));
      expect(l.inkSecondary, const Color(0xFF545B68));
      expect(l.accent, const Color(0xFF5B2A4E));
      expect(l.accentSoft, const Color(0x145B2A4E));
      expect(l.copper, const Color(0xFFA8603A));
      expect(l.copperText, const Color(0xFF9A5532));
      expect(l.danger, const Color(0xFF9E3B4C));
      expect(l.glassCard, const Color(0x75FFFFFF));
      expect(l.glassFill, const Color(0x4DFFFFFF));
      expect(l.glassChat, const Color(0x73F0F2F6));
      expect(l.line, const Color(0x1415171C));
      expect(l.barTrack, const Color(0x1215171C));
      expect(l.barGradient, const [
        Color(0xFF8FA6E6),
        Color(0xFFB58BC6),
        Color(0xFFC98A62),
      ]);
    });
    test('koyu', () {
      expect(d.bgPrimary, const Color(0xFF0D0E12));
      expect(d.inkPrimary, const Color(0xFFEEF0F4));
      expect(d.inkSecondary, const Color(0xFFA3A8B3));
      expect(d.accent, const Color(0xFFD4A5C6));
      expect(d.accentText, const Color(0xFFE6C3DB));
      expect(d.accentSoft, const Color(0x21D4A5C6));
      expect(d.copper, const Color(0xFFE0A07A));
      expect(d.copperText, const Color(0xFFE8AE88));
      expect(d.danger, const Color(0xFFE6A0AD));
      expect(d.glassCard, const Color(0x6620222C));
      expect(d.glassFill, const Color(0x4D1E1F26));
      expect(d.glassChat, const Color(0x8016171C));
      expect(d.line, const Color(0x12FFFFFF));
      expect(d.barTrack, const Color(0x14FFFFFF));
      expect(d.barGradient, const [
        Color(0xFF6F8DE6),
        Color(0xFFC58FC0),
        Color(0xFFE3A27A),
      ]);
    });
    test('eski adlar kalıcı takma ad', () {
      expect(l.inkTertiary, l.inkSecondary);
      expect(d.inkTertiary, d.inkSecondary);
      expect(LifeTokens.accent, l.accent);
    });
  });

  group('kontrast >= 4.5:1', () {
    for (final e in {
      'açık': LifePalette.light,
      'koyu': LifePalette.dark,
    }.entries) {
      test(e.key, () {
        final p = e.value;
        final yuzeyler = <String, Color>{
          'zemin': p.bgPrimary,
          'yükseltilmiş': p.solidOf(p.bgElevated),
          'girinti': p.solidOf(p.bgInset),
          'kart camı': p.solidOf(p.glassCard),
          'cam dolgu': p.solidOf(p.glassFill),
          'sohbet camı': p.solidOf(p.glassChat),
          'seçili': p.solidOf(p.accentSoft),
        };
        final metinler = <String, Color>{
          'metin': p.inkPrimary,
          'ikincil': p.inkSecondary,
          'erik yazı': p.accentText,
          'bakır yazı': p.copperText,
          'hata': p.danger,
        };
        for (final y in yuzeyler.entries) {
          for (final m in metinler.entries) {
            // Bakır yazı veri vurgusudur; seçili (erik yumuşak) zemin üstünde
            // kullanılmaz (tasarım sistemi: seçim erik, vurgu bakır).
            if (m.key == 'bakır yazı' && y.key == 'seçili') continue;
            expect(
              _oran(m.value, y.value),
              greaterThanOrEqualTo(4.5),
              reason: '${e.key}: ${m.key} / ${y.key}',
            );
          }
        }
        expect(_oran(p.onAccent, p.accent), greaterThanOrEqualTo(4.5));
      });
    }
  });

  group('yazı ölçeği', () {
    testWidgets('rolleri ve en küçük 12', (t) async {
      late BuildContext c;
      await t.pumpWidget(
        _app(
          Builder(
            builder: (context) {
              c = context;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(LifeType.hero(c).fontSize, 40);
      expect(LifeType.hero(c).fontWeight, FontWeight.w600);
      expect(LifeType.h2(c).fontSize, 20);
      expect(LifeType.h2(c).fontWeight, FontWeight.w600);
      expect(LifeType.h1(c).fontSize, 32);
      expect(LifeType.caption(c).fontSize, 13);
      expect(LifeType.label(c).fontSize, 12);
      expect(LifeType.label(c).letterSpacing, closeTo(0.72, 1e-9));
      expect(LifeType.numLarge(c).fontFeatures, isNotEmpty);
      for (final s in [
        LifeType.hero(c),
        LifeType.h1(c),
        LifeType.h2(c),
        LifeType.body(c),
        LifeType.caption(c),
        LifeType.label(c),
        LifeType.sectionLabel(c),
        LifeType.numCaption(c),
      ]) {
        expect(s.fontSize, greaterThanOrEqualTo(LifeType.minSize));
      }
    });
    test('Türkçe büyük harf', () {
      expect(LifeType.upper('bugün işlem', const Locale('tr')), 'BUGÜN İŞLEM');
      expect(LifeType.upper('ılık', const Locale('tr')), 'ILIK');
      expect(LifeType.upper('title', const Locale('en')), 'TITLE');
    });
  });

  group('cam kuralları', () {
    testWidgets('blur yalnız hero 24 / dok 28 / sayfa 32; kart blur\'suz', (
      t,
    ) async {
      expect(GlassLevel.card.blur, 0);
      expect(GlassLevel.hero.blur, 24);
      expect(GlassLevel.dock.blur, 28);
      expect(GlassLevel.sheet.blur, 32);
      await t.pumpWidget(
        _app(const LifeGlass(level: GlassLevel.card, child: Text('k'))),
      );
      expect(find.byType(BackdropFilter), findsNothing);
      await t.pumpWidget(
        _app(const LifeGlass(level: GlassLevel.hero, child: Text('h'))),
      );
      expect(_blurSayisi(t), 1);
      expect(find.byType(ClipRRect), findsWidgets);
    });

    for (final durum in ['camı azalt', 'yüksek kontrast', 'düşük güç']) {
      testWidgets('$durum: blur kapanır, aynı tonda opak, ölçü aynı', (
        t,
      ) async {
        const kutu = ValueKey('cam');
        Widget cam(bool kapali) => _app(
          const LifeGlass(
            key: kutu,
            level: GlassLevel.dock,
            child: SizedBox(width: 120, height: 40),
          ),
          reduceGlass: kapali && durum == 'camı azalt',
          highContrast: kapali && durum == 'yüksek kontrast',
          lowPower: kapali && durum == 'düşük güç',
        );
        await t.pumpWidget(cam(false));
        final boy = t.getSize(find.byKey(kutu));
        expect(_blurSayisi(t), 1);
        await t.pumpWidget(cam(true));
        expect(_blurSayisi(t), 0);
        expect(t.getSize(find.byKey(kutu)), boy);
        final dekor = t
            .widgetList<DecoratedBox>(
              find.descendant(
                of: find.byKey(kutu),
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((w) => w.decoration)
            .whereType<BoxDecoration>()
            .firstWhere((x) => x.color != null);
        expect(dekor.color!.a, 1);
      });
    }

    testWidgets('BackdropGroup altında gruplanır', (t) async {
      await t.pumpWidget(
        _app(
          const LifeGlassGroup(
            child: Column(
              children: [
                LifeGlass(level: GlassLevel.hero, child: Text('a')),
                LifeGlass(level: GlassLevel.dock, child: Text('b')),
              ],
            ),
          ),
        ),
      );
      expect(find.byType(BackdropGroup), findsOneWidget);
      expect(_blurSayisi(t), 2);
    });
  });

  group('çubuk ve hareket', () {
    test('hareket sabitleri', () {
      expect(LifeMotion.enter, const Duration(milliseconds: 600));
      expect(LifeMotion.enterOffset, 14);
      expect(LifeMotion.bar, const Duration(seconds: 1));
      expect(LifeMotion.press, const Duration(milliseconds: 120));
      expect(LifeMotion.pressScale, .97);
      expect(LifeMotion.tab, const Duration(milliseconds: 150));
    });

    testWidgets('LifeBar 8 px hap, geçişli dolgu, yüzde anlamı', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(
        _app(const SizedBox(width: 200, child: LifeBar(value: .5))),
      );
      expect(t.getSize(find.byType(LifeBar)).height, 8);
      final fill = t
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .map((w) => w.decoration)
          .whereType<BoxDecoration>()
          .firstWhere((x) => x.gradient != null);
      expect((fill.gradient! as LinearGradient).colors, [
        const Color(0xFF8FA6E6),
        const Color(0xFFB58BC6),
        const Color(0xFFC98A62),
      ]);
      expect(find.bySemanticsLabel(RegExp('')), findsWidgets);
      // The spoken value follows the app language (lifePercent): Turkish
      // puts the sign first, English after the number.
      expect(t.getSemantics(find.byType(LifeBar)).value, '%50');
      Intl.defaultLocale = 'en';
      addTearDown(() => Intl.defaultLocale = null);
      await t.pumpWidget(
        _app(
          const SizedBox(width: 200, child: LifeBar(value: .5, key: Key('en'))),
        ),
      );
      expect(t.getSemantics(find.byType(LifeBar)).value, '50%');
      h.dispose();
    });

    testWidgets('çubuk 1 sn dolar; hareketi azalt anında', (t) async {
      double genislik() => t
          .getSize(
            find
                .descendant(
                  of: find.byType(LifeBar),
                  matching: find.byType(SizedBox),
                )
                .last,
          )
          .width;
      Widget bar(bool az) => _app(
        const SizedBox(width: 200, child: LifeBar(value: 1, animate: true)),
        disableAnimations: az,
      );
      await t.pumpWidget(bar(false));
      expect(genislik(), lessThan(200));
      await t.pump(const Duration(seconds: 1));
      expect(genislik(), closeTo(200, .01));
      await t.pumpWidget(bar(true));
      expect(genislik(), closeTo(200, .01));
    });

    testWidgets('LifeEnter: 600 ms 14 px; azaltılmışta yalnız 150 ms solma', (
      t,
    ) async {
      Offset konum() => t.getTopLeft(find.byKey(const ValueKey('e')));
      Widget e(bool az) => _app(
        const LifeEnter(
          child: SizedBox(key: ValueKey('e'), width: 10, height: 10),
        ),
        disableAnimations: az,
      );
      await t.pumpWidget(e(false));
      final y0 = konum().dy;
      await t.pump(const Duration(milliseconds: 1));
      final basla = konum().dy;
      await t.pump(const Duration(milliseconds: 700));
      expect(konum().dy, lessThan(basla));
      expect(basla - konum().dy, closeTo(14, 1));
      expect(y0, greaterThan(0));
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(e(true));
      await t.pump(const Duration(milliseconds: 1));
      final azBasla = konum().dy;
      await t.pump(const Duration(milliseconds: 200));
      expect(konum().dy, azBasla);
    });

    testWidgets('LifePress basışta %97', (t) async {
      await t.pumpWidget(
        _app(
          LifePress(
            onTap: () {},
            child: Container(
              key: const ValueKey('p'),
              width: 100,
              height: 100,
              color: Colors.red,
            ),
          ),
        ),
      );
      final g = await t.startGesture(
        t.getCenter(find.byKey(const ValueKey('p'))),
      );
      await t.pump(const Duration(milliseconds: 130));
      expect(t.getSize(find.byKey(const ValueKey('p'))).width, 100);
      final scale = t
          .widget<AnimatedScale>(
            find.descendant(
              of: find.byType(LifePress),
              matching: find.byType(AnimatedScale),
            ),
          )
          .scale;
      expect(scale, .97);
      await g.up();
      await t.pump(const Duration(milliseconds: 130));
    });
  });

  group('bileşen kiti', () {
    testWidgets('LifeChip dokunma alanı >= 48 dp', (t) async {
      var n = 0;
      await t.pumpWidget(
        _app(LifeChip(label: 'Hafta', selected: true, onTap: () => n++)),
      );
      final s = t.getSize(find.byType(InkWell));
      expect(s.height, greaterThanOrEqualTo(48));
      expect(s.width, greaterThanOrEqualTo(48));
      await t.tap(find.text('Hafta'));
      expect(n, 1);
    });

    testWidgets('LifeRow >= 56 dp, LifeCard blur\'suz, hero tek blur', (
      t,
    ) async {
      await t.pumpWidget(
        _app(
          const SizedBox(
            width: 320,
            child: Column(
              children: [
                LifeCard(
                  title: 'Başlık',
                  child: LifeRow(title: 'Satır', value: '12.430 ₺'),
                ),
                LifeHeroCard(
                  label: 'bugün',
                  value: '%62',
                  caption: 'alt satır',
                  progress: .62,
                  stats: [LifeHeroStat('adım', '4.000')],
                ),
              ],
            ),
          ),
        ),
      );
      expect(t.getSize(find.byType(LifeRow)).height, greaterThanOrEqualTo(56));
      expect(_blurSayisi(t), 1);
      expect(find.text('BUGÜN'), findsOneWidget);
    });

    testWidgets('LifeDock: 64 dp, tek cam 28, 32 köşe, logo 48 dp, 4 sekme', (
      t,
    ) async {
      final h = t.ensureSemantics();
      String sel = 'bugun';
      var logo = 0;
      await t.pumpWidget(
        _app(
          SizedBox(
            width: 360,
            child: StatefulBuilder(
              builder: (context, set) => LifeDock(
                selectedId: sel,
                onChanged: (id) => set(() => sel = id),
                onLogoTap: () => logo++,
                items: const [
                  LifeDockItem('bugun', 'Bugün', Icons.today_outlined),
                  LifeDockItem('kesfet', 'Keşfet', Icons.explore_outlined),
                  LifeDockItem('icgoru', 'İçgörü', Icons.lightbulb_outline),
                  LifeDockItem('ben', 'Ben', Icons.person_outline),
                ],
              ),
            ),
          ),
        ),
      );
      expect(t.getSize(find.byType(LifeDock)).height, 64);
      expect(_blurSayisi(t), 1);
      expect(
        t.widget<ClipRRect>(find.byType(ClipRRect).first).borderRadius,
        BorderRadius.circular(32),
      );
      expect(t.getSize(find.byType(LifeLogoButton)).width, 48);
      expect(t.getSize(find.byType(LifeLogoButton)).height, 48);
      await t.tap(find.byType(LifeLogoButton));
      expect(logo, 1);
      await t.tap(find.text('Ben'));
      await t.pump(LifeMotion.tab);
      expect(sel, 'ben');
      expect(
        t.getSemantics(find.bySemanticsLabel('Ben')),
        matchesSemantics(
          label: 'Ben',
          isButton: true,
          isSelected: true,
          hasTapAction: true,
          hasSelectedState: true,
          hasEnabledState: false,
          isFocusable: false,
        ),
      );
      h.dispose();
    });
  });

  group('erişilebilirlik kılavuzları', () {
    for (final b in Brightness.values) {
      testWidgets('kit ${b.name}: kontrast + 48 dp + etiket', (t) async {
        final h = t.ensureSemantics();
        await t.pumpWidget(
          _app(
            SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LifeCard(
                    title: 'Kart',
                    child: LifeRow(
                      title: 'Satır',
                      subtitle: 'yardımcı',
                      value: '1',
                    ),
                  ),
                  LifeChip(label: 'Hafta', onTap: () {}),
                  LifeChip(label: 'Ay', selected: true, onTap: () {}),
                  LifeDock(
                    selectedId: 'a',
                    onChanged: (_) {},
                    onLogoTap: () {},
                    items: const [
                      LifeDockItem('a', 'Bugün', Icons.today_outlined),
                      LifeDockItem('b', 'Keşfet', Icons.explore_outlined),
                      LifeDockItem('c', 'İçgörü', Icons.lightbulb_outline),
                      LifeDockItem('d', 'Ben', Icons.person_outline),
                    ],
                  ),
                ],
              ),
            ),
            brightness: b,
          ),
        );
        await expectLater(t, meetsGuideline(textContrastGuideline));
        await expectLater(t, meetsGuideline(androidTapTargetGuideline));
        await expectLater(t, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        h.dispose();
      });
    }
  });
}
