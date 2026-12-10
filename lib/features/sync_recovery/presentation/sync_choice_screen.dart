import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/sync_recovery/presentation/sync_recovery_ui_contract.dart';
import 'package:lifeos/features/sync_recovery/presentation/sync_recovery_widgets.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/glass_button.dart';

/// Seçimin tek cümlelik sonucu. İlk kurulum ekranı ve ayarlar AYNI cümleyi
/// kullanır (LIFE-200): metin tek yerde, bu işlevde seçilir.
String syncChoiceConsequence(AppLocalizations l10n, SyncChoice? choice) =>
    switch (choice) {
      SyncChoice.encrypted => l10n.syncChoiceEncryptedConsequence,
      SyncChoice.localOnly => l10n.syncChoiceLocalConsequence,
      null => l10n.syncChoiceNotChosen,
    };

/// LIFE-200: ilk kurulumda eşitleme seçimi. İki seçenek ve her birinin tek
/// cümle sonucu birlikte görünür; ön seçili değildir (onay sayılacak varsayılan
/// yok) ve seçilene dek "Devam" kapalıdır.
class SyncChoiceScreen extends ConsumerStatefulWidget {
  const SyncChoiceScreen({super.key, this.initial, this.onContinue});

  final SyncChoice? initial;

  /// Seçim yapılınca çağrılır. `encrypted` için çağıran kurtarma kodu ekranına
  /// yönlendirir (seçim kod doğrulanana dek yazılmaz); `localOnly` için seçim
  /// servise yazılmış olarak gelir.
  final ValueChanged<SyncChoice>? onContinue;

  @override
  ConsumerState<SyncChoiceScreen> createState() => _SyncChoiceScreenState();
}

class _SyncChoiceScreenState extends ConsumerState<SyncChoiceScreen> {
  late SyncChoice? _selected = widget.initial;
  bool _busy = false;

  bool _failed = false;

  Future<void> _continue() async {
    final choice = _selected;
    if (choice == null || _busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    if (choice == SyncChoice.localOnly) {
      try {
        await ref.read(syncRecoveryUiServiceProvider).chooseLocalOnly();
      } catch (_) {
        // Seçim yazılamadıysa devam edilmez; kullanıcı yeniden dener.
        if (!mounted) return;
        setState(() {
          _busy = false;
          _failed = true;
        });
        return;
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (widget.onContinue != null) {
      widget.onContinue!(choice);
    } else {
      Navigator.of(context).maybePop(choice);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LifeScreenScaffold(
      title: l10n.syncChoiceTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(l10n.syncChoiceIntro, style: LifeType.body(context)),
          const SizedBox(height: 16),
          _ChoiceCard(
            key: const Key('syncChoiceEncrypted'),
            title: l10n.syncChoiceEncryptedTitle,
            consequence: l10n.syncChoiceEncryptedConsequence,
            selected: _selected == SyncChoice.encrypted,
            onTap: () => setState(() => _selected = SyncChoice.encrypted),
          ),
          const SizedBox(height: 12),
          _ChoiceCard(
            key: const Key('syncChoiceLocal'),
            title: l10n.syncChoiceLocalTitle,
            consequence: l10n.syncChoiceLocalConsequence,
            selected: _selected == SyncChoice.localOnly,
            onTap: () => setState(() => _selected = SyncChoice.localOnly),
          ),
          if (_failed) ...[
            const SizedBox(height: 12),
            RecoveryNotice(
              key: const Key('syncChoiceFailed'),
              text: l10n.syncRecoveryErrorUnavailable,
              tone: RecoveryNoticeTone.danger,
              live: true,
            ),
          ],
          const SizedBox(height: 20),
          GlassButton(
            key: const Key('syncChoiceContinue'),
            label: l10n.syncChoiceContinue,
            variant: GlassButtonVariant.primary,
            size: GlassButtonSize.large,
            expand: true,
            loading: _busy,
            onPressed: _selected == null || _busy ? null : _continue,
          ),
        ],
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    super.key,
    required this.title,
    required this.consequence,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String consequence;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: title,
      hint: consequence,
      onTap: onTap,
      child: ExcludeSemantics(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? p.accent : p.line,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? p.accent : p.inkSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: LifeType.h2(context)),
                      const SizedBox(height: 6),
                      Text(consequence, style: LifeType.body(context)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ayarlar için özet: mevcut seçimin AYNI tek cümlelik sonucunu gösterir.
/// Ayarlar ekranına yerleştirmek `lib/features/settings/**` sahibinin işidir
/// (sözleşme isteği); bu parça yalnız hazır bileşendir.
class SyncChoiceSummary extends ConsumerStatefulWidget {
  const SyncChoiceSummary({super.key, this.onChange});

  final VoidCallback? onChange;

  @override
  ConsumerState<SyncChoiceSummary> createState() => _SyncChoiceSummaryState();
}

class _SyncChoiceSummaryState extends ConsumerState<SyncChoiceSummary> {
  // Gelecek bir kez okunur; her çizimde yeniden sorulmaz.
  late final Future<SyncChoice?> _choice = ref
      .read(syncRecoveryUiServiceProvider)
      .currentChoice();

  VoidCallback? get onChange => widget.onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return FutureBuilder<SyncChoice?>(
      future: _choice,
      builder: (context, snap) {
        // Okuma hatasında hiçbir şey söylenmez: "seçmedin" demek, seçim şifreliyse
        // yanlış gizlilik beyanı olurdu.
        if (snap.connectionState != ConnectionState.done || snap.hasError) {
          return const SizedBox.shrink();
        }
        return LifeCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.syncChoiceSettingsTitle, style: LifeType.h2(context)),
              const SizedBox(height: 6),
              Text(
                syncChoiceConsequence(l10n, snap.data),
                key: const Key('syncChoiceSummaryText'),
                style: LifeType.body(context),
              ),
              if (onChange != null) ...[
                const SizedBox(height: 8),
                TextButton(
                  key: const Key('syncChoiceChange'),
                  onPressed: onChange,
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  child: Text(l10n.syncChoiceChange),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
