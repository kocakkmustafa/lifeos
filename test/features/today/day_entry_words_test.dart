// L2-214 — a day entry leads back to the sentence it was made from: the id
// the writer gives the entry is the one the words are looked up by.
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/day_entry_words.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/capture_finance_once.dart';

import '../ui04/ui04_harness.dart';

class _NoBox extends Fake implements Box<Map<dynamic, dynamic>> {}

class _Entries extends MemoryEntries {
  @override
  Future<Box<Map<dynamic, dynamic>>> ensureBoxOpen() async => _NoBox();
}

void main() {
  final at = DateTime(2026, 11, 18, 9, 30);

  CaptureCandidate told(
    CandidateKind kind,
    String raw,
    double amount, {
    String owner = 'guest',
  }) => withCaptureKey(
    CaptureCandidate(
      kind: kind,
      raw: raw,
      amount: amount,
      unit: kind == CandidateKind.water ? 'ml' : null,
      provenance: SourceProvenance(
        source: CaptureSource.userManual,
        createdAt: at,
        confidence: 1,
      ),
    ),
    ownerRef: owner,
  );

  Future<String> written(CaptureCandidate c, String type, String owner) async {
    final repo = _Entries();
    await captureHealthEntryOnce(
      repo,
      repo.addEntry,
      trackerType: type,
      value: c.amount!,
      unit: c.unit,
      date: at,
      key: surfaceKey(owner, c.provenance.effectiveRef!),
    );
    return repo.records.single.id;
  }

  test('water and sleep find their own sentence, money is not in it', () async {
    final water = told(CandidateKind.water, ' I drank 300 ml of water ', 300);
    final night = told(CandidateKind.sleep, 'slept 7 hours', 7);
    final money = told(CandidateKind.expense, 'coffee 3 dollars', 3);
    final words = dayEntryWords([water, night, money], 'guest');
    expect(words, {
      await written(water, TrackerTypes.hydrationMl, 'guest'):
          'I drank 300 ml of water',
      await written(night, TrackerTypes.sleepTstMin, 'guest'): 'slept 7 hours',
    });
  });

  test('the words of one owner are not found for another', () async {
    final water = told(CandidateKind.water, 'I drank 300 ml', 300);
    final id = await written(water, TrackerTypes.hydrationMl, 'guest');
    expect(dayEntryWords([water], 'acct:other'), isNot(contains(id)));
  });
}
