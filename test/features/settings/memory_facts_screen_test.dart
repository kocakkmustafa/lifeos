import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/features/brain/domain/memory_fact_classifier.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/settings/memory_facts_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

MemoryFact _fact(String content, {String? id}) => MemoryFact(
  id: id ?? content,
  content: content,
  addedAt: '2026-09-01T00:00:00Z',
);

class _Service extends MemoryFactsService {
  final facts = <MemoryFact>[_fact('First fact'), _fact('Second fact')];
  bool available = true;
  int addCalls = 0;
  int deleteCalls = 0;
  String? lastContent;
  String? lastCategory;
  double? lastConfidence;
  Future<MemoryFact> Function(String)? onAdd;
  Future<bool> Function(String)? onDelete;

  @override
  List<MemoryFact> all() => available ? List.of(facts) : [];

  @override
  List<MemoryFact>? snapshotIfAvailable() => available ? List.of(facts) : null;

  @override
  Future<MemoryFact> add({
    required String content,
    String? category,
    double confidence = 1,
  }) async {
    addCalls++;
    lastContent = content;
    lastCategory = category;
    lastConfidence = confidence;
    final fact = await (onAdd?.call(content) ?? Future.value(_fact(content)));
    facts.add(fact);
    return fact;
  }

  @override
  Future<bool> delete(String id) async {
    deleteCalls++;
    return await onDelete?.call(id) ?? false;
  }
}

class _Classifier extends MemoryFactClassifier {
  _Classifier() : super(const LocalAiServiceStub());
  int calls = 0;
  Future<MemoryFactClassification> Function()? onClassify;

  @override
  Future<MemoryFactClassification> classify(String content) async {
    calls++;
    return await onClassify?.call() ??
        const MemoryFactClassification(confidence: 1);
  }
}

Future<void> _pump(
  WidgetTester tester,
  _Service service,
  _Classifier classifier, {
  String locale = 'en',
}) async {
  tester.view.physicalSize = const Size(800, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        memoryFactsServiceProvider.overrideWithValue(service),
        memoryFactClassifierProvider.overrideWithValue(classifier),
        memoryClassifierAvailableProvider.overrideWith((_) async => false),
      ],
      child: MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const MemoryFactsScreen(),
      ),
    ),
  );
  await tester.pump();
}

String _draft(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

Future<void> _submit(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.tap(find.text('+'));
  await tester.pump();
}

void main() {
  for (final locale in ['en', 'tr']) {
    testWidgets('$locale memory empty copy is localized and promises only saved notes', (
      tester,
    ) async {
      final service = _Service()..facts.clear();
      await _pump(tester, service, _Classifier(), locale: locale);
      expect(
        find.text(
          locale == 'en'
              ? 'No saved notes yet. Add a note above to remember a preference or detail.'
              : 'Henüz kayıtlı not yok. Bir tercihi veya ayrıntıyı hatırlamak için yukarıdan not ekle.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          locale == 'en'
              ? 'Example: “I prefer morning workouts” or “I study best in a quiet room”.'
              : 'Örnek: “Sabah egzersizini tercih ederim” veya “En iyi sessiz bir odada çalışırım”.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          locale == 'en'
              ? 'These are your saved notes. You can add or remove them here.'
              : 'Bunlar kayıtlı notların. Buradan not ekleyebilir veya silebilirsin.',
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      '$locale memory added date and filtered empty state preserve user content',
      (tester) async {
        final service = _Service()..facts.add(_fact('User content — iş'));
        await _pump(tester, service, _Classifier(), locale: locale);
        expect(find.text('"User content — iş"'), findsOneWidget);
        expect(
          find.text(
            locale == 'en' ? 'Added 2026-09-01' : 'Eklenme: 2026-09-01',
          ),
          findsNWidgets(3),
        );
        final l10n = lookupAppLocalizations(Locale(locale));
        await tester.tap(find.text(l10n.settingsMemoryFilterHealth(0)));
        await tester.pump();
        expect(
          find.text(
            locale == 'en'
                ? 'No notes saved in this category yet.'
                : 'Bu kategoride henüz kayıtlı not yok.',
          ),
          findsOneWidget,
        );
        expect(service.facts, hasLength(3));
      },
    );

    final saveError = locale == 'tr'
        ? 'Kaydı doğrulayamadık. Yazdıklarını silmedik.'
        : 'We couldn’t confirm the save. We haven’t cleared your input.';
    final deleteError = locale == 'tr'
        ? 'Silme işlemini doğrulayamadık.'
        : 'We couldn’t confirm the deletion.';

    testWidgets(
      '$locale failed add keeps draft and releases the submit guard',
      (tester) async {
        final service = _Service()
          ..onAdd = (_) async => throw StateError('write failed');
        final classifier = _Classifier();
        await _pump(tester, service, classifier, locale: locale);
        await _submit(tester, 'A');
        await tester.pump(const Duration(milliseconds: 300));
        expect(_draft(tester), 'A');
        expect(find.text(saveError), findsOneWidget);
        expect(find.text('"First fact"'), findsOneWidget);
        expect(find.text('"A"'), findsNothing);
        expect(find.text('+'), findsOneWidget);
        await tester.tap(find.text('+'));
        await tester.pump();
        expect(service.addCalls, 2);
        expect(tester.takeException(), isNull);
      },
    );

    for (final throws in [false, true]) {
      testWidgets('$locale unconfirmed delete preserves rows; throws=$throws', (
        tester,
      ) async {
        final service = _Service();
        service.onDelete = (_) async {
          service.available = false;
          if (throws) throw StateError('delete failed');
          return false;
        };
        await _pump(tester, service, _Classifier(), locale: locale);
        await tester.tap(find.text('×').first);
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.text('"First fact"'), findsOneWidget);
        expect(find.text('"Second fact"'), findsOneWidget);
        expect(find.text(deleteError), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final edits in [
    <String>['B'],
    <String>['B', 'A'],
  ]) {
    testWidgets(
      'pending save preserves edited draft A → ${edits.join(' → ')}',
      (tester) async {
        final pending = Completer<MemoryFact>();
        final service = _Service()..onAdd = (_) => pending.future;
        await _pump(tester, service, _Classifier());
        await _submit(tester, 'A');
        for (final edit in edits) {
          await tester.enterText(find.byType(TextField), edit);
        }
        pending.complete(_fact('A'));
        await tester.pump();
        expect(_draft(tester), edits.last);
        expect(find.text('"A"'), findsOneWidget);
        expect(service.addCalls, 1);
      },
    );
  }

  testWidgets(
    'unchanged successful draft clears; selection-only change is not an edit',
    (tester) async {
      final pending = Completer<MemoryFact>();
      final service = _Service()..onAdd = (_) => pending.future;
      await _pump(tester, service, _Classifier());
      await _submit(tester, 'A');
      tester.widget<TextField>(find.byType(TextField)).controller!.selection =
          const TextSelection.collapsed(offset: 0);
      pending.complete(_fact('A'));
      await tester.pump();
      expect(_draft(tester), isEmpty);
      expect(find.text('"A"'), findsOneWidget);
    },
  );

  testWidgets('classification and write share one duplicate-submit guard', (
    tester,
  ) async {
    final classified = Completer<MemoryFactClassification>();
    final written = Completer<MemoryFact>();
    final classifier = _Classifier()..onClassify = () => classified.future;
    final service = _Service()..onAdd = (_) => written.future;
    await _pump(tester, service, classifier);
    await _submit(tester, 'A');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(classifier.calls, 1);
    classified.complete(
      const MemoryFactClassification(category: 'health', confidence: 0.7),
    );
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(service.addCalls, 1);
    written.complete(_fact('A'));
    await tester.pump();
    expect(service.lastCategory, 'health');
    expect(service.lastConfidence, 0.7);
  });

  testWidgets('classifier failure still records uncategorized user statement', (
    tester,
  ) async {
    final classifier = _Classifier()
      ..onClassify = () async => throw StateError('classifier unavailable');
    final service = _Service();
    await _pump(tester, service, classifier);
    await _submit(tester, 'A');
    await tester.pump();
    expect(service.lastContent, 'A');
    expect(service.lastCategory, isNull);
    expect(service.lastConfidence, 1);
    expect(_draft(tester), isEmpty);
  });

  testWidgets(
    'pending duplicate deletion is single-flight and removes only confirmed ID',
    (tester) async {
      final pending = Completer<bool>();
      final service = _Service()..onDelete = (_) => pending.future;
      await _pump(tester, service, _Classifier());
      await tester.tap(find.text('×').first);
      await tester.pump();
      await tester.tap(find.text('×').first);
      await tester.pump();
      expect(service.deleteCalls, 1);
      expect(find.text('"First fact"'), findsOneWidget);
      service.available = false;
      pending.complete(true);
      await tester.pumpAndSettle();
      expect(find.text('"First fact"'), findsNothing);
      expect(find.text('"Second fact"'), findsOneWidget);
    },
  );

  testWidgets(
    'pending write completes safely after screen and scope disposal',
    (tester) async {
      final pending = Completer<MemoryFact>();
      final service = _Service()..onAdd = (_) => pending.future;
      await _pump(tester, service, _Classifier());
      await _submit(tester, 'A');
      await tester.pumpWidget(const SizedBox.shrink());
      pending.complete(_fact('A'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'pending failed deletion is safe after screen and scope disposal',
    (tester) async {
      final pending = Completer<bool>();
      final service = _Service()..onDelete = (_) => pending.future;
      await _pump(tester, service, _Classifier());
      await tester.tap(find.text('×').first);
      await tester.pumpWidget(const SizedBox.shrink());
      pending.completeError(StateError('late failure'));
      await tester.pump();
      expect(tester.takeException(), isNull);
    },
  );
}
