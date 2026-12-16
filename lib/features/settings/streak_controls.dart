import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/streak_preferences.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart'
    show lifeSwitchTheme;
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// D5 (LIFE-128) — "Serileri göster" anahtarı + duraklat/sürdür anahtarı.
/// Tercihi yalnız [streakPreferencesProvider] yazar. Duraklatma anahtarı seri
/// kapalıyken görünmez.
class StreakControls extends ConsumerWidget {
  const StreakControls({super.key, this.divider = true});

  final bool divider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final prefs = ref.watch(streakPreferencesProvider).value;
    final enabled = prefs?.enabled ?? false;
    final paused = prefs?.paused ?? false;
    final notifier = ref.read(streakPreferencesProvider.notifier);
    final p = LifePalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(switchTheme: lifeSwitchTheme(p)),
        child: Column(
          children: [
            SwitchListTile.adaptive(
              key: const ValueKey('streak-show-switch'),
              contentPadding: EdgeInsets.zero,
              title: Text(
                l10n.settingsStreakShowTitle,
                style: LifeType.body(context),
              ),
              subtitle: Text(
                l10n.settingsStreakShowSub,
                style: LifeType.caption(context),
              ),
              value: enabled,
              onChanged: prefs == null ? null : (v) => notifier.setEnabled(v),
            ),
            if (enabled)
              SwitchListTile.adaptive(
                key: const ValueKey('streak-pause-switch'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.settingsStreakPauseTitle,
                  style: LifeType.body(context),
                ),
                subtitle: Text(
                  l10n.settingsStreakPauseSub,
                  style: LifeType.caption(context),
                ),
                value: paused,
                onChanged: (v) => v ? notifier.pause() : notifier.resume(),
              ),
          ],
        ),
      ),
    );
  }
}
