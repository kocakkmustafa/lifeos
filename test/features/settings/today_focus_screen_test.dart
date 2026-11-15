import 'dart:ui' as ui;

// LIFE-P0-04b: Ayarlar > Bugün odak alanları. Seç -> kaydet -> Bugün sırası.
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/today/priority/today_focus.dart';
import 'package:lifeos/features/settings/today_focus_screen.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/today_priority_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../support/in_memory_capture_candidate_store.dart';
import '../../support/in_memory_today_focus_store.dart';

CaptureCandidate _item(CandidateKind kind, String raw, int dayOffset) {
  final n = DateTime.now();
  return CaptureCandidate(
    kind: kind,
    raw: raw,
    date: DateTime(n.year, n.month, n.day + dayOffset),
    status: CandidateStatus.confirmed,
    provenance: SourceProvenance(
      source: CaptureSource.userManual,
      sourceRef: raw,
      createdAt: n,
      confidence: 1,
      userConfirmed: true,
      confirmedAt: n,
    ),
  );
}

void main() {
  tearDown(() => ScopeService.setCurrentUserId(null));

  testWidgets('seç -> kaydet: saklanır ve Bugün sırası değişir; boş = genel', (
    tester,
  ) async {
    ScopeService.setCurrentUserId('focus-ui-user');
    final cands = InMemoryCaptureCandidateStore();
    final owner = currentCaptureOwnerRef();
    await cands.write(_item(CandidateKind.bill, 'fatura', 2), ownerRef: owner);
    await cands.write(
      _item(CandidateKind.warranty, 'garanti', 1),
      ownerRef: owner,
    );
    final focus = InMemoryTodayFocusStore();
    final container = ProviderContainer(
      overrides: [
        captureCandidateStoreProvider.overrideWithValue(cands),
        todayFocusStoreProvider.overrideWithValue(focus),
      ],
    );
    container.listen(todayPriorityCardsProvider, (_, _) {});
    Future<List<String>> order() async => [
      for (final c in await container.read(todayPriorityCardsProvider.future))
        c.candidate.raw,
    ];

    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TodayFocusScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Başlangıç: seçim yok -> genel sıralama ipucu + eski sıra.
    expect(find.byKey(const ValueKey('today-focus-general-hint')), findsOne);
    expect(await order(), ['fatura', 'garanti']);

    await tester.tap(find.text('Garantiler'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('today-focus-general-hint')),
      findsNothing,
    );
    // Semantics: seçili öğe `selected` bayrağı taşır ve dokunulabilir.
    final node = tester.getSemantics(find.text('Garantiler'));
    expect(node.flagsCollection.isSelected, ui.Tristate.isTrue);
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    // Kaydetmeden saklanmaz.
    expect(focus.writes, 0);

    await tester.tap(find.byKey(const ValueKey('today-focus-save')));
    await tester.pumpAndSettle();
    expect(focus.current, {TodayFocusArea.warranties});
    expect(await order(), ['garanti', 'fatura']);

    // Seçimi kaldır -> kaydet -> boş = eski genel sıralama.
    await tester.tap(find.text('Garantiler'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('today-focus-save')));
    await tester.pumpAndSettle();
    expect(focus.current, isEmpty);
    expect(await order(), ['fatura', 'garanti']);

    await tester.pumpWidget(const SizedBox());
    container.dispose(); // gece yarısı zamanlayıcısı test bitmeden kapanır
    semantics.dispose();
  });
}
