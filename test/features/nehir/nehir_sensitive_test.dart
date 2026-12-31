// The Day River shows sensitive records only once the person turns that on.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/private_preferences_erasure.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_sensitive.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';

import 'nehir_test_harness.dart';

DateTime _gun(int fark) {
  final b = nehirBugun();
  return DateTime(b.year, b.month, b.day + fark);
}

class _Gunluk extends JournalProvider {
  _Gunluk(List<JournalEntry> eski) {
    state = state.copyWith(entries: eski, isLoading: false);
  }
}

const _gizliMetinler = [
  'İlaç al',
  'Annemi ara',
  'Kahve 45 TL',
  'Diş randevusu',
  'Su 250 ml',
];

Future<NehirOrtam> _ortam(WidgetTester t) async {
  final o = bellekOrtami();
  await t.runAsync(() async {
    for (final (ad, alan) in [
      ('İlaç al', 'health'),
      ('Annemi ara', 'life'),
      ('Matematik çalış', 'education'),
    ]) {
      final id = await o.repo.createCustom(
        name: ad,
        moduleType: alan,
        frequency: 'Her gün',
      );
      await o.repo.markCompleted(id, _gun(0));
    }
  });
  return o;
}

Future<void> _kur(WidgetTester t, {List<Override> ek = const []}) async {
  final o = await _ortam(t);
  await pumpNehir(
    t,
    o,
    hassas: false,
    ekOverride: ek,
    adaylar: [
      onayliAday(CandidateKind.expense, 'Kahve 45 TL', _gun(0), amount: 45),
      onayliAday(CandidateKind.appointment, 'Diş randevusu', _gun(0)),
    ],
    saglik: SahteSaglikDeposu(
      baslangic: [
        DailyEntry(
          id: 'su1',
          date: _gun(0),
          module: 'health',
          trackerType: TrackerTypes.hydrationMl,
          value: 250,
          unit: 'ml',
          source: EntrySources.manual,
          createdAt: _gun(0).add(const Duration(minutes: 1)),
        ),
      ],
    ),
  );
}

Future<void> _degistir(WidgetTester t) async {
  final dugme = find.byKey(const ValueKey('nehir-hassas'));
  await t.ensureVisible(dugme);
  await t.tap(dugme);
  await settleAsync(t);
}

String _ozetMetni(WidgetTester t) => t
    .widgetList<Text>(
      find.descendant(
        of: find.byKey(const ValueKey('nehir-ozet')),
        matching: find.byType(Text),
      ),
    )
    .map((w) => w.data)
    .join(' | ');

String _hucre(WidgetTester t, String onek) => t
    .widgetList<Text>(
      find.descendant(
        of: find.byKey(ValueKey('$onek${gunAnahtari(_gun(0))}')),
        matching: find.byType(Text),
      ),
    )
    .map((w) => w.data)
    .join(' | ');

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ScopeService.setCurrentUserId(null);
  });
  tearDown(() => ScopeService.setCurrentUserId(null));

  testWidgets('off by default: only study routines, no title and no count', (
    t,
  ) async {
    await _kur(t);
    expect(find.text('Matematik çalış'), findsOneWidget);
    for (final m in _gizliMetinler) {
      expect(find.textContaining(m), findsNothing, reason: m);
    }
    final ozet = _ozetMetni(t);
    expect(ozet, contains(nehirTr.l.nehirSummaryRoutines(1, 1)));
    expect(ozet, isNot(contains(nehirTr.l.nehirSummaryRecords(2))));
    expect(ozet, isNot(contains('250')));
  });

  testWidgets('turning it on shows the records, turning it off hides them', (
    t,
  ) async {
    await _kur(t);
    await _degistir(t);
    for (final m in ['İlaç al', 'Annemi ara', 'Kahve 45 TL', 'Diş randevusu']) {
      expect(find.text(m), findsOneWidget, reason: m);
    }
    expect(_ozetMetni(t), contains(nehirTr.l.nehirSummaryRecords(2)));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(nehirHassasAnahtari('guest')), isTrue);

    await _degistir(t);
    for (final m in _gizliMetinler) {
      expect(find.textContaining(m), findsNothing, reason: m);
    }
    expect(prefs.getBool(nehirHassasAnahtari('guest')), isFalse);
  });

  testWidgets('the choice belongs to the account that made it', (t) async {
    SharedPreferences.setMockInitialValues({nehirHassasAnahtari('a'): true});
    ScopeService.setCurrentUserId('b');
    await _kur(t);
    expect(find.text('Kahve 45 TL'), findsNothing);
    expect(
      t
          .widget<SwitchListTile>(find.byKey(const ValueKey('nehir-hassas')))
          .value,
      isFalse,
    );
  });

  testWidgets('a stored choice is applied to its account', (t) async {
    SharedPreferences.setMockInitialValues({nehirHassasAnahtari('a'): true});
    ScopeService.setCurrentUserId('a');
    await _kur(t);
    expect(find.text('Kahve 45 TL'), findsOneWidget);
  });

  testWidgets('week, month and date cells count what is shown', (t) async {
    await _kur(t);
    for (final zoom in ['hafta', 'ay']) {
      await t.tap(find.byKey(ValueKey('nehir-zoom-$zoom')));
      await settleAsync(t);
      expect(_hucre(t, 'nehir-hucre-'), contains('● 1'), reason: zoom);
    }
    await t.tap(find.byKey(const ValueKey('nehir-tarih-ikon')));
    await settleAsync(t);
    expect(_hucre(t, 'nehir-git-hucre-'), contains('● 1'));
  });

  testWidgets('the areas sheet keeps the area names without their counts', (
    t,
  ) async {
    await _kur(t);
    await t.tap(find.byKey(const ValueKey('nehir-alanlar')));
    await settleAsync(t);
    for (final k in ['finance', 'health', 'assets']) {
      expect(find.byKey(ValueKey('nehir-alan-$k')), findsOneWidget);
      expect(find.byKey(ValueKey('nehir-alan-ozet-$k')), findsNothing);
    }
    expect(
      t.widget<Text>(find.byKey(const ValueKey('nehir-alan-ozet-life'))).data,
      nehirTr.l.nehirAreaLifeRoutines(1),
    );
  });

  testWidgets('past journal entries stay hidden while it is off', (t) async {
    final gunluk = _Gunluk([
      JournalEntry.create(
        date: _gun(-1),
        title: 'x',
        content: 'Doktorla konuştum',
      ),
    ]);
    await _kur(t, ek: [journalProvider.overrideWith((ref) => gunluk)]);
    // Yesterday, through the date picker.
    await t.tap(find.byKey(const ValueKey('nehir-tarih-ikon')));
    await settleAsync(t);
    if (_gun(-1).month != _gun(0).month) {
      await t.tap(find.byKey(const ValueKey('nehir-git-ay-onceki')));
      await t.pumpAndSettle();
    }
    await t.tap(
      find.byKey(ValueKey('nehir-git-hucre-${gunAnahtari(_gun(-1))}')),
    );
    await settleAsync(t);
    expect(find.text('Doktorla konuştum'), findsNothing);
    expect(find.byKey(const ValueKey('nehir-gunluk-gizli')), findsOneWidget);
    await _degistir(t);
    expect(find.text('Doktorla konuştum'), findsOneWidget);
  });

  test('erasing a guest removes the choice', () async {
    SharedPreferences.setMockInitialValues({
      nehirHassasAnahtari('guest'): true,
    });
    await BackupLifecycle.wipe(PrivatePreferencesErasure.wipeGuest);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(nehirHassasAnahtari('guest')), isFalse);
  });
}
