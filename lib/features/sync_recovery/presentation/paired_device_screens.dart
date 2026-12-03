import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/features/sync_recovery/presentation/sync_recovery_ui_contract.dart';
import 'package:lifeos/features/sync_recovery/presentation/sync_recovery_widgets.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/glass_button.dart';

/// LIFE-197, YENİ cihaz tarafı: eşleme kodunu gösterir ve eski cihazın onayını
/// bekler. Kod gizli anahtar değildir; yalnız bu eşleme isteğini tanıtır.
class PairedDeviceNewScreen extends ConsumerStatefulWidget {
  const PairedDeviceNewScreen({super.key, this.onPaired});

  final VoidCallback? onPaired;

  @override
  ConsumerState<PairedDeviceNewScreen> createState() =>
      _PairedDeviceNewScreenState();
}

class _PairedDeviceNewScreenState extends ConsumerState<PairedDeviceNewScreen> {
  PairingOffer? _offer;
  PairingResult? _result;
  bool _loading = true;
  bool _failed = false;
  int _run = 0; // süren eski beklemenin sonucunu yok saymak için

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final run = ++_run;
    setState(() {
      _loading = true;
      _failed = false;
      _offer = null;
      _result = null;
    });
    final service = ref.read(syncRecoveryUiServiceProvider);
    PairingOffer offer;
    try {
      offer = await service.startPairingAsNewDevice();
    } catch (_) {
      if (!mounted || run != _run) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
      return;
    }
    if (!mounted || run != _run) return;
    setState(() {
      _offer = offer;
      _loading = false;
    });
    PairingResult result;
    try {
      result = await service.awaitPairing(offer);
    } catch (_) {
      result = PairingResult.unavailable;
    }
    if (!mounted || run != _run) return;
    setState(() => _result = result);
    if (result == PairingResult.paired) {
      if (widget.onPaired != null) {
        widget.onPaired!();
      } else {
        Navigator.of(context).maybePop(true);
      }
    }
  }

  @override
  void dispose() {
    _run++; // bekleyen sonucu yok say
    super.dispose();
  }

  String? _resultText(AppLocalizations l10n) => switch (_result) {
    PairingResult.paired => l10n.syncPairNewDone,
    PairingResult.expired => l10n.syncPairNewExpired,
    PairingResult.rejected => l10n.syncPairNewRejected,
    PairingResult.network => l10n.syncRecoveryErrorNetwork,
    PairingResult.unavailable => l10n.syncRecoveryErrorUnavailable,
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final offer = _offer;
    final result = _result;
    final text = _resultText(l10n);
    final retry = _failed || (result != null && result != PairingResult.paired);
    return LifeScreenScaffold(
      title: l10n.syncPairNewTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(l10n.syncPairNewIntro, style: LifeType.body(context)),
          const SizedBox(height: 16),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_failed)
            RecoveryNotice(
              key: const Key('syncPairNewUnavailable'),
              text: l10n.syncRecoveryErrorUnavailable,
              tone: RecoveryNoticeTone.danger,
              live: true,
            )
          else if (offer != null && result == null) ...[
            // Sonuç (süre doldu, ağ hatası) gelince eski kod ekrandan kalkar.
            RecoveryCodeBox(
              code: offer.displayCode,
              semanticsLabel: l10n.syncPairCodeLabel,
              group: false,
            ),
            const SizedBox(height: 12),
            Text(
              l10n.syncPairNewExpires(
                DateFormat.Hm(
                  Localizations.localeOf(context).toString(),
                ).format(offer.expiresAt.toLocal()),
              ),
              style: LifeType.caption(context),
            ),
            const SizedBox(height: 16),
            if (text == null)
              RecoveryNotice(
                key: const Key('syncPairNewWaiting'),
                text: l10n.syncPairNewWaiting,
                live: true,
              ),
          ],
          if (text != null) ...[
            const SizedBox(height: 8),
            RecoveryNotice(
              key: const Key('syncPairNewResult'),
              text: text,
              tone: result == PairingResult.paired
                  ? RecoveryNoticeTone.success
                  : RecoveryNoticeTone.danger,
              live: true,
            ),
          ],
          if (retry) ...[
            const SizedBox(height: 16),
            GlassButton(
              key: const Key('syncPairNewRetry'),
              label: l10n.syncPairNewRetry,
              variant: GlassButtonVariant.primary,
              expand: true,
              onPressed: _start,
            ),
          ],
        ],
      ),
    );
  }
}

/// LIFE-197, ESKİ cihaz tarafı: yeni cihazın gösterdiği kodu girip onaylar.
class PairedDeviceApproveScreen extends ConsumerStatefulWidget {
  const PairedDeviceApproveScreen({super.key, this.onApproved});

  final VoidCallback? onApproved;

  @override
  ConsumerState<PairedDeviceApproveScreen> createState() =>
      _PairedDeviceApproveScreenState();
}

class _PairedDeviceApproveScreenState
    extends ConsumerState<PairedDeviceApproveScreen> {
  final _input = TextEditingController();
  bool _busy = false;
  bool _done = false;
  PairingApproveResult? _result;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _approve() async {
    if (_busy || _done) return;
    setState(() {
      _busy = true;
      _result = null;
    });
    PairingApproveResult result;
    try {
      result = await ref
          .read(syncRecoveryUiServiceProvider)
          .approvePairing(normalizeRecoveryCode(_input.text));
    } catch (_) {
      result = PairingApproveResult.unavailable;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _result = result;
      // Onaydan sonra ikinci dokunuş "kullanıldı" ile sonucu ezmesin.
      _done = result == PairingApproveResult.approved;
    });
    if (result == PairingApproveResult.approved) widget.onApproved?.call();
  }

  String? _message(AppLocalizations l10n) => switch (_result) {
    PairingApproveResult.approved => l10n.syncPairApproveDone,
    PairingApproveResult.codeInvalid => l10n.syncPairApproveErrorInvalid,
    PairingApproveResult.expired => l10n.syncPairApproveErrorExpired,
    PairingApproveResult.alreadyUsed => l10n.syncPairApproveErrorUsed,
    PairingApproveResult.network => l10n.syncRecoveryErrorNetwork,
    PairingApproveResult.unavailable => l10n.syncRecoveryErrorUnavailable,
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final message = _message(l10n);
    final ok = _result == PairingApproveResult.approved;
    return LifeScreenScaffold(
      title: l10n.syncPairApproveTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          RecoveryWarningCard(text: l10n.syncPairApproveIntro),
          const SizedBox(height: 16),
          RecoveryCodeField(
            key: const Key('syncPairApproveField'),
            controller: _input,
            label: l10n.syncPairCodeLabel,
            minLines: 1,
            textCapitalization: TextCapitalization.characters,
            enabled: !_busy,
            onChanged: (_) => setState(() => _result = null),
          ),
          if (message != null) ...[
            const SizedBox(height: 12),
            RecoveryNotice(
              key: const Key('syncPairApproveResult'),
              text: message,
              tone: ok ? RecoveryNoticeTone.success : RecoveryNoticeTone.danger,
              live: true,
            ),
          ],
          const SizedBox(height: 16),
          GlassButton(
            key: const Key('syncPairApproveAction'),
            label: l10n.syncPairApproveAction,
            variant: GlassButtonVariant.primary,
            size: GlassButtonSize.large,
            expand: true,
            loading: _busy,
            onPressed: _busy || _done || _input.text.trim().isEmpty
                ? null
                : _approve,
          ),
        ],
      ),
    );
  }
}
