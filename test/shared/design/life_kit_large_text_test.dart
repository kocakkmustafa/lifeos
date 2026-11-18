// LIFE-UI-09a: LifeRow.value ve LifeHeroCard mini değerleri 2x yazıda taşmaz.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/life_kit.dart';

Widget _host(double scale, Widget child) => MaterialApp(
  theme: buildAppTheme(),
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(scale)),
    child: Scaffold(body: SingleChildScrollView(child: child)),
  ),
);

void main() {
  testWidgets('LifeRow 2x: uzun başlık + değer alt alta, taşma yok', (t) async {
    t.view.physicalSize = const Size(320, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      _host(
        2,
        const LifeRow(title: 'Ortalama dinlenme nabzı', value: '58 atım/dk'),
      ),
    );
    expect(t.takeException(), isNull);
    final title = t.getTopLeft(find.text('Ortalama dinlenme nabzı'));
    final value = t.getTopLeft(find.text('58 atım/dk'));
    expect(value.dy, greaterThan(title.dy), reason: 'değer başlığın altında');
    expect(value.dx, title.dx);
  });

  testWidgets('LifeRow 1x: başlık solda, değer aynı satırda sağda', (t) async {
    t.view.physicalSize = const Size(320, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(_host(1, const LifeRow(title: 'Nabız', value: '58')));
    final title = t.getTopLeft(find.text('Nabız'));
    final value = t.getTopLeft(find.text('58'));
    expect(value.dy, closeTo(title.dy, 8));
    expect(value.dx, greaterThan(title.dx));
  });

  testWidgets('LifeHeroCard 2x: 3 mini değer dikey dizilir', (t) async {
    t.view.physicalSize = const Size(360, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      _host(
        2,
        const LifeHeroCard(
          label: 'Bugün',
          value: '72',
          stats: [
            LifeHeroStat('Uyku', '7 sa 30 dk'),
            LifeHeroStat('Adım', '8.420'),
            LifeHeroStat('Su', '1,8 L'),
          ],
        ),
      ),
    );
    expect(t.takeException(), isNull);
    final a = t.getTopLeft(find.text('7 sa 30 dk'));
    final b = t.getTopLeft(find.text('8.420'));
    final c = t.getTopLeft(find.text('1,8 L'));
    expect(b.dy, greaterThan(a.dy));
    expect(c.dy, greaterThan(b.dy));
    expect(b.dx, a.dx);
  });
}
