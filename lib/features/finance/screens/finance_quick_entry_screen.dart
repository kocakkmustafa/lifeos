import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/app/di/exports/finance_models.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance/quick-entry` — hızlı işlem girişi.
///
/// Üç-parçalı tür seçici (Gider / Gelir / Transfer) · büyük serif tutar
/// göstergesi + 3×4 numpad · kaydın düşeceği gerçek tarih · 4×2 kategori
/// ızgarası · "İşlemi kaydet".
///
/// EKRANDA GÖRÜNEN = KAYDEDİLEN. Tasarım mock'undan devralınan dekoratif
/// alanlar (sahte açıklama/hesap/etiket satırları + konum-tabanlı AI
/// kategori iddiası) 2026-07-25 canlı UI turunda söküldü; gerçek açıklama
/// alanı ve hesap seçici v2.1 kapsamında.
class FinanceQuickEntryScreen extends ConsumerStatefulWidget {
  const FinanceQuickEntryScreen({super.key});

  @override
  ConsumerState<FinanceQuickEntryScreen> createState() =>
      _FinanceQuickEntryScreenState();
}

enum _TxType { expense, income, transfer }

class _FinanceQuickEntryScreenState
    extends ConsumerState<FinanceQuickEntryScreen> {
  _TxType _type = _TxType.expense;
  // Tutar SIFIRDAN başlar. Eskiden '342'/'50' ile ön-doluydu (tasarım
  // mock'unun kalıntısı): kullanıcı dokunmadan "Kaydet"e basınca yapmadığı
  // ₺342,50'lik bir harcama kaydediliyordu (2026-07-25 canlı UI turu).
  String _whole = '0';
  String _decimal = '';
  bool _editingDecimal = false;
  int _categoryIdx = 0;

  // Display-only category labels; selection is index-based (`_categoryIdx`),
  // so labels are localized at build time without affecting any comparison.
  static const _categoryIcons = [
    Icons.shopping_basket_outlined,
    Icons.restaurant_outlined,
    Icons.directions_car_outlined,
    Icons.receipt_long_outlined,
    Icons.health_and_safety_outlined,
    Icons.celebration_outlined,
    Icons.menu_book_outlined,
    Icons.more_horiz,
  ];

  List<String> _categoryLabels(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return [
      l10n.financeCategoryGroceries,
      l10n.financeCategoryFood,
      l10n.financeCategoryTransport,
      l10n.financeCategoryBills,
      l10n.financeCategoryHealth,
      l10n.financeCategoryEntertainment,
      l10n.financeCategoryEducation,
      l10n.financeCategoryOther,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: l10n.financeTopBarNewEntry,
        trailing: [
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            color: LifeTokens.inkSecondary,
            onPressed: () => context.canPop()
                ? context.pop()
                : context.go('/finance'),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _segmentControl(context),
          const SizedBox(height: LifeTokens.space5),
          _amountDisplay(context),
          const SizedBox(height: LifeTokens.space4),
          // DÜRÜSTLÜK (2026-07-25 canlı UI turu): burada dört "alan" daha
          // vardı — Açıklama "Migros · Akmerkez", Tarih "Bugün · 18:42",
          // Hesap "Garanti · Bonus" (ölü açılır-ok) ve "+ etiket ekle".
          // HİÇBİRİ gerçek değildi: hepsi hardcoded, düzenlenemez ve
          // `_save()` hiçbirini yazmıyordu. Altlarındaki AI kartı ayrıca
          // "Konum + tutar + saat → Migros pattern'iyle eşleşti" diyordu;
          // uygulamada konum izni de böyle bir çıkarım da YOK (yanlış
          // yetenek iddiası + gizlilik anlatısıyla çelişki).
          // Ekran artık YALNIZCA gerçekten kaydedilen üç şeyi gösterir:
          // tür (üstteki segment) · tutar (numpad) · kategori (ızgara).
          // Gerçek açıklama alanı ve hesap seçici v2.1 kapsamında.
          _dateRow(context),
          const SizedBox(height: LifeTokens.space5),
          Text(l10n.financeQuickCategoryLabel, style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _categoryGrid(context),
          const SizedBox(height: LifeTokens.space5),
          _numpad(context),
          const SizedBox(height: LifeTokens.space3),
          SizedBox(
            height: 52,
            child: Material(
              color: LifeTokens.inkPrimary,
              borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
              child: InkWell(
                borderRadius:
                    BorderRadius.circular(LifeTokens.radiusCard),
                onTap: _save,
                child: Center(
                  child: Text(
                    l10n.financeQuickSaveButton,
                    style: LifeType.body(context).copyWith(
                      fontSize: 14,
                      color: LifeTokens.bgPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _segmentControl(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final opts = const [_TxType.expense, _TxType.income, _TxType.transfer];
    final labels = [
      l10n.financeQuickSegmentExpense,
      l10n.financeQuickSegmentIncome,
      l10n.financeQuickSegmentTransfer,
    ];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: List<Widget>.generate(opts.length, (i) {
          final selected = opts[i] == _type;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _type = opts[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color:
                      selected ? LifeTokens.bgPrimary : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  labels[i],
                  style: LifeType.body(context).copyWith(
                    fontSize: 13,
                    color: selected
                        ? LifeTokens.inkPrimary
                        : LifeTokens.inkSecondary,
                    fontWeight:
                        selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _amountDisplay(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: LifeTokens.line)),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '₺',
                style: LifeType.body(context).copyWith(
                  fontSize: 18,
                  color: LifeTokens.inkTertiary,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Text(_whole, style: LifeType.hero(context).copyWith(fontSize: 56)),
            Text(
              ',$_decimal',
              style: LifeType.hero(context).copyWith(
                fontSize: 56,
                color: LifeTokens.inkTertiary,
              ),
            ),
            const SizedBox(width: 2),
            _BlinkingCursor(),
          ],
        ),
      ),
    );
  }

  /// Kaydın HANGİ GÜNE düşeceğini gösterir — salt-bilgi, uydurma yok.
  /// Değer `financeTodayDateProvider`'dan gelir; `_save()` de aynı kaynağı
  /// kullanır, yani ekranda yazan tarih ile yazılan tarih AYNIDIR.
  Widget _dateRow(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final date = ref.watch(financeTodayDateProvider);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return _field(
      context,
      l10n.financeQuickFieldDate,
      DateFormat.yMMMMd(locale).format(date),
    );
  }

  Widget _field(BuildContext context, String label, String value,
      {IconData? trailingIcon, bool placeholder = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: LifeTokens.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: LifeType.caption(context).copyWith(fontSize: 13),
            ),
          ),
          Text(
            value,
            style: LifeType.body(context).copyWith(
              fontSize: 14,
              color: placeholder
                  ? LifeTokens.inkTertiary
                  : LifeTokens.inkPrimary,
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 6),
            Icon(trailingIcon, size: 14, color: LifeTokens.inkTertiary),
          ],
        ],
      ),
    );
  }


  Widget _categoryGrid(BuildContext context) {
    final labels = _categoryLabels(context);
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.05,
      children: [
        for (var i = 0; i < _categoryIcons.length; i++)
          GestureDetector(
            onTap: () => setState(() => _categoryIdx = i),
            child: Container(
              decoration: BoxDecoration(
                color: i == _categoryIdx
                    ? LifeTokens.inkPrimary
                    : Colors.transparent,
                border: Border.all(
                  color: i == _categoryIdx
                      ? LifeTokens.inkPrimary
                      : LifeTokens.line,
                ),
                borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _categoryIcons[i],
                    size: 22,
                    color: i == _categoryIdx
                        ? LifeTokens.bgPrimary
                        : LifeTokens.inkSecondary,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    labels[i],
                    style: LifeType.caption(context).copyWith(
                      fontSize: 12,
                      color: i == _categoryIdx
                          ? LifeTokens.bgPrimary
                          : LifeTokens.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _numpad(BuildContext context) {
    const keys = [
      '1', '2', '3',
      '4', '5', '6',
      '7', '8', '9',
      ',', '0', '⌫',
    ];
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      childAspectRatio: 2.6,
      children: [
        for (final k in keys)
          InkWell(
            onTap: () => _onKey(k),
            child: Center(
              child: Text(
                k,
                style: (k == ',' || k == '⌫'
                        ? LifeType.body(context)
                        : LifeType.h1(context))
                    .copyWith(
                  fontSize: k == ',' || k == '⌫' ? 14 : 22,
                  color: k == ',' || k == '⌫'
                      ? LifeTokens.inkSecondary
                      : LifeTokens.inkPrimary,
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Maps the three UI segments onto the persisted [FinanceEntryType]s.
  /// The data model has no dedicated "transfer" type; a transfer keeps money
  /// you own, so it is recorded as a savings movement.
  String get _entryType {
    switch (_type) {
      case _TxType.income:
        return FinanceEntryType.income;
      case _TxType.transfer:
        return FinanceEntryType.savings;
      case _TxType.expense:
        return FinanceEntryType.expense;
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    // Build the amount from the numpad state (whole + up to 2 decimals).
    final decimals = _decimal.isEmpty ? '0' : _decimal;
    final amount = double.tryParse('$_whole.$decimals') ?? 0;

    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.financeEntryInvalidAmountSnack,
            style:
                LifeType.body(context).copyWith(color: LifeTokens.bgPrimary),
          ),
          backgroundColor: LifeTokens.danger,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    final date = ref.read(financeTodayDateProvider);
    // Tek-yazar köprü (L4.0): Hive (Today) + Drift (hub/bütçe) birlikte.
    await ref.read(financeEntryServiceProvider).record(
          type: _entryType,
          amount: amount,
          category: _categoryLabels(context)[_categoryIdx],
          date: date,
        );
    if (!mounted) return;
    // v2 kapı-3: kayıt başarılı olduktan sonra finans hub'ın "bugün"
    // listesi tazelenir — autoDispose olsa da push navigasyonu FinanceScreen'i
    // yığında canlı tuttuğu için kendiliğinden tetiklenmiyordu (denetim 2026-07-29).
    ref.invalidate(todayTransactionsProvider);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.todaySaved,
          style: LifeType.body(context).copyWith(color: LifeTokens.bgPrimary),
        ),
        backgroundColor: LifeTokens.inkPrimary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/finance');
    }
  }

  void _onKey(String k) {
    setState(() {
      if (k == '⌫') {
        if (_editingDecimal) {
          if (_decimal.isEmpty) {
            _editingDecimal = false;
          } else {
            _decimal = _decimal.substring(0, _decimal.length - 1);
          }
        } else if (_whole.length > 1) {
          _whole = _whole.substring(0, _whole.length - 1);
        } else {
          _whole = '0';
        }
      } else if (k == ',') {
        _editingDecimal = true;
      } else if (_editingDecimal) {
        if (_decimal.length < 2) _decimal = '$_decimal$k';
      } else {
        _whole = _whole == '0' ? k : '$_whole$k';
      }
    });
  }
}

class _BlinkingCursor extends StatefulWidget {
  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: FadeTransition(
        opacity: _ctrl,
        child: Container(
          width: 2,
          height: 44,
          color: LifeTokens.accent,
        ),
      ),
    );
  }
}
