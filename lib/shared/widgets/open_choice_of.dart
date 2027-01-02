/// L2-230: the open choices of one record under its card, and the sentence
/// under a total that has records with one. Nothing is shown, asked or
/// listened to while the sync of records is off ([RecordSyncSwitch]).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/data/repositories/record_choice_service.dart';
import 'package:lifeos/core/sync/record_sync_switch.dart';
import 'package:lifeos/domain/write_gate/record_choices.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/open_choice_strip.dart';

class OpenChoiceOf extends ConsumerStatefulWidget {
  const OpenChoiceOf({
    super.key,
    required this.form,
    required this.rowId,
    this.padding = const EdgeInsets.only(top: 8),
  });

  /// Form of the record and the id its screen knows.
  final String form;
  final String rowId;
  final EdgeInsetsGeometry padding;

  @override
  ConsumerState<OpenChoiceOf> createState() => _OpenChoiceOfState();
}

class _OpenChoiceOfState extends ConsumerState<OpenChoiceOf> {
  bool _writing = false;

  @override
  Widget build(BuildContext context) {
    if (!RecordSyncSwitch.isOn) return const SizedBox.shrink();
    final choices =
        ref.watch(openChoicesProvider).value?.of(widget.form, widget.rowId) ??
        const [];
    if (choices.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return const SizedBox.shrink();
    final texts = OpenChoiceTexts.of(l10n);
    return Padding(
      padding: widget.padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final choice in choices)
            OpenChoiceStrip(
              choice: choice,
              texts: texts,
              onPick: _writing ? null : (i) => _pick(choice, i),
            ),
        ],
      ),
    );
  }

  Future<void> _pick(RecordChoice choice, int index) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final failed = AppLocalizations.of(context)?.commonNotSavedSnack;
    setState(() => _writing = true);
    try {
      // False: it was settled or deleted meanwhile, and the strip goes.
      await ref.read(recordChoiceServiceProvider).pick(choice, index);
    } on Object {
      if (failed != null) {
        messenger?.showSnackBar(SnackBar(content: Text(failed)));
      }
    } finally {
      if (mounted) setState(() => _writing = false);
    }
  }
}

/// Under a total: how many of its records wait for a choice, and how many it
/// leaves out.
class OpenChoiceTotalNote extends ConsumerWidget {
  const OpenChoiceTotalNote({super.key, required this.form, this.only});

  final String form;

  /// The rows the total is made of; null: every row of [form].
  final Set<String>? only;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!RecordSyncSwitch.isOn) return const SizedBox.shrink();
    final totals = ref
        .watch(openChoicesProvider)
        .value
        ?.totalsOf(form, only: only);
    if (totals == null || totals.waiting == 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return const SizedBox.shrink();
    final shared = totals.waiting - totals.leftOut;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final text in [
            if (shared > 0) l10n.openChoiceTotalUses(shared),
            if (totals.leftOut > 0) l10n.openChoiceTotalWithout(totals.leftOut),
          ])
            Text(text, style: LifeType.caption(context)),
        ],
      ),
    );
  }
}
