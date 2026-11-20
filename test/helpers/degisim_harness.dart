// LIFE-UX-05f ortak test yardımcıları: Değişimler ekranı sabit veriyle + golden
// karşılaştırıcısı (küçük sapma toleranslı, yazı tipi Ahem → platformdan bağımsız).
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';

/// Sabit "şimdi": veri 2026-05-01..06 aralığında → hafta/ay dolu.
final degisimSimdi = DateTime(2026, 5, 7, 12);

/// Veri yok senaryosu için uzak bir "şimdi" (aralıkta kayıt yok).
final degisimBosSimdi = DateTime(2026, 11, 12, 12);

Future<InMemoryBrainRepository> doluBeyin() async {
  final repo = InMemoryBrainRepository();
  final index = InMemorySemanticIndex();
  const sleep = {1: 6.0, 2: 7.0, 3: 8.0, 4: 5.0, 5: 9.0, 6: 7.0};
  const mood = {1: 6.0, 2: 7.0, 3: 8.0, 4: 5.0, 5: 9.0, 6: 7.0};
  Future<void> add(String kind, Map<int, double> m) async {
    for (final e in m.entries) {
      final at = DateTime(2026, 5, e.key, 21);
      final cell = Cell(
        id: '$kind-${e.key}',
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: kind,
        label: kind,
        occurredAt: at,
        recordedAt: at,
        provenance: Provenance.aiInferred,
        data: {'value': e.value},
      );
      await repo.upsertCell(cell);
      await index.put(cell.id, const [1.0, 0.0]);
    }
  }

  await add('sleep', sleep);
  await add('mood', mood);
  return repo;
}

/// Değişimler/içgörü ekranı kabuğu. Tüm erişilebilirlik tercihleri parametre.
Widget degisimKabugu({
  required InMemoryBrainRepository repo,
  required bool degisimler,
  required DateTime simdi,
  Brightness parlaklik = Brightness.light,
  bool camiAzalt = false,
  double metinOlcegi = 1,
  bool kalin = false,
}) {
  SharedPreferences.setMockInitialValues({});
  return ProviderScope(
    overrides: [brainRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(brightness: parlaklik),
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(metinOlcegi), boldText: kalin),
        child: AuroraSettings(
          reduceGlass: camiAzalt,
          reduceMotion: true,
          child: child!,
        ),
      ),
      home: BrainInsightsScreen(
        asTab: true,
        degisimler: degisimler,
        degisimSimdi: simdi,
      ),
    ),
  );
}

void telefonYuzeyi(WidgetTester t, {Size boyut = const Size(320, 640)}) {
  t.view.physicalSize = boyut;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

Future<void> cozumle(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 100));
  await t.pump(const Duration(milliseconds: 100));
}

/// Küçük (≤%1) piksel sapmasına izin veren karşılaştırıcı: yazı tipi Ahem ile
/// platformdan bağımsızdır; bulanıklık ve kenar yumuşatma farkı için tolerans.
class ToleransliKarsilastirici extends LocalFileComparator {
  ToleransliKarsilastirici(super.testFile, {this.tolerans = 0.01});
  final double tolerans;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final sonuc = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (!sonuc.passed && sonuc.diffPercent <= tolerans) return true;
    if (!sonuc.passed) {
      final hata = await generateFailureOutput(sonuc, golden, basedir);
      throw FlutterError(hata);
    }
    return true;
  }
}

ThemeData degisimTema(Brightness b) => buildAppTheme(brightness: b);

Widget degisimKapsa(Widget child, {required bool cam}) =>
    AuroraSettings(reduceGlass: cam, reduceMotion: true, child: child);
