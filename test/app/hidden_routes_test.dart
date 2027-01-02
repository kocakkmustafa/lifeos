// L2-199: anahtarla gizlenen ve hiçbir ekranın bağlanmadığı yollar, yayın
// derlemesinde bağlantıyla da açılamaz. Liste: tool/policy/build_settings.json.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/config/runtime_flags.dart';

/// Yayın derlemesinin rota tablosu: her anahtar listedeki mağaza değerinde.
GoRouter _magaza() => buildAppRouter(
  nehirEnabled: false,
  cashflowForecastEnabled: true,
  mcpEnabled: false,
  unlinkedScreens: false,
);

GoRouter _hepsiAcik() => buildAppRouter(
  nehirEnabled: true,
  cashflowForecastEnabled: true,
  mcpEnabled: true,
  unlinkedScreens: true,
  healthAnalysis: true,
);

Set<String> _yollar(List<RouteBase> rotalar) => {
  for (final r in rotalar) ...[if (r is GoRoute) r.path, ..._yollar(r.routes)],
};

/// Mağaza derlemesinde kapalı kalan kayıtların yolları.
Set<String> _gizliListe() {
  final liste =
      jsonDecode(File('tool/policy/build_settings.json').readAsStringSync())
          as Map<String, dynamic>;
  return {
    for (final bolum in ['defines', 'derived'])
      for (final kayit in (liste[bolum] as Map<String, dynamic>).values)
        if ((kayit as Map<String, dynamic>)['store'] != 'on')
          ...(kayit['routes'] as List).cast<String>(),
    // A constant that is off closes its addresses too.
    for (final kayit in (liste['constants'] as Map<String, dynamic>).values)
      if ((kayit as Map<String, dynamic>)['value'] == false)
        ...(kayit['routes'] as List? ?? const []).cast<String>(),
  };
}

Future<bool> _acilir(WidgetTester t, GoRouter r, String adres) async {
  await t.pumpWidget(const SizedBox());
  final ctx = t.element(find.byType(SizedBox));
  final m = await r.routeInformationParser
      .parseRouteInformationWithDependencies(
        RouteInformation(uri: Uri.parse(adres)),
        ctx,
      );
  return !m.isError;
}

void main() {
  test('anahtarların açtığı yollar listedekilerle birebir aynı', () {
    final magaza = _magaza();
    final acik = _hepsiAcik();
    addTearDown(magaza.dispose);
    addTearDown(acik.dispose);
    final gizli = _yollar(
      acik.configuration.routes,
    ).difference(_yollar(magaza.configuration.routes));
    expect(gizli, _gizliListe());
    expect(
      gizli,
      containsAll(['/nehir', '/settings/mcp', '/health/analytics']),
    );
  });

  testWidgets('mağaza tablosunda gizli yol hiçbir bağlantı biçimiyle açılmaz', (
    t,
  ) async {
    final magaza = _magaza();
    final acik = _hepsiAcik();
    addTearDown(magaza.dispose);
    addTearDown(acik.dispose);
    for (final yol in _gizliListe()) {
      for (final adres in [
        yol,
        '$yol?enabled=true',
        '$yol/',
        'io.supabase.lifeos://uygulama$yol',
        'lifeos://uygulama$yol',
        'lifeos:$yol',
      ]) {
        expect(await _acilir(t, magaza, adres), isFalse, reason: adres);
      }
      // Karşı örnek: anahtar açıkken aynı bağlantı çalışır.
      final baglanti = 'io.supabase.lifeos://uygulama$yol';
      expect(await _acilir(t, acik, baglanti), isTrue, reason: baglanti);
    }
    for (final yol in ['/settings', '/finance/forecast']) {
      expect(await _acilir(t, magaza, 'lifeos://uygulama$yol'), isTrue);
    }
  });

  test('ayarsız derlemede yalnız bağlantısız ekranlar açık (yayın değil)', () {
    final varsayilan = buildAppRouter();
    final beklenen = buildAppRouter(
      nehirEnabled: false,
      cashflowForecastEnabled: false,
      mcpEnabled: false,
      unlinkedScreens: true,
    );
    addTearDown(varsayilan.dispose);
    addTearDown(beklenen.dispose);
    expect(kUnlinkedScreens, isTrue);
    expect(
      _yollar(varsayilan.configuration.routes),
      _yollar(beklenen.configuration.routes),
    );
  });
}
