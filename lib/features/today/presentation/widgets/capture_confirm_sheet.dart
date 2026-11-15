import 'package:flutter/material.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/narrative/narrative_item.dart';
import 'package:lifeos/features/brain/domain/people_suggest.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// v2 L3 + LIFE-P0-03 — ZORUNLU onay-önizleme sheet'i ("bunu mu demek istedin?").
/// Satırlar [CaptureCandidate]'tir: ölçüm/finans türleri ve yeni belge türleri
/// (fatura, randevu, garanti, dekont) aynı tek onaydan geçer.
///
/// Dürüstlük kuralları:
/// - Eksik zorunlu alanlı satır (anlaşılmayan parça, tarihsiz fatura/randevu/
///   garanti) SEÇİLEMEZ ve nedeni açıkça görünür (sessizce yutulmaz, uydurulmaz).
/// - Düşük-güvenli yorum sarı "kontrol et" çipiyle vurgulanır ve VARSAYILAN
///   SEÇİLİ GELMEZ (F1.3; tasarım §3.1): kullanıcı bilerek ekler.
/// - Değer ve tarih satırda düzeltilebilir; düzeltme izi adayda tutulur, yeni
///   değer birleşik anlatı şemasının doğrulamasından geçer, düzeltilen satır
///   kullanıcı beyanı sayılır (güvenli) ve seçilir.
/// - Kullanıcı istemediği parçayı tek dokunuşla çıkarır; onay olmadan
///   HİÇBİR ŞEY yazılmaz. Dönen adaylar `confirm` edilmiştir (`canPersist`).
class CaptureConfirmSheet extends StatefulWidget {
  const CaptureConfirmSheet({
    super.key,
    required this.candidates,
    this.currencySymbol = r'$',
    this.currencyCode,
    this.note,
    this.people = const [],
    this.onPeopleChosen,
  });
  final List<CaptureCandidate> candidates;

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

  /// Kullanıcının onayladığı (confirm edilmiş) adayları döndürür; iptalde null.
  static Future<List<CaptureCandidate>?> show(
    BuildContext context,
    List<CaptureCandidate> candidates, {
    String currencySymbol = r'$',
    String? currencyCode,
    String? note,
    List<PersonSuggestion> people = const [],
    ValueChanged<Set<PersonSuggestion>>? onPeopleChosen,
  }) {
    if (BackupLifecycle.isWiping) return Future.value(null);
    final revision = BackupLifecycle.revision;
    return showModalBottomSheet<List<CaptureCandidate>>(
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
            candidates: candidates,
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
  /// Satırda düzeltilen değerler burada tutulur; widget.candidates değişmez.
  late final List<CaptureCandidate> _items = [...widget.candidates];
  final Set<PersonSuggestion> _people = {};

  /// Kullanıcının kendi eliyle düzelttiği satırlar: kullanıcı beyanı sayılır.
  final Set<int> _declared = {};

  late final Set<int> _selected = {
    for (var i = 0; i < _items.length; i++)
      if (_writable(_items[i]) && _confident(_items[i], declared: false)) i,
  };

  bool _confident(CaptureCandidate c, {required bool declared}) =>
      declared || c.provenance.confidence >= CaptureCandidate.reviewThreshold;

  bool _writable(CaptureCandidate c) =>
      c.missingFields.isEmpty &&
      captureCandidateCurrencyMatches(c, widget.currencyCode);

  bool _hasAmount(CandidateKind k) =>
      k.requiresAmount || k == CandidateKind.bill || k == CandidateKind.receipt;

  /// Yeni değer bu tür için geçerli mi? Ölçüm/finans: şema doğrulaması tek
  /// kaynaktır; belge tutarı: sonlu ve pozitif.
  bool _validEdit(CaptureCandidate c, double value) {
    final legacy = legacyEntryOf(c);
    if (legacy == null) return value.isFinite && value > 0;
    return narrativeItemFromCapture(
          CapturedEntry(
            type: legacy.type,
            raw: c.raw,
            amount: value,
            unit: c.unit,
          ),
          DateTime.now(),
        ) !=
        null;
  }

  Future<void> _edit(int i) async {
    final l10n = AppLocalizations.of(context)!;
    final c = _items[i];
    final value = await showDialog<double>(
      context: context,
      builder: (_) => _EditValueDialog(
        title: _kindLabel(l10n, c.kind),
        initial: c.amount == null ? '' : _num(c.amount!),
        invalidText: l10n.captureSheetEditInvalid,
        isValid: (v) => _validEdit(c, v),
      ),
    );
    if (value == null || !mounted) return;
    setState(() {
      _items[i] = c.edited(amount: value, at: DateTime.now());
      _declared.add(i);
      if (_writable(_items[i])) _selected.add(i);
    });
  }

  Future<void> _pickDate(int i) async {
    final c = _items[i];
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: c.date ?? DateTime(today.year, today.month, today.day),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _items[i] = c.edited(date: picked, at: DateTime.now());
      _declared.add(i);
      if (_writable(_items[i])) _selected.add(i);
    });
  }

  /// Finance rows use the profile symbol only after currency validation.
  /// Existing normalized physical-unit labels remain display-only mappings.
  String _valueText(BuildContext context, CaptureCandidate c) {
    final parts = <String>[];
    if (c.amount != null) {
      final n = _num(c.amount!);
      final finance =
          c.kind == CandidateKind.expense ||
          c.kind == CandidateKind.income ||
          c.kind == CandidateKind.bill ||
          c.kind == CandidateKind.receipt;
      if (finance) {
        parts.add('${widget.currencySymbol}$n');
      } else {
        final u = switch (c.unit) {
          'saat' => 'h',
          'dk' => 'min',
          'adet' => '×',
          'adım' => null, // satırdaki tip etiketi zaten "Adım/Steps" diyor
          null => null,
          final other => other, // ml, kcal, km, kg… zaten evrensel
        };
        parts.add(u == null ? n : '$n $u');
      }
    }
    if (c.date != null) {
      parts.add(MaterialLocalizations.of(context).formatMediumDate(c.date!));
    }
    return parts.join(' · ');
  }

  String _kindLabel(AppLocalizations l10n, CandidateKind k) => switch (k) {
    CandidateKind.expense => l10n.captureTypeExpense,
    CandidateKind.income => l10n.captureTypeIncome,
    CandidateKind.water => l10n.captureTypeWater,
    CandidateKind.sleep => l10n.captureTypeSleep,
    CandidateKind.caffeine => l10n.captureTypeCaffeine,
    CandidateKind.workout => l10n.captureTypeWorkout,
    CandidateKind.steps => l10n.captureTypeSteps,
    CandidateKind.mood => l10n.captureTypeMood,
    CandidateKind.bill => l10n.captureTypeBill,
    CandidateKind.appointment => l10n.captureTypeAppointment,
    CandidateKind.warranty => l10n.captureTypeWarranty,
    CandidateKind.receipt => l10n.captureTypeReceipt,
    CandidateKind.unknown => l10n.captureSheetUnknownLabel,
  };

  IconData _kindIcon(CandidateKind k) => switch (k) {
    CandidateKind.expense => Icons.remove_circle_outline,
    CandidateKind.income => Icons.add_circle_outline,
    CandidateKind.water => Icons.water_drop_outlined,
    CandidateKind.sleep => Icons.bedtime_outlined,
    CandidateKind.caffeine => Icons.coffee_outlined,
    CandidateKind.workout => Icons.fitness_center,
    CandidateKind.steps => Icons.directions_walk,
    CandidateKind.mood => Icons.sentiment_satisfied_outlined,
    CandidateKind.bill => Icons.receipt_long_outlined,
    CandidateKind.appointment => Icons.event_outlined,
    CandidateKind.warranty => Icons.verified_user_outlined,
    CandidateKind.receipt => Icons.request_quote_outlined,
    CandidateKind.unknown => Icons.help_outline,
  };

  /// Sayıyı gereksiz ondalıksız yazar (500.0 → 500; 7.5 → 7.5).
  static String _num(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();

  void _apply() {
    if (_people.isNotEmpty) widget.onPeopleChosen?.call({..._people});
    final at = DateTime.now();
    Navigator.of(context).pop(<CaptureCandidate>[
      for (final i in _selected.toList()..sort()) _items[i].confirm(at),
    ]);
  }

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
                for (var i = 0; i < _items.length; i++) _row(context, l10n, i),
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
              onPressed: count == 0 ? null : _apply,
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

  Widget _chip(BuildContext context, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: LifePalette.of(context).warning.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      text,
      style: LifeType.caption(
        context,
      ).copyWith(fontSize: 10, color: LifePalette.of(context).warning),
    ),
  );

  Widget _row(BuildContext context, AppLocalizations l10n, int i) {
    final c = _items[i];
    final writable = _writable(c);
    final on = _selected.contains(i);
    final needsDate =
        c.kind.requiresDate &&
        c.date == null &&
        c.kind != CandidateKind.unknown;
    // Anlaşılmayan / tutarı eksik / para birimi çelişen satır değer göstermez.
    final showValue =
        c.kind != CandidateKind.unknown &&
        !c.missingFields.contains('amount') &&
        captureCandidateCurrencyMatches(c, widget.currencyCode);
    final valueText = showValue
        ? _valueText(context, c)
        : l10n.captureSheetUnknown;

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
              _kindIcon(c.kind),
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
                          valueText.isEmpty
                              ? _kindLabel(l10n, c.kind)
                              : '${_kindLabel(l10n, c.kind)} · $valueText',
                          style: LifeType.h2(context).copyWith(
                            fontSize: 14,
                            color: writable
                                ? LifePalette.of(context).inkPrimary
                                : LifePalette.of(context).inkTertiary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (writable &&
                          !_confident(c, declared: _declared.contains(i))) ...[
                        const SizedBox(width: 8),
                        _chip(context, l10n.captureSheetLowConfidence),
                      ],
                      if (needsDate) ...[
                        const SizedBox(width: 8),
                        _chip(context, l10n.captureSheetDateNeeded),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '"${c.raw}"',
                    style: LifeType.caption(context).copyWith(fontSize: 11.5),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (c.kind.isDocument)
              IconButton(
                key: ValueKey('capture-date-$i'),
                onPressed: () => _pickDate(i),
                icon: Icon(
                  Icons.calendar_today_outlined,
                  size: 18,
                  color: LifePalette.of(context).inkSecondary,
                ),
                tooltip: MaterialLocalizations.of(context).datePickerHelpText,
              ),
            if (_hasAmount(c.kind) && (writable || c.kind.isDocument))
              IconButton(
                key: ValueKey('capture-edit-$i'),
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
