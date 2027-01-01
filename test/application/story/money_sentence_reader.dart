// Reads a sentence the way the app does, in quick entry and on the chat card.
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/nehir/nehir_niyet.dart';

final moneyNow = DateTime(2026, 12, 14, 12);

/// A money record as a reader shows it; [amount] is null where it is asked.
typedef MoneyRead = ({bool income, double? amount, String? code});

List<MoneyRead> quickMoney(
  String text, {
  required String lang,
  String profile = 'EUR',
}) => [
  for (final c in nehirAyir(
    text,
    moneyNow,
    dil: lang,
    adayla: (part, language) =>
        parseCaptureCandidates(part, now: moneyNow, languageCode: language),
  ).adaylar)
    if (c.kind == CandidateKind.expense || c.kind == CandidateKind.income)
      (
        income: c.kind == CandidateKind.income,
        amount: captureAmountSure(c, languageCode: lang, now: moneyNow)
            ? c.amount
            : null,
        code: captureExplicitCurrencyCode(c.raw, profileCurrency: profile),
      ),
];

List<MoneyRead> cardMoney(
  String text, {
  required String lang,
  String profile = 'EUR',
}) => [
  for (final i in proposeStory(
    StoryInput(
      inputId: 'i',
      text: text,
      ownerRef: 'guest',
      writtenAt: moneyNow,
      appLanguage: lang,
      profileCurrency: profile,
    ),
    allListedKinds(),
    now: moneyNow,
  ))
    if (i.proposal case final ExpenseProposal p)
      (
        income: p.income,
        amount: p.money == null
            ? null
            : fromMinor(p.money!.minor, p.money!.currency),
        code: p.money?.currency,
      ),
];

/// Every way the app offers a currency: in front of the sum and behind it.
const moneySigns = <(String code, List<String> before, List<String> behind)>[
  ('EUR', ['€', 'EUR '], ['€', ' €', ' EUR', ' euro', ' euros']),
  ('USD', [r'$', r'US$ ', 'USD '], [r' $', ' USD', ' dólares', ' dolar']),
  ('TRY', ['₺', 'TRY '], [' ₺', ' TL', ' TRY', ' lira']),
  ('GBP', ['£', 'GBP '], [' £', ' GBP', ' sterlin']),
  ('BRL', [r'R$ ', r'R$', 'BRL '], [' BRL']),
  ('PLN', ['PLN '], [' zł', ' PLN', ' złotych']),
  ('IDR', ['Rp ', 'Rp', 'Rp. ', 'IDR '], [' Rp', ' IDR']),
  ('INR', ['₹', 'INR '], [' ₹', ' INR']),
  ('JPY', ['JPY '], [' JPY', ' yen']),
  ('KRW', ['₩', 'KRW '], [' ₩', ' KRW']),
  ('CNY', ['CNY '], [' CNY', ' yuan']),
  ('CHF', ['CHF '], [' CHF', ' Franken']),
  ('CAD', [r'CA$ ', 'CAD '], [' CAD']),
  ('AUD', [r'A$ ', 'AUD '], [' AUD']),
  ('NZD', [r'NZ$ ', 'NZD '], [' NZD']),
  ('SGD', [r'S$ ', 'SGD '], [' SGD']),
  ('HKD', [r'HK$ ', 'HKD '], [' HKD']),
  ('MXN', [r'MX$ ', 'MXN '], [' MXN']),
  ('SEK', ['SEK '], [' SEK', ' kronor']),
  ('NOK', ['NOK '], [' NOK']),
  ('DKK', ['DKK '], [' DKK']),
  ('CZK', ['CZK '], [' CZK', ' Kč']),
  ('HUF', ['HUF '], [' HUF', ' Ft']),
  ('RON', ['RON '], [' RON']),
  ('ZAR', ['ZAR '], [' ZAR', ' rand']),
  ('AED', ['AED '], [' AED', ' درهم']),
  ('SAR', ['SAR '], [' SAR', ' ريال']),
];
