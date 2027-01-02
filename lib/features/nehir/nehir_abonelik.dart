// L2-058 (M20) — a subscription told in the quick entry ("Netflix aboneliğim
// aylık 229 TL"): the offer on the confirm strip and its write into the
// subscriptions table that exists. Only a sentence that is clear in name, sum,
// currency and rhythm is offered (`captureSubscriptionOf`); nothing is written
// before the person says yes, and never a money movement.
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/application/story/story_kind_support.dart' show storyDay;
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureExplicitCurrencyCode;
import 'package:lifeos/domain/compute/quick_capture_subscription.dart';
import 'package:lifeos/domain/story/currency_digits.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// The name and the rhythm stand in the edit history of the candidate, like
/// the open day (`kNehirGunSor`): they are kept with the draft, and the table
/// of the drafts stays as it is.
const kNehirAbonelikAd = 'sub_name';
const kNehirAbonelikDonem = 'sub_period';

/// Marks in the history that are no correction by the person.
const kNehirAbonelikIzleri = {kNehirAbonelikAd, kNehirAbonelikDonem};

extension NehirAbonelikAdayi on CaptureCandidate {
  String? _iz(String alan) => provenance.editHistory
      .where((e) => e.field == alan)
      .map((e) => e.to)
      .firstOrNull;
  String? get abonelikAdi => _iz(kNehirAbonelikAd);
  String? get abonelikDonemi => _iz(kNehirAbonelikDonem);
}

CaptureCandidate? _aday(String metin, DateTime now, String? dil) {
  final s = captureSubscriptionOf(metin, languageCode: dil);
  if (s == null) return null;
  return CaptureCandidate(
    kind: CandidateKind.subscription,
    raw: metin,
    amount: s.amount,
    unit: s.currency,
    date: s.day == null ? null : captureNextMonthDay(s.day!, now),
    provenance: SourceProvenance(
      source: CaptureSource.userManual,
      createdAt: now,
      confidence: 1,
      editHistory: [
        EditRecord(at: now, field: kNehirAbonelikAd, from: null, to: s.name),
        EditRecord(
          at: now,
          field: kNehirAbonelikDonem,
          from: null,
          to: s.period,
        ),
      ],
    ),
  );
}

/// [adaylar] of [metin], with a subscription in the place of the payment whose
/// words tell one. The whole text is tried first ("Spotify üyeliğim aylık 99
/// TL, ayın 5'inde çekiliyor"), then the words of each candidate.
List<CaptureCandidate> nehirAbonelikOner(
  String metin,
  List<CaptureCandidate> adaylar, {
  required DateTime now,
  String? dil,
}) {
  final butun = _aday(metin, now, dil);
  if (butun != null) return [butun];
  return [
    for (final c in adaylar)
      if (c.kind == CandidateKind.expense || c.kind == CandidateKind.bill)
        _aday(c.raw, now, dil) ?? c
      else
        c,
  ];
}

enum NehirAbonelikSonucu { yazildi, tekrar, zatenVar, paraBirimi, hata }

/// Writes the confirmed subscription [c]. [anahtar] is the lasting id of the
/// draft, so a second tap finds the same record.
Future<NehirAbonelikSonucu> nehirAbonelikYaz(
  CaptureCandidate c, {
  required String ownerRef,
  required String anahtar,
  required String paraBirimi,
  required DateTime simdi,
  SubscriptionWriter? yazici,
  JournaledWriter? gate,
}) async {
  final ad = c.abonelikAdi;
  final donem = c.abonelikDonemi;
  // "\$" is the dollar of the person's own country.
  final kod = captureExplicitCurrencyCode(c.raw, profileCurrency: paraBirimi);
  if (kod == null) return NehirAbonelikSonucu.paraBirimi;
  final tutar = c.amount == null ? null : toMinor(c.amount!, kod);
  final kapi = gate ?? JournaledWriters.current;
  if (ad == null || donem == null || tutar == null || kapi == null) {
    return NehirAbonelikSonucu.hata;
  }
  // The person's whole sentence is the source of every field.
  final kaynak = SourceSpan(0, c.raw.length);
  SourcedField alan(String key, FieldSpec spec, Object? value) =>
      SourcedField(key: key, spec: spec, value: value, span: kaynak);
  final key = 'nehir:$anahtar';
  final r = await (yazici ?? SubscriptionWriter()).write(
    SubscriptionProposal(
      partIndex: 0,
      span: kaynak,
      fields: [
        alan('name', const TextSpec(), ad),
        alan('amount', const MoneySpec(), Money(tutar, kod)),
        alan('period', const ChoiceSpec(subscriptionPeriods), donem),
        alan(
          'next',
          const DaySpec(),
          c.date == null ? null : storyDay(c.date!),
        ),
      ],
    ),
    KindWriteContext(
      ownerRef: ownerRef,
      key: key,
      recordId: '$subscriptionKind:$key',
      source: WriteSource.ui,
      occurredAt: simdi,
      gate: kapi,
    ),
  );
  return switch (r.status) {
    StoryWriteStatus.applied => NehirAbonelikSonucu.yazildi,
    StoryWriteStatus.duplicate => NehirAbonelikSonucu.tekrar,
    StoryWriteStatus.rejected when r.error == 'exists' =>
      NehirAbonelikSonucu.zatenVar,
    _ => NehirAbonelikSonucu.hata,
  };
}
