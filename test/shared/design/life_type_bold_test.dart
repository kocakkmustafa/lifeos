// LIFE-UX-05f — LifeType genel kalın metin desteği; kapalıyken stil değişmez.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/tokens.dart';

void main() {
  Future<Map<String, TextStyle>> stiller(WidgetTester t, bool kalin) async {
    late Map<String, TextStyle> sonuc;
    await t.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        builder: (c, ch) => MediaQuery(
          data: MediaQuery.of(c).copyWith(boldText: kalin),
          child: ch!,
        ),
        home: Builder(
          builder: (context) {
            sonuc = {
              'h1': LifeType.h1(context),
              'h2': LifeType.h2(context),
              'hero': LifeType.hero(context),
              'sectionLabel': LifeType.sectionLabel(context),
              'body': LifeType.body(context),
              'caption': LifeType.caption(context),
              'aiVoice': LifeType.aiVoice(context),
              'numLarge': LifeType.numLarge(context),
              'numInline': LifeType.numInline(context),
              'numCaption': LifeType.numCaption(context),
            };
            return const SizedBox();
          },
        ),
      ),
    );
    return sonuc;
  }

  testWidgets('kalın metin açık: tüm LifeType stilleri bold', (t) async {
    final s = await stiller(t, true);
    for (final e in s.entries) {
      expect(e.value.fontWeight, FontWeight.bold, reason: e.key);
    }
  });

  testWidgets('kalın metin kapalı: mevcut ağırlıklar korunur', (t) async {
    final s = await stiller(t, false);
    expect(s['h1']!.fontWeight, FontWeight.w500);
    expect(s['sectionLabel']!.fontWeight, FontWeight.w600);
    expect(s['aiVoice']!.fontWeight, FontWeight.w400);
    expect(s['body']!.fontWeight, isNot(FontWeight.bold));
    expect(s['caption']!.fontWeight, isNot(FontWeight.bold));
    // Boyut/aralık değişmedi.
    expect(s['h1']!.fontSize, 28);
    expect(s['body']!.height, 1.55);
  });

  testWidgets('MediaQuery yokken (bağlamsız) çökmez, kalın sayılmaz', (
    t,
  ) async {
    late TextStyle st;
    await t.pumpWidget(
      Theme(
        data: buildAppTheme(),
        child: Builder(
          builder: (context) {
            st = LifeType.body(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(st.fontWeight, isNot(FontWeight.bold));
  });
}
