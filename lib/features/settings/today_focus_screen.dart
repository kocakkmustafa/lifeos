import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/domain/today/priority/today_focus.dart';
import 'package:lifeos/features/today/domain/today_focus_providers.dart';
import 'package:lifeos/features/today/widgets/today_focus_picker.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/settings/today-focus` — Bugün odak alanlarını değiştirir (LIFE-P0-04b).
/// Boş seçim kaydedilebilir: "genel sıralama".
class TodayFocusScreen extends ConsumerStatefulWidget {
  const TodayFocusScreen({super.key});

  @override
  ConsumerState<TodayFocusScreen> createState() => _TodayFocusScreenState();
}

class _TodayFocusScreenState extends ConsumerState<TodayFocusScreen> {
  Set<TodayFocusArea>? _draft;
  bool _saving = false;

  Future<void> _save(Set<TodayFocusArea> areas) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref.read(todayFocusAreasProvider.notifier).save(areas);
      messenger.showSnackBar(SnackBar(content: Text(l10n.todayFocusSaved)));
    } on Object {
      messenger.showSnackBar(SnackBar(content: Text(l10n.genericError)));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stored = ref.watch(todayFocusAreasProvider);
    final loaded = stored.hasValue;
    final selected = _draft ?? stored.value ?? const <TodayFocusArea>{};
    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      appBar: AppBar(title: Text(l10n.todayFocusTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(l10n.todayFocusIntro, style: LifeType.caption(context)),
            const SizedBox(height: 16),
            TodayFocusPicker(
              selected: selected,
              enabled: loaded,
              onChanged: (next) => setState(() => _draft = next),
            ),
            if (loaded && selected.isEmpty) ...[
              const SizedBox(height: 14),
              Text(
                l10n.todayFocusGeneralHint,
                key: const ValueKey('today-focus-general-hint'),
                style: LifeType.caption(context),
              ),
            ],
            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: FilledButton(
                key: const ValueKey('today-focus-save'),
                onPressed: (!loaded || _saving) ? null : () => _save(selected),
                child: Text(l10n.todayFocusSave),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
