import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/notice_switch.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart'
    show lifeSwitchTheme;
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

/// L2-104 — the one switch for every notice of the app. Says so when the
/// phone itself does not allow them after switching on.
class NoticeControls extends ConsumerWidget {
  const NoticeControls({super.key, this.divider = true});

  final bool divider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final on = ref.watch(noticeSwitchProvider).value;
    final p = LifePalette.of(context);

    Future<void> change(bool value) async {
      final messenger = ScaffoldMessenger.of(context);
      String? say;
      try {
        final allowed = await ref
            .read(noticeSwitchProvider.notifier)
            .set(on: value);
        if (value && !allowed) say = l10n.settingsNoticesBlocked;
      } catch (_) {
        say = l10n.commonNotSavedSnack;
      }
      if (!messenger.mounted) return;
      messenger.settle(Matter.notices);
      if (say != null) {
        // The one about the phone's settings is long and asks for an action.
        messenger.showSnackBar(
          say == l10n.settingsNoticesBlocked
              ? stayingSnackBar(say, matter: Matter.notices)
              : SnackBar(content: Text(say)),
        );
      }
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
      ),
      child: Theme(
        data: Theme.of(context).copyWith(switchTheme: lifeSwitchTheme(p)),
        child: SwitchListTile.adaptive(
          key: const ValueKey('notices-switch'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.settingsNoticesTitle, style: LifeType.body(context)),
          subtitle: Text(
            l10n.settingsNoticesSub,
            style: LifeType.caption(context),
          ),
          value: on ?? true,
          onChanged: on == null ? null : change,
        ),
      ),
    );
  }
}
