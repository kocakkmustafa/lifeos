import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/finance/domain/manual_finance_intent.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/app/di/exports/finance_models.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/finance_display.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance/quick-entry` — hızlı işlem girişi.
///
/// Üç-parçalı tür seçici (Gider / Gelir / Transfer) · büyük tutar
/// göstergesi + 3×4 numpad · kaydın düşeceği gerçek tarih · uyarlanır kategori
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
  bool _saving = false;
  int _categoryIdx = 0;
  ManualFinanceIntent? _manualIntent;
  bool get _draftLocked => _saving || _manualIntent != null;

  @override
  void initState() {
    super.initState();
    BackupLifecycle.changes.addListener(_scopeChanged);
  }

  void _scopeChanged() {
    // Monotonic changes include A -> B -> A. Never publish A's handle in B.
    if (!mounted) return;
    ref.invalidate(manualFinancePendingProvider);
    setState(() {
      _manualIntent = null;
      _type = _TxType.expense;
      _categoryIdx = 0;
      _whole = '0';
      _decimal = '';
      _editingDecimal = false;
    });
  }

  @override
  void dispose() {
    BackupLifecycle.changes.removeListener(_scopeChanged);
    super.dispose();
  }

  void _newSeparateEntry() {
    if (_saving) return;
    // Explicitly abandon this screen handle, never delete/relabel a pending row
    // and never mint a replacement UUID until the user presses Save again.
    ref.invalidate(manualFinancePendingProvider);
    setState(() {
      _manualIntent = null;
      _type = _TxType.expense;
      _categoryIdx = 0;
      _whole = '0';
      _decimal = '';
      _editingDecimal = false;
    });
  }

  String _manualTypeLabel(String type, AppLocalizations l10n) => switch (type) {
    FinanceEntryType.income => l10n.financeQuickSegmentIncome,
    FinanceEntryType.savings => l10n.financeQuickSegmentTransfer,
    _ => l10n.financeQuickSegmentExpense,
  };

  Widget _manualAttemptActions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Text(l10n.financeManualPendingNotice),
        TextButton(
          key: const ValueKey('finance-manual-new-separate'),
          onPressed: _saving ? null : _newSeparateEntry,
          child: Text(l10n.financeTopBarNewEntry),
        ),
      ],
    );
  }

  String _manualEntrySummary(ManualFinanceIntent item, String locale) {
    final amount = formatFinanceAmount(
      item.entry.amount,
      locale: locale,
      symbol: '',
    );
    return '$amount · ${DateFormat.yMd(locale).format(item.entry.date)}';
  }

  Widget _manualRecovery(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final pending = ref.watch(manualFinancePendingProvider);
    return pending.when(
      skipLoadingOnRefresh: false,
      skipLoadingOnReload: false,
      loading: () => _manualIntent == null
          ? const SizedBox.shrink()
          : _manualAttemptActions(context),
      error: (_, _) => Column(
        children: [
          TextButton(
            onPressed: _saving
                ? null
                : () => ref.invalidate(manualFinancePendingProvider),
            child: Text(l10n.genericError),
          ),
          if (_manualIntent != null) _manualAttemptActions(context),
        ],
      ),
      data: (allItems) {
        // AsyncValue may retain a previous successful result while refreshing.
        // Never render another account's recovery item, even for one frame.
        final items = allItems
            .where((item) => item.scope == ScopeService.currentScope())
            .toList();
        if (items.isEmpty && _manualIntent == null) {
          return const SizedBox.shrink();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.financeManualPendingNotice),
            for (final item in items)
              ListTile(
                title: Text(_manualEntrySummary(item, locale)),
                subtitle: Text(
                  [
                    _manualTypeLabel(item.entry.type, l10n),
                    if (item.entry.category != null) item.entry.category!,
                  ].join(' · '),
                ),
                trailing: TextButton(
                  key: ValueKey('finance-manual-resume-${item.id}'),
                  onPressed: _saving ? null : () => _resume(item.id),
                  child: Text(l10n.financeManualResumeButton),
                ),
              ),
            TextButton(
              key: const ValueKey('finance-manual-new-separate'),
              onPressed: _saving ? null : _newSeparateEntry,
              child: Text(l10n.financeTopBarNewEntry),
            ),
          ],
        );
      },
    );
  }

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
            color: LifePalette.of(context).inkSecondary,
            onPressed: () =>
                context.canPop() ? context.pop() : context.go('/finance'),
          ),
        ],
      ),
      bottomBar: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Material(
            color: LifePalette.of(context).inkPrimary,
            borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
            child: InkWell(
              borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
              onTap: _saving ? null : _save,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_saving) ...[
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: LifePalette.of(context).bgPrimary,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        _manualIntent == null
                            ? l10n.financeQuickSaveButton
                            : l10n.financeManualResumeButton,
                        textAlign: TextAlign.center,
                        style: LifeType.body(context).copyWith(
                          fontSize: 14,
                          color: LifePalette.of(context).bgPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _manualRecovery(context),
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
          Text(
            l10n.financeQuickCategoryLabel,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space2),
          _categoryGrid(context),
          const SizedBox(height: LifeTokens.space5),
          _numpad(context),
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
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: List<Widget>.generate(opts.length, (i) {
          final selected = opts[i] == _type;
          return Expanded(
            child: GestureDetector(
              onTap: _draftLocked
                  ? null
                  : () => setState(() => _type = opts[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? LifePalette.of(context).bgPrimary
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  labels[i],
                  style: LifeType.body(context).copyWith(
                    fontSize: 13,
                    color: selected
                        ? LifePalette.of(context).inkPrimary
                        : LifePalette.of(context).inkSecondary,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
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
    final symbol = ref.watch(currencySymbolProvider).value ?? r'$';
    final separator = financeDecimalSeparator(
      Localizations.localeOf(context).toLanguageTag(),
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: LifePalette.of(context).line)),
      ),
      child: Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  symbol,
                  style: LifeType.body(context).copyWith(
                    fontSize: 18,
                    color: LifePalette.of(context).inkTertiary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                _whole,
                style: LifeType.hero(context).copyWith(fontSize: 56),
              ),
              Text(
                '$separator$_decimal',
                style: LifeType.hero(context).copyWith(
                  fontSize: 56,
                  color: LifePalette.of(context).inkTertiary,
                ),
              ),
              const SizedBox(width: 2),
              _BlinkingCursor(),
            ],
          ),
        ),
      ),
    );
  }

  /// Kaydın HANGİ GÜNE düşeceğini gösterir — salt-bilgi, uydurma yok.
  /// Değer `financeTodayDateProvider`'dan gelir; `_save()` de aynı kaynağı
  /// kullanır, yani ekranda yazan tarih ile yazılan tarih AYNIDIR.
  Widget _dateRow(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selectedDate = ref.watch(financeTodayDateProvider);
    final date = _manualIntent?.entry.date ?? selectedDate;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return _field(
      context,
      l10n.financeQuickFieldDate,
      DateFormat.yMMMMd(locale).format(date),
    );
  }

  Widget _field(
    BuildContext context,
    String label,
    String value, {
    IconData? trailingIcon,
    bool placeholder = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: LifePalette.of(context).line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: LifeType.caption(context).copyWith(fontSize: 13),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: placeholder
                    ? LifePalette.of(context).inkTertiary
                    : LifePalette.of(context).inkPrimary,
              ),
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 6),
            Icon(
              trailingIcon,
              size: 14,
              color: LifePalette.of(context).inkTertiary,
            ),
          ],
        ],
      ),
    );
  }

  Widget _categoryGrid(BuildContext context) {
    final labels = _categoryLabels(context);
    final labelStyle = LifeType.caption(context).copyWith(fontSize: 12);
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 10.0;
        final scaledFont = MediaQuery.textScalerOf(context).scale(12);
        final columns =
            ((constraints.maxWidth + spacing) /
                    (80 * scaledFont / 12 + spacing))
                .floor()
                .clamp(2, 4);
        final cellWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        final labelHeight = labels.fold<double>(
          0,
          (height, label) => math.max(
            height,
            _textHeight(context, label, labelStyle, cellWidth - 14),
          ),
        );
        // Account for padding + border + icon + gap. Complete scaled labels
        // determine height; the usual four-column geometry remains a minimum.
        final cellHeight = math.max(
          cellWidth / 1.05,
          labelHeight.ceilToDouble() + 54,
        );
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: columns,
          mainAxisSpacing: spacing,
          crossAxisSpacing: spacing,
          mainAxisExtent: cellHeight,
          children: [
            for (var i = 0; i < _categoryIcons.length; i++)
              GestureDetector(
                onTap: _draftLocked
                    ? null
                    : () => setState(() => _categoryIdx = i),
                child: Container(
                  decoration: BoxDecoration(
                    color: i == _categoryIdx
                        ? LifePalette.of(context).inkPrimary
                        : Colors.transparent,
                    border: Border.all(
                      color: i == _categoryIdx
                          ? LifePalette.of(context).inkPrimary
                          : LifePalette.of(context).line,
                    ),
                    borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 6,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _categoryIcons[i],
                        size: 22,
                        color: i == _categoryIdx
                            ? LifePalette.of(context).bgPrimary
                            : LifePalette.of(context).inkSecondary,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        labels[i],
                        textAlign: TextAlign.center,
                        style: labelStyle.copyWith(
                          color: i == _categoryIdx
                              ? LifePalette.of(context).bgPrimary
                              : LifePalette.of(context).inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  double _textHeight(
    BuildContext context,
    String text,
    TextStyle style,
    double maxWidth,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.localeOf(context),
    )..layout(maxWidth: maxWidth);
    final height = painter.height;
    painter.dispose();
    return height;
  }

  Widget _numpad(BuildContext context) {
    final separator = financeDecimalSeparator(
      Localizations.localeOf(context).toLanguageTag(),
    );
    const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', ',', '0', '⌫'];
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellWidth = constraints.maxWidth / 3;
        final keyHeight = math.max(
          _textHeight(
            context,
            '8',
            LifeType.h1(context).copyWith(fontSize: 22),
            cellWidth,
          ),
          _textHeight(
            context,
            separator,
            LifeType.body(context).copyWith(fontSize: 14),
            cellWidth,
          ),
        );
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisExtent: math.max(
            48,
            math.max(cellWidth / 2.6, keyHeight + 16),
          ),
          children: [
            for (final k in keys)
              InkWell(
                onTap: _draftLocked ? null : () => _onKey(k),
                child: Center(
                  child: Text(
                    k == ',' ? separator : k,
                    style:
                        (k == ',' || k == '⌫'
                                ? LifeType.body(context)
                                : LifeType.h1(context))
                            .copyWith(
                              fontSize: k == ',' || k == '⌫' ? 14 : 22,
                              color: k == ',' || k == '⌫'
                                  ? LifePalette.of(context).inkSecondary
                                  : LifePalette.of(context).inkPrimary,
                            ),
                  ),
                ),
              ),
          ],
        );
      },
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
    if (_saving) return;
    final previous = _manualIntent;
    if (previous != null) {
      await _resume(previous.id);
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    // Build the amount from the numpad state (whole + up to 2 decimals).
    final decimals = _decimal.isEmpty ? '0' : _decimal;
    final amount = double.tryParse('$_whole.$decimals') ?? 0;

    if (!amount.isFinite || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.financeEntryInvalidAmountSnack,
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).bgPrimary),
          ),
          backgroundColor: LifePalette.of(context).danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    final date = ref.read(financeTodayDateProvider);
    final service = ref.read(financeEntryServiceProvider);
    // UUID, payload and scope are captured before the first await.
    final ManualFinanceIntent intent;
    try {
      intent = service.beginManual(
        type: _entryType,
        amount: amount,
        category: _categoryLabels(context)[_categoryIdx],
        date: date,
      );
    } catch (_) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.genericError)));
      return;
    }
    setState(() {
      _saving = true;
      if (intent.durable) _manualIntent = intent;
    });
    try {
      await service.saveManual(intent);
      intent.checkCurrent();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.genericError)),
      );
      return;
    } finally {
      if (mounted) {
        ref.invalidate(manualFinancePendingProvider);
        setState(() => _saving = false);
      }
    }
    _showRecordedFeedback();
  }

  Future<void> _resume(String id) async {
    if (_saving) return;
    final revision = BackupLifecycle.revision;
    setState(() => _saving = true);
    try {
      await ref.read(financeEntryServiceProvider).resumeManual(id);
      if (revision != BackupLifecycle.revision || BackupLifecycle.isWiping) {
        throw const BackupOperationCancelled();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.genericError)),
        );
      }
      return;
    } finally {
      if (mounted) {
        ref.invalidate(manualFinancePendingProvider);
        setState(() => _saving = false);
      }
    }
    _showRecordedFeedback();
  }

  void _showRecordedFeedback() {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    // v2 kapı-3: kayıt başarılı olduktan sonra finans hub'ın "bugün"
    // listesi tazelenir — autoDispose olsa da push navigasyonu FinanceScreen'i
    // yığında canlı tuttuğu için kendiliğinden tetiklenmiyordu (denetim 2026-07-29).
    ref.invalidate(todayTransactionsProvider);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n.todaySaved,
          style: LifeType.body(
            context,
          ).copyWith(color: LifePalette.of(context).bgPrimary),
        ),
        backgroundColor: LifePalette.of(context).inkPrimary,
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
    if (_draftLocked) return;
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
          color: LifePalette.of(context).accent,
        ),
      ),
    );
  }
}
