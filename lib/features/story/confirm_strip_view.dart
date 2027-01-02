/// L2-054 — the one confirm strip: the widget. One card per item with
/// exactly three acts while it is open (save, fix, drop) and a visible undo
/// once it is saved. Shows only the items of the owner of now.
library;

import 'package:flutter/material.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart'
    show currencyDigits;
import 'package:lifeos/application/story/no_confirm.dart'
    show confirmSwitchConcerns;
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureExplicitCurrencyCode;
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_switch.dart';
import 'package:lifeos/features/story/strip_words.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Names a kind or a field the strip does not know itself (a leaf's own
/// kind); null = the strip's own words ([StripWords]), never the key.
typedef StripLabel = String? Function(String kindId, String? fieldKey);

/// Words of option [option] of field [fieldKey] of [kindId]; null = the
/// strip's own words ([StripWords.option]), never the option itself.
typedef StripOptionLabel =
    String? Function(String kindId, String fieldKey, String option);

class ConfirmStripView extends StatelessWidget {
  const ConfirmStripView({
    super.key,
    required this.strip,
    required this.ownerRefNow,
    this.headerBuilder,
    this.label,
    this.optionLabel,
  });

  final ConfirmStrip strip;

  /// The owner of now, read at every build and at every tap.
  final String Function() ownerRefNow;

  /// Renders one source status row (requests/L2-151.md: SourceStatusView).
  final Widget Function(BuildContext context, SourceStatus status)?
  headerBuilder;
  final StripLabel? label;

  /// Words of a [ChoiceSpec] option key.
  final StripOptionLabel? optionLabel;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: strip,
    builder: (context, _) {
      final items = strip.itemsOf(ownerRefNow());
      final header = headerBuilder == null
          ? const <SourceStatus>[]
          : strip.header;
      if (items.isEmpty && header.isEmpty) return const SizedBox.shrink();
      // One card carries the confirm switch: the last saved one it concerns.
      final switchOn = items
          .where(
            (i) =>
                i.state == StripItemState.saved &&
                i.source == null &&
                !i.input.temporary &&
                confirmSwitchConcerns(i.proposal),
          )
          .lastOrNull
          ?.itemId;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final s in header) headerBuilder!(context, s),
          for (final i in items)
            StripItemCard(
              key: ValueKey('strip-item-${i.itemId}'),
              item: i,
              strip: strip,
              ownerRefNow: ownerRefNow,
              label: label,
              optionLabel: optionLabel,
              withSwitch: i.itemId == switchOn,
            ),
        ],
      );
    },
  );
}

class StripItemCard extends StatelessWidget {
  const StripItemCard({
    super.key,
    required this.item,
    required this.strip,
    required this.ownerRefNow,
    this.label,
    this.optionLabel,
    this.withSwitch = false,
  });

  /// The card offers to turn asking off or on again.
  final bool withSwitch;

  final StripItem item;
  final ConfirmStrip strip;
  final String Function() ownerRefNow;
  final StripLabel? label;
  final StripOptionLabel? optionLabel;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final words = StripWords(l, locale);
    final busy = strip.isBusy(item.itemId);
    final open = item.state == StripItemState.open;
    final openFields = openFieldsOf(item);
    final p = item.proposal;
    // L2-055: a write the strip made without a tap says so while it stands.
    final state = strip.savedWithoutAsking(item.itemId)
        ? l.stripSavedWithoutAsking
        : _stateText(l, item);
    final note =
        (item.note == StripNote.rejected
            ? words.refusal(
                item.proposal,
                item.refusal,
                existing: item.existing,
                profileCurrency: item.input.profileCurrency,
              )
            : null) ??
        stripNoteText(l, item.note);
    final kind = kindName(l, p.kindId, label);
    final title = words.title(p);
    final notes = words.notes(p);
    bool linkLost(SourcedField f) => item.linkLost && f.value is EntityRef;
    final shown = [
      for (final f in p.fields)
        (
          f,
          fieldName(l, p.kindId, f.key, label),
          // L2-067: a link that could not be kept is not shown as one.
          linkLost(f)
              ? l.stripEntityNone
              : _valueText(words, f) ?? l.stripAsked,
        ),
    ];
    // A sign the person's currency does not resolve: the amount stays as
    // told and only its currency is asked (not 'not clear, not saved').
    final askCurrency = {
      for (final f in p.fields)
        if (f.value case Money(currency: currencyAsked)) f.key,
    };
    // A field whose source is missing says only that, not also 'missing'.
    final noSource = {
      for (final pr in item.problems)
        if (pr.code == 'no_source') pr.key,
    };
    // Desk 19 D: a settled item asks nothing more; a saved record is never
    // its own double ('You already have this rule' beside 'Saved').
    final problems = [
      if (open)
        for (final pr in item.problems)
          if (!(pr.code == 'missing' && noSource.contains(pr.key)) &&
              !(pr.code == 'currency' && askCurrency.contains(pr.key)))
            words.problem(
              p.kindId,
              pr,
              proposal: p,
              profileCurrency: item.input.profileCurrency,
            ),
    ];
    // A screen reader reads the card as one sentence first; the fields stay
    // their own buttons (fix) after it.
    final sentence = [
      kind,
      ?title,
      for (final (_, name, value) in shown) '$name: $value',
    ].join('. ');
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Semantics(
        container: true,
        label: sentence,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Text(kind, style: theme.textTheme.titleSmall),
              ),
              if (title != null)
                ExcludeSemantics(
                  child: Text(title, style: theme.textTheme.bodyMedium),
                ),
              if (item.source != null)
                Text(
                  l.stripFromSource(words.sourceName(item.source!)),
                  style: theme.textTheme.bodySmall,
                ),
              const SizedBox(height: 4),
              for (final (f, name, value) in shown)
                _FieldRow(
                  field: f,
                  name: name,
                  value: f.value == null ? null : value,
                  open: openFields.contains(f.key) || linkLost(f),
                  onTap: open && !busy ? () => _fixField(context, f) : null,
                ),
              for (final n in notes) _Line(n),
              if (!open)
                const SizedBox.shrink()
              else if (askCurrency.isNotEmpty) ...[
                _Line('${l.stripCurrency}: ${l.stripAsked}', error: true),
                if (_signMoney(item) case (final key, final money)?)
                  // One tap answers it; another currency is typed with "Fix".
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Semantics(
                      button: true,
                      label: '${l.stripCurrency}: ${money.currency}',
                      excludeSemantics: true,
                      child: ActionChip(
                        key: ValueKey('strip-currency-${item.itemId}'),
                        label: Text(money.currency),
                        onPressed: busy
                            ? null
                            : () => strip.fix(item.itemId, key, money),
                      ),
                    ),
                  ),
              ] else if (currencyBlocked(item))
                _Line(l.stripCurrencyUnclear, error: true),
              for (final text in problems) _Line(text, error: true),
              if (hasConflict(item) && open) ..._conflict(context, l, words),
              if (item.alternatives.length > 1 && open)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: busy
                        ? null
                        : () => strip.switchAlternative(
                            item.itemId,
                            (item.shown + 1) % item.alternatives.length,
                          ),
                    child: Text(
                      l.stripOtherReading(
                        item.shown + 1,
                        item.alternatives.length,
                      ),
                    ),
                  ),
                ),
              if (_otherInput(item, open) case final k?)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    key: ValueKey('strip-split-${item.itemId}'),
                    onPressed: busy ? null : () => strip.split(item.itemId, k),
                    child: Text(l.stripKeepSeparately),
                  ),
                ),
              if (state != null) _Line(state),
              if (note != null) _Line(note, error: item.note != StripNote.none),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  if (open) ...[
                    FilledButton(
                      key: ValueKey('strip-save-${item.itemId}'),
                      onPressed: !busy && item.canChoose
                          ? () => strip.choose(
                              item.itemId,
                              ownerRefNow: ownerRefNow(),
                            )
                          : null,
                      child: Text(l.stripSave),
                    ),
                    OutlinedButton(
                      key: ValueKey('strip-fix-${item.itemId}'),
                      onPressed: busy || p.fields.isEmpty
                          ? null
                          : () => _fixField(context, _firstToFix(openFields)),
                      child: Text(l.stripFix),
                    ),
                    TextButton(
                      key: ValueKey('strip-drop-${item.itemId}'),
                      onPressed: busy ? null : () => strip.drop(item.itemId),
                      child: Text(l.stripDrop),
                    ),
                  ],
                  if (canUndo(item))
                    OutlinedButton.icon(
                      key: ValueKey('strip-undo-${item.itemId}'),
                      icon: const Icon(Icons.undo),
                      onPressed: busy
                          ? null
                          : () => strip.undo(
                              item.itemId,
                              ownerRefNow: ownerRefNow(),
                            ),
                      label: Text(l.stripUndo),
                    ),
                  if (item.state == StripItemState.undone)
                    TextButton(
                      key: ValueKey('strip-again-${item.itemId}'),
                      onPressed: busy ? null : () => strip.reopen(item.itemId),
                      child: Text(l.stripSaveAgain),
                    ),
                  if (busy)
                    const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                ],
              ),
              if (withSwitch) ConfirmSwitchCardAction(ownerRefNow: ownerRefNow),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _conflict(
    BuildContext context,
    AppLocalizations l,
    StripWords words,
  ) => [
    _Line(words.existing(item.proposal, item.existing!)),
    Wrap(
      spacing: 8,
      children: [
        for (final (c, text) in [
          (ConflictChoice.keepExisting, l.stripKeepExisting),
          if (words.offersKeepBoth(item.proposal.kindId, item.proposal))
            (ConflictChoice.keepBoth, l.stripKeepBoth),
          if (words.offersReplace(item.proposal, item.existing))
            (ConflictChoice.replace, l.stripReplace),
        ])
          ChoiceChip(
            key: ValueKey('strip-conflict-${c.name}-${item.itemId}'),
            label: Text(text),
            selected: item.conflict == c,
            onSelected: strip.isBusy(item.itemId)
                ? null
                : (_) => strip.setConflict(item.itemId, c),
          ),
      ],
    ),
  ];

  SourcedField _firstToFix(Set<String> open) {
    for (final f in item.proposal.fields) {
      if (open.contains(f.key)) return f;
    }
    return item.proposal.fields.first;
  }

  String? _valueText(StripWords words, SourcedField f) {
    final v = f.value;
    if (v is String && f.spec is ChoiceSpec && optionLabel != null) {
      final own = optionLabel!(item.proposal.kindId, f.key, v);
      if (own != null) return own;
    }
    return words.value(item.proposal.kindId, f);
  }

  Future<void> _fixField(BuildContext context, SourcedField f) async {
    final l = AppLocalizations.of(context)!;
    final words = StripWords(
      l,
      Localizations.localeOf(context).toLanguageTag(),
    );
    final kindId = item.proposal.kindId;
    final value = await editStripField(
      context,
      field: f,
      name: fieldName(l, kindId, f.key, label),
      fallbackCurrency: item.input.profileCurrency,
      optionLabel: (o) =>
          optionLabel?.call(kindId, f.key, o) ??
          words.option(kindId, f.key, f.spec, o) ??
          l.stripValueUnreadable,
    );
    if (value == null) return;
    strip.fix(item.itemId, f.key, value);
  }
}

/// The money field of [i] whose bare "$" left the currency open, as money of
/// the one currency the record would be kept in, when "$" can mean it; null
/// when there is none to offer. Offered, never taken without the tap.
(String, Money)? _signMoney(StripItem i) {
  final kept = i.input.profileCurrency?.toUpperCase();
  // Only a bare "$" is ever asked (`captureBareDollarSign`).
  if (kept == null ||
      captureExplicitCurrencyCode(r'$1', profileCurrency: kept) != kept) {
    return null;
  }
  for (final f in i.proposal.fields) {
    if (f.value case Money(
      currency: currencyAsked,
      :final minor,
    ) when currencyDigits(kept) == currencyDigits(currencyAsked)) {
      return (f.key, Money(minor, kept));
    }
  }
  return null;
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.field,
    required this.name,
    required this.value,
    required this.open,
    required this.onTap,
  });

  final SourcedField field;
  final String name;
  final String? value;
  final bool open;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final shown = value ?? l.stripAsked;
    return InkWell(
      onTap: onTap,
      child: Container(
        // A tap target of at least 48 dp (fix of this field).
        constraints: const BoxConstraints(minHeight: 48),
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Semantics(
          button: onTap != null,
          label: '$name: $shown',
          excludeSemantics: true,
          child: Wrap(
            spacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('$name:', style: theme.textTheme.bodyMedium),
              Text(
                shown,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: open ? theme.colorScheme.error : null,
                ),
              ),
              if (open && onTap != null)
                Icon(Icons.edit, size: 16, color: theme.colorScheme.error),
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.text, {this.error = false});
  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: error ? theme.colorScheme.error : null,
        ),
      ),
    );
  }
}

/// The strip's word for a kind: a leaf's own [label], else [StripWords],
/// else the neutral word. Never the id.
String kindName(AppLocalizations l, String kindId, StripLabel? label) =>
    label?.call(kindId, null) ??
    StripWords(l, l.localeName).kind(kindId) ??
    l.stripKindOther;

/// The strip's word for a field: a leaf's own [label], else [StripWords],
/// else the neutral word. Never the key.
String fieldName(
  AppLocalizations l,
  String kindId,
  String key,
  StripLabel? label,
) =>
    label?.call(kindId, key) ??
    StripWords(l, l.localeName).fieldOrOther(kindId, key);

String? _stateText(AppLocalizations l, StripItem i) => switch (i.state) {
  StripItemState.open => null,
  StripItemState.saved => l.stripSaved,
  StripItemState.dropped => l.stripDropped,
  StripItemState.undone => l.stripUndone,
  StripItemState.refused => l.stripRefused,
  StripItemState.failed => l.stripFailed,
};

/// The sentence of a note; null when there is none. Also the import screen's
/// reason of a record it did not save.
String? stripNoteText(AppLocalizations l, StripNote n) => switch (n) {
  StripNote.none => null,
  StripNote.duplicate => l.stripNoteDuplicate,
  StripNote.foreignOwner => l.stripNoteForeignOwner,
  StripNote.noGate => l.stripNoteNoGate,
  StripNote.interfered => l.stripNoteInterfered,
  StripNote.expired => l.stripNoteExpired,
  StripNote.rejected => l.stripNoteRejected,
  StripNote.failed => l.stripFailed,
  StripNote.notUnderstood => l.stripNoteNotUnderstood,
};

/// One editor per [FieldSpec]; returns the new value, null when cancelled.
/// A typed value that is not valid is not taken (the sheet says so).
Future<Object?> editStripField(
  BuildContext context, {
  required SourcedField field,
  required String name,
  String? fallbackCurrency,
  String Function(String option)? optionLabel,
}) async {
  final spec = field.spec;
  switch (spec) {
    case DaySpec():
      final now = DateTime.now();
      final cur = field.value is String
          ? DateTime.tryParse(field.value! as String)
          : null;
      final d = await showDatePicker(
        context: context,
        initialDate: cur ?? now,
        firstDate: DateTime(now.year - 5),
        lastDate: DateTime(now.year + 5),
        helpText: name,
      );
      return d == null ? null : dayKeyOf(d);
    case TimeSpec():
      final parts = field.value is String
          ? (field.value! as String).split(':')
          : const <String>[];
      final t = await showTimePicker(
        context: context,
        initialTime: parts.length == 2
            ? TimeOfDay(
                hour: int.tryParse(parts[0]) ?? 0,
                minute: int.tryParse(parts[1]) ?? 0,
              )
            : TimeOfDay.now(),
        helpText: name,
      );
      return t == null ? null : timeKeyOf(t.hour, t.minute);
    case MoneySpec() || QuantitySpec() || TextSpec() || ChoiceSpec():
      return showDialog<Object?>(
        context: context,
        builder: (_) => StripFieldDialog(
          field: field,
          name: name,
          fallbackCurrency: fallbackCurrency,
          optionLabel: optionLabel,
        ),
      );
  }
}

/// The typed editors: money, quantity, text and choice.
class StripFieldDialog extends StatefulWidget {
  const StripFieldDialog({
    super.key,
    required this.field,
    required this.name,
    this.fallbackCurrency,
    this.optionLabel,
  });

  final SourcedField field;
  final String name;
  final String? fallbackCurrency;
  final String Function(String option)? optionLabel;

  @override
  State<StripFieldDialog> createState() => _StripFieldDialogState();
}

class _StripFieldDialogState extends State<StripFieldDialog> {
  late final TextEditingController _text;
  late final TextEditingController _currency;
  String? _unit;
  String? _choice;
  bool _invalid = false;

  @override
  void initState() {
    super.initState();
    final v = widget.field.value;
    final spec = widget.field.spec;
    _text = TextEditingController(
      text: switch (v) {
        Money m => _plainMinor(m),
        Quantity q => _plainNumber(q.value),
        String s when spec is TextSpec => s,
        _ => '',
      },
    );
    _currency = TextEditingController(
      text: v is Money ? v.currency : (widget.fallbackCurrency ?? ''),
    );
    if (spec is QuantitySpec) {
      _unit = v is Quantity && spec.units.contains(v.unit)
          ? v.unit
          : (spec.units.isEmpty ? null : spec.units.first);
    }
    if (spec is ChoiceSpec) {
      _choice = v is String && spec.options.contains(v) ? v : null;
    }
  }

  bool get _currencyAsked =>
      widget.field.spec is MoneySpec && _currency.text.trim().isEmpty;

  @override
  void dispose() {
    _text.dispose();
    _currency.dispose();
    super.dispose();
  }

  Object? _value() {
    final spec = widget.field.spec;
    switch (spec) {
      case MoneySpec():
        final c = _currency.text.trim().toUpperCase();
        if (!RegExp(r'^[A-Z]{3}$').hasMatch(c)) return null;
        final minor = minorOf(_text.text, c);
        return minor == null ? null : Money(minor, c);
      case QuantitySpec():
        final n = numberOf(_text.text);
        return n == null || _unit == null ? null : Quantity(n, _unit!);
      case TextSpec():
        final t = _text.text.trim();
        return t.isEmpty || t.length > spec.maxLength ? null : t;
      case ChoiceSpec():
        return _choice;
      case DaySpec() || TimeSpec():
        return null;
    }
  }

  void _done() {
    final v = _value();
    if (v == null) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop(v);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final spec = widget.field.spec;
    return AlertDialog(
      title: Text(widget.name),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (spec is MoneySpec || spec is QuantitySpec || spec is TextSpec)
              TextField(
                key: const ValueKey('strip-field-text'),
                controller: _text,
                // An amount whose currency is asked: the cursor goes there.
                autofocus: !_currencyAsked,
                keyboardType: spec is TextSpec
                    ? TextInputType.text
                    : const TextInputType.numberWithOptions(decimal: true),
                maxLength: spec is TextSpec ? spec.maxLength : null,
                decoration: InputDecoration(labelText: widget.name),
                onSubmitted: (_) => _done(),
              ),
            if (spec is MoneySpec)
              TextField(
                key: const ValueKey('strip-field-currency'),
                controller: _currency,
                autofocus: _currencyAsked,
                textCapitalization: TextCapitalization.characters,
                maxLength: 3,
                decoration: InputDecoration(labelText: l.stripCurrency),
              ),
            if (spec is QuantitySpec && spec.units.length > 1)
              DropdownButton<String>(
                key: const ValueKey('strip-field-unit'),
                value: _unit,
                isExpanded: true,
                items: [
                  for (final u in spec.units)
                    DropdownMenuItem(
                      value: u,
                      // The unit in words, with the number typed (or one).
                      child: Text(
                        StripWords(
                          l,
                          l.localeName,
                        ).quantity(Quantity(numberOf(_text.text) ?? 1, u)),
                      ),
                    ),
                ],
                onChanged: (u) => setState(() => _unit = u),
              ),
            if (spec is ChoiceSpec)
              for (final o in spec.options)
                ListTile(
                  key: ValueKey('strip-field-option-$o'),
                  title: Text(widget.optionLabel?.call(o) ?? o),
                  leading: Icon(
                    _choice == o
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  onTap: () => setState(() => _choice = o),
                ),
            if (_invalid)
              Text(
                l.stripInvalid,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.stripFixCancel),
        ),
        FilledButton(
          key: const ValueKey('strip-field-done'),
          onPressed: _done,
          child: Text(l.stripFixDone),
        ),
      ],
    );
  }
}

String _plainMinor(Money m) {
  final digits = currencyDigits(m.currency);
  if (digits == 0) return '${m.minor}';
  final s = m.minor.toString().padLeft(digits + 1, '0');
  return '${s.substring(0, s.length - digits)}.${s.substring(s.length - digits)}';
}

String _plainNumber(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toString();

/// The index of the shown alternative when it came from another input than
/// the item's first one (a merge across inputs), else null.
int? _otherInput(StripItem i, bool open) {
  if (!open || i.alternatives.length < 2) return null;
  final first = i.alternatives.first.input.inputId;
  if (i.shown == 0 || i.alternatives[i.shown].input.inputId == first) {
    for (final (k, a) in i.alternatives.indexed) {
      if (a.input.inputId != first) return k;
    }
    return null;
  }
  return i.shown;
}
