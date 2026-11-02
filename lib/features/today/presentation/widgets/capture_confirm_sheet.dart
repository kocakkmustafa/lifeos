import 'package:flutter/material.dart';
import 'package:lifeos/features/brain/domain/people_suggest.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/narrative/narrative_item.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// v2 L3 — ZORUNLU onay-önizleme sheet'i ("bunu mu demek istedin?").
///
/// Dürüstlük kuralları:
/// - `unknown`/sayısız parçalar SEÇİLEMEZ ve "anlaşılmadı — yazılmayacak"
///   olarak açıkça görünür (sessizce yutulmaz, uydurulmaz).
/// - Düşük-güvenli yorum sarı "kontrol et" çipiyle vurgulanır ve VARSAYILAN
///   SEÇİLİ GELMEZ (F1.3; tasarım §3.1): kullanıcı bilerek ekler.
/// - Değer satırda düzeltilebilir; yeni değer birleşik anlatı şemasının
///   doğrulamasından geçer (aralık, tamsayı), düzeltilen satır kullanıcı
///   beyanı sayılır (güvenli) ve seçilir.
/// - Kullanıcı istemediği parçayı tek dokunuşla çıkarır; onay olmadan
///   HİÇBİR ŞEY yazılmaz.
class CaptureConfirmSheet extends StatefulWidget {
  const CaptureConfirmSheet({
    super.key,
    required this.entries,
    this.currencySymbol = r'$',
    this.currencyCode,
    this.note,
    this.people = const [],
    this.onPeopleChosen,
  });
  final List<CapturedEntry> entries;

  /// FK3: metinde geçen kişi önerileri. Varsayılan SEÇİLİ DEĞİL; kullanıcı
  /// seçip onaylarsa [onPeopleChosen] seçilenlerle çağrılır (kişi kartı
  /// yalnız cihazda). Boşsa bölüm görünmez.
  final List<PersonSuggestion> people;
  final ValueChanged<Set<PersonSuggestion>>? onPeopleChosen;

  /// Başlığın altında gösterilen kısa bilgi (ör. FK6 fiş tarihi ve
  /// görüntünün saklanmadığı). Null ise satır yok.
  final String? note;

  /// The symbol and code describe the selected finance profile. Missing or
  /// conflicting explicit currency is visible but cannot be selected.
  final String currencySymbol;
  final String? currencyCode;

  /// Kullanıcının onayladığı parçaları döndürür; iptalde null.
  static Future<List<CapturedEntry>?> show(
    BuildContext context,
    List<CapturedEntry> entries, {
    String currencySymbol = r'$',
    String? currencyCode,
    String? note,
    List<PersonSuggestion> people = const [],
    ValueChanged<Set<PersonSuggestion>>? onPeopleChosen,
  }) {
    if (BackupLifecycle.isWiping) return Future.value(null);
    final revision = BackupLifecycle.revision;
    return showModalBottomSheet<List<CapturedEntry>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LifePalette.of(context).bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => AnimatedBuilder(
        animation: BackupLifecycle.changes,
        builder: (_, _) {
          if (BackupLifecycle.isWiping ||
              revision != BackupLifecycle.revision) {
            // Hide private content immediately; remove only this modal route.
            final route = ModalRoute.of(sheetContext);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (route != null && route.isActive) {
                route.navigator?.removeRoute(route);
              }
            });
            return const SizedBox.shrink();
          }
          return CaptureConfirmSheet(
            entries: entries,
            currencySymbol: currencySymbol,
            currencyCode: currencyCode,
            note: note,
            people: people,
            onPeopleChosen: onPeopleChosen,
          );
        },
      ),
    );
  }

  @override
  State<CaptureConfirmSheet> createState() => _CaptureConfirmSheetState();
}

class _CaptureConfirmSheetState extends State<CaptureConfirmSheet> {
  /// Satırda düzeltilen değerler burada tutulur; widget.entries değişmez.
  late final List<CapturedEntry> _entries = [...widget.entries];
  final Set<PersonSuggestion> _people = {};

  late final Set<int> _selected = {
    for (var i = 0; i < _entries.length; i++)
      if (_writable(_entries[i]) && _entries[i].confident) i,
  };

  /// Yeni değer bu tür için geçerli mi? Şema doğrulaması tek kaynaktır.
  bool _validEdit(CapturedEntry e, double value) =>
      narrativeItemFromCapture(
        CapturedEntry(type: e.type, raw: e.raw, amount: value, unit: e.unit),
        DateTime.now(),
      ) !=
      null;

  Future<void> _edit(int i) async {
    final l10n = AppLocalizations.of(context)!;
    final e = _entries[i];
    final value = await showDialog<double>(
      context: context,
      builder: (_) => _EditValueDialog(
        title: _typeLabel(l10n, e.type),
        initial: _num(e.amount!),
        invalidText: l10n.captureSheetEditInvalid,
        isValid: (v) => _validEdit(e, v),
      ),
    );
    if (value == null || !mounted) return;
    setState(() {
      _entries[i] = CapturedEntry(
        type: e.type,
        raw: e.raw,
        amount: value,
        unit: e.unit,
      );
      _selected.add(i);
    });
  }

  bool _writable(CapturedEntry e) =>
      e.type != CaptureType.unknown &&
      e.amount != null &&
      captureCurrencyMatches(e, widget.currencyCode);

  /// Finance rows use the profile symbol only after currency validation.
  /// Existing normalized physical-unit labels remain display-only mappings.
  String _valueText(CapturedEntry e) {
    final n = _num(e.amount!);
    if (e.type == CaptureType.expense || e.type == CaptureType.income) {
      return '${widget.currencySymbol}$n';
    }
    final u = switch (e.unit) {
      'saat' => 'h',
      'dk' => 'min',
      'adet' => '×',
      'adım' => null, // satırdaki tip etiketi zaten "Adım/Steps" diyor
      null => null,
      final other => other, // ml, kcal, km, kg… zaten evrensel
    };
    return u == null ? n : '$n $u';
  }

  String _typeLabel(AppLocalizations l10n, CaptureType t) => switch (t) {
    CaptureType.expense => l10n.captureTypeExpense,
    CaptureType.income => l10n.captureTypeIncome,
    CaptureType.water => l10n.captureTypeWater,
    CaptureType.sleep => l10n.captureTypeSleep,
    CaptureType.caffeine => l10n.captureTypeCaffeine,
    CaptureType.workout => l10n.captureTypeWorkout,
    CaptureType.steps => l10n.captureTypeSteps,
    CaptureType.mood => l10n.captureTypeMood,
    CaptureType.unknown => l10n.captureSheetUnknownLabel,
  };

  IconData _typeIcon(CaptureType t) => switch (t) {
    CaptureType.expense => Icons.remove_circle_outline,
    CaptureType.income => Icons.add_circle_outline,
    CaptureType.water => Icons.water_drop_outlined,
    CaptureType.sleep => Icons.bedtime_outlined,
    CaptureType.caffeine => Icons.coffee_outlined,
    CaptureType.workout => Icons.fitness_center,
    CaptureType.steps => Icons.directions_walk,
    CaptureType.mood => Icons.sentiment_satisfied_outlined,
    CaptureType.unknown => Icons.help_outline,
  };

  /// Sayıyı gereksiz ondalıksız yazar (500.0 → 500; 7.5 → 7.5).
  static String _num(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final count = _selected.length;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: LifePalette.of(context).line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: LifeTokens.space4),
          Text(l10n.captureSheetTitle, style: LifeType.sectionLabel(context)),
          if (widget.note case final note?) ...[
            const SizedBox(height: LifeTokens.space2),
            Text(note, style: LifeType.caption(context)),
          ],
          const SizedBox(height: LifeTokens.space2),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (var i = 0; i < _entries.length; i++)
                  _row(context, l10n, i),
              ],
            ),
          ),
          if (widget.people.isNotEmpty) ...[
            const SizedBox(height: LifeTokens.space3),
            Text(
              l10n.peopleSuggestLabel,
              style: LifeType.sectionLabel(context),
            ),
            const SizedBox(height: LifeTokens.space2),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final p in widget.people)
                  FilterChip(
                    key: ValueKey('person-${p.name}'),
                    label: Text(p.name),
                    selected: _people.contains(p),
                    onSelected: (on) =>
                        setState(() => on ? _people.add(p) : _people.remove(p)),
                  ),
              ],
            ),
          ],
          const SizedBox(height: LifeTokens.space4),
          SizedBox(
            width: double.infinity,
            child: LifeButton.accent(
              label: l10n.captureSheetApply(count),
              icon: Icons.check,
              onPressed: count == 0
                  ? null
                  : () {
                      if (_people.isNotEmpty) {
                        widget.onPeopleChosen?.call({..._people});
                      }
                      Navigator.of(context).pop(<CapturedEntry>[
                        for (final i in _selected) _entries[i],
                      ]);
                    },
            ),
          ),
          const SizedBox(height: LifeTokens.space2),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: Text(
                l10n.captureSheetCancel,
                style: LifeType.body(
                  context,
                ).copyWith(color: LifePalette.of(context).inkSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, AppLocalizations l10n, int i) {
    final e = _entries[i];
    final writable = _writable(e);
    final on = _selected.contains(i);

    final valueText = writable ? _valueText(e) : l10n.captureSheetUnknown;

    return InkWell(
      onTap: writable
          ? () => setState(() => on ? _selected.remove(i) : _selected.add(i))
          : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: LifePalette.of(context).line)),
        ),
        child: Row(
          children: [
            Icon(
              writable
                  ? (on ? Icons.check_circle : Icons.radio_button_unchecked)
                  : Icons.block,
              size: 20,
              color: writable
                  ? (on
                        ? LifePalette.of(context).accent
                        : LifePalette.of(context).inkTertiary)
                  : LifePalette.of(context).inkTertiary,
            ),
            const SizedBox(width: 12),
            Icon(
              _typeIcon(e.type),
              size: 18,
              color: writable
                  ? LifePalette.of(context).inkSecondary
                  : LifePalette.of(context).inkTertiary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          '${_typeLabel(l10n, e.type)} · $valueText',
                          style: LifeType.h2(context).copyWith(
                            fontSize: 14,
                            color: writable
                                ? LifePalette.of(context).inkPrimary
                                : LifePalette.of(context).inkTertiary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (writable && !e.confident) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: LifePalette.of(
                              context,
                            ).warning.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            l10n.captureSheetLowConfidence,
                            style: LifeType.caption(context).copyWith(
                              fontSize: 10,
                              color: LifePalette.of(context).warning,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '"${e.raw}"',
                    style: LifeType.caption(context).copyWith(fontSize: 11.5),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (writable)
              IconButton(
                onPressed: () => _edit(i),
                icon: Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: LifePalette.of(context).inkSecondary,
                ),
                tooltip: l10n.captureSheetEdit,
              ),
          ],
        ),
      ),
    );
  }
}

/// Tek sayı düzeltme diyaloğu. Denetleyici diyaloğun kendi ömrüne bağlıdır:
/// kapanma animasyonu sürerken TextField onu kullanmaya devam eder.
class _EditValueDialog extends StatefulWidget {
  const _EditValueDialog({
    required this.title,
    required this.initial,
    required this.invalidText,
    required this.isValid,
  });

  final String title;
  final String initial;
  final String invalidText;
  final bool Function(double value) isValid;

  @override
  State<_EditValueDialog> createState() => _EditValueDialogState();
}

class _EditValueDialogState extends State<_EditValueDialog> {
  late final TextEditingController _ctrl = TextEditingController(
    text: widget.initial,
  );
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _save() {
    final parsed = double.tryParse(_ctrl.text.trim().replaceAll(',', '.'));
    if (parsed == null || !widget.isValid(parsed)) {
      setState(() => _error = widget.invalidText);
      return;
    }
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(errorText: _error),
        onSubmitted: (_) => _save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(material.cancelButtonLabel),
        ),
        TextButton(onPressed: _save, child: Text(material.okButtonLabel)),
      ],
    );
  }
}
