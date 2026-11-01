import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/l10n/app_localizations.dart';

class FinanceAmountFixture {
  const FinanceAmountFixture(
    this.text,
    this.amount, {
    required this.current,
    required this.monthly,
  });
  final String text;
  final double amount;
  final String current;
  final String monthly;
}

/// Strict test inputs, not a product parser or a currency conversion model.
/// Canonical tags are checked against both AppLocale and generated catalogs.
class FinanceLocaleFixture {
  const FinanceLocaleFixture({
    required this.tag,
    required this.decimal,
    required this.group,
    required this.saveLabel,
    required this.invalidAmount,
  });
  final String tag;
  final String decimal;
  final String group;
  final String saveLabel;
  final String invalidAmount;

  Locale requireShippedLocale() {
    final stored = AppLocale.fromStoredTag(tag);
    expect(stored, isNotNull, reason: 'Unknown approved tag: $tag');
    final locale = stored!;
    expect(locale.toLanguageTag(), tag);
    expect(
      AppLocalizations.supportedLocales.map((locale) => locale.toLanguageTag()),
      contains(tag),
      reason:
          'Generate the real $tag catalog; English fallback is not acceptance.',
    );
    final resolved = AppLocale.resolve([
      locale,
    ], AppLocalizations.supportedLocales);
    expect(
      resolved.toLanguageTag(),
      tag,
      reason: 'Region must survive resolution.',
    );
    return locale;
  }

  void expectCatalog(AppLocalizations l10n) {
    expect(
      l10n.localeName.replaceAll('_', '-').toLowerCase(),
      tag.toLowerCase(),
      reason: 'A source-English fallback must fail this fixture.',
    );
    expect(l10n.financeFormSaveButton, saveLabel);
    expect(l10n.financeEntryInvalidAmountSnack, invalidAmount);
  }

  void expectActive(BuildContext context, AppLocalizations l10n) {
    expect(Localizations.localeOf(context).toLanguageTag(), tag);
    expect(
      Directionality.of(context),
      tag == 'ar' ? TextDirection.rtl : TextDirection.ltr,
    );
    expectCatalog(l10n);
  }

  String get sqliteAmountText =>
      tag == 'ar' ? '١٬٥٠٠٫٥٠' : '1${group}500${decimal}50';

  List<FinanceAmountFixture> get acceptedAmounts => [
    FinanceAmountFixture(
      '1${decimal}50',
      1.5,
      current: '1${decimal}50',
      monthly: '10${decimal}25',
    ),
    FinanceAmountFixture(
      '1${group}500${decimal}50',
      1500.5,
      current: '1${decimal}50',
      monthly: '10${decimal}25',
    ),
    if (tag == 'fr') ...[
      const FinanceAmountFixture(
        '1 500,50',
        1500.5,
        current: '1,50',
        monthly: '10,25',
      ),
      const FinanceAmountFixture(
        '1\u00a0500,50',
        1500.5,
        current: '1,50',
        monthly: '10,25',
      ),
    ],
    if (tag == 'pl') ...[
      const FinanceAmountFixture(
        '1 500,50',
        1500.5,
        current: '1,50',
        monthly: '10,25',
      ),
      const FinanceAmountFixture(
        '1\u202f500,50',
        1500.5,
        current: '1,50',
        monthly: '10,25',
      ),
    ],
    if (tag == 'hi') ...[
      const FinanceAmountFixture(
        '१,५००.५०',
        1500.5,
        current: '१.५०',
        monthly: '१०.२५',
      ),
      const FinanceAmountFixture(
        '12,34,567.50',
        1234567.5,
        current: '1.50',
        monthly: '10.25',
      ),
      const FinanceAmountFixture(
        '१२,३४,५६७.५०',
        1234567.5,
        current: '१.५०',
        monthly: '१०.२५',
      ),
    ],
    if (tag == 'ar') ...[
      const FinanceAmountFixture(
        '١٬٥٠٠٫٥٠',
        1500.5,
        current: '١٫٥٠',
        monthly: '١٠٫٢٥',
      ),
      const FinanceAmountFixture(
        '۱٬۵۰۰٫۵۰',
        1500.5,
        current: '۱٫۵۰',
        monthly: '۱۰٫۲۵',
      ),
      const FinanceAmountFixture(
        '١,٥٠٠.٥٠',
        1500.5,
        current: '١.٥٠',
        monthly: '١٠.٢٥',
      ),
      const FinanceAmountFixture(
        '۱,۵۰۰.۵۰',
        1500.5,
        current: '۱.۵۰',
        monthly: '۱۰.۲۵',
      ),
    ],
  ];

  List<String> get rejectedLocaleAmounts => [
    if (tag == 'fr') ...[
      '1.500,50',
      '1,500.50',
      '1 50,00',
      '1\u202f\u202f500,50',
    ],
    if (tag == 'ar') ...[
      '١,٥٠٠٫٥٠',
      '١٬٥٠٠.٥٠',
      '1٢',
      '١۲',
      '١٬٥٠',
      '\u061c-١٫٥',
    ],
    if (tag == 'pl') ...[
      '1.500,50',
      '1,500.50',
      '1 50,00',
      '1\u00a0\u00a0500,50',
      '1\t500,50',
    ],
    if (tag == 'hi') ...[
      '1२',
      '१2',
      '1,२३,४५६.७८',
      '123,456.78',
      '1,234,567.89',
      '12,345,67.89',
      '1.23.456,78',
    ],
    if (tag == 'en') ...['١٫٥٠', '۱٫۵۰', '١,٥٠٠.٥٠'],
  ];
}

const financeLocaleFixtures = <FinanceLocaleFixture>[
  FinanceLocaleFixture(
    tag: 'tr',
    decimal: ',',
    group: '.',
    saveLabel: 'Kaydet',
    invalidAmount: 'Geçerli bir tutar gir',
  ),
  FinanceLocaleFixture(
    tag: 'en',
    decimal: '.',
    group: ',',
    saveLabel: 'Save',
    invalidAmount: 'Enter a valid amount',
  ),
  FinanceLocaleFixture(
    tag: 'es-419',
    decimal: '.',
    group: ',',
    saveLabel: 'Guardar',
    invalidAmount: 'Ingresa un monto válido',
  ),
  FinanceLocaleFixture(
    tag: 'pt-BR',
    decimal: ',',
    group: '.',
    saveLabel: 'Salvar',
    invalidAmount: 'Insira um valor válido',
  ),
  FinanceLocaleFixture(
    tag: 'de',
    decimal: ',',
    group: '.',
    saveLabel: 'Speichern',
    invalidAmount: 'Gib einen gültigen Betrag ein',
  ),
  FinanceLocaleFixture(
    tag: 'fr',
    decimal: ',',
    group: '\u202f',
    saveLabel: 'Enregistrer',
    invalidAmount: 'Saisissez un montant valide',
  ),
  FinanceLocaleFixture(
    tag: 'ja',
    decimal: '.',
    group: ',',
    saveLabel: '保存',
    invalidAmount: '有効な金額を入力してください',
  ),
  FinanceLocaleFixture(
    tag: 'ar',
    decimal: '.',
    group: ',',
    saveLabel: 'حفظ',
    invalidAmount: 'أدخل مبلغًا صالحًا',
  ),
  FinanceLocaleFixture(
    tag: 'it',
    decimal: ',',
    group: '.',
    saveLabel: 'Salva',
    invalidAmount: 'Inserisci un importo valido',
  ),
  FinanceLocaleFixture(
    tag: 'ko',
    decimal: '.',
    group: ',',
    saveLabel: '저장',
    invalidAmount: '올바른 금액을 입력하세요',
  ),
  FinanceLocaleFixture(
    tag: 'id',
    decimal: ',',
    group: '.',
    saveLabel: 'Simpan',
    invalidAmount: 'Masukkan jumlah yang valid',
  ),
  FinanceLocaleFixture(
    tag: 'pl',
    decimal: ',',
    group: '\u00a0',
    saveLabel: 'Zapisz',
    invalidAmount: 'Wpisz prawidłową kwotę',
  ),
  FinanceLocaleFixture(
    tag: 'hi',
    decimal: '.',
    group: ',',
    saveLabel: 'सहेजें',
    invalidAmount: 'मान्य राशि दर्ज करें',
  ),
  FinanceLocaleFixture(
    tag: 'zh-Hans',
    decimal: '.',
    group: ',',
    saveLabel: '保存',
    invalidAmount: '请输入有效金额',
  ),
];

FinanceLocaleFixture financeLocaleFixture(String tag) =>
    financeLocaleFixtures.singleWhere((fixture) => fixture.tag == tag);
