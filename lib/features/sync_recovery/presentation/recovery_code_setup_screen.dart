import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/sync_recovery/presentation/sync_recovery_ui_contract.dart';
import 'package:lifeos/features/sync_recovery/presentation/sync_recovery_widgets.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/glass_button.dart';

enum _SetupStep { show, verify }

/// Kopyalanan kodun panodan silinme gecikmesi (testlerde kısaltılabilir).
@visibleForTesting
Duration clipboardClearDelay = const Duration(seconds: 60);

/// LIFE-197: şifreli eşitlemeyi açmadan önce kurtarma kodunu gösterir ve
/// kullanıcıya yeniden girdirerek doğrular. "Eşitlemeyi aç" düğmesi kod
/// doğrulanana dek kapalıdır; kodsuz kaybın sonucu kod gösterilmeden önce açıkça
/// yazılır ve kullanıcı onaylamadan ilerlenmez (karar A).
class RecoveryCodeSetupScreen extends ConsumerStatefulWidget {
  const RecoveryCodeSetupScreen({super.key, this.onEnabled});

  /// Eşitleme açıldığında çağrılır; verilmezse ekran `true` ile kapanır.
  final VoidCallback? onEnabled;

  @override
  ConsumerState<RecoveryCodeSetupScreen> createState() =>
      _RecoveryCodeSetupScreenState();
}

class _RecoveryCodeSetupScreenState
    extends ConsumerState<RecoveryCodeSetupScreen> {
  final _input = TextEditingController();
  _SetupStep _step = _SetupStep.show;
  String? _code;
  bool _loading = true;
  bool _loadFailed = false;
  bool _acknowledged = false;
  bool _copied = false;
  bool _verified = false;
  bool _busy = false;
  bool _done = false; // başarıdan sonra ikinci dokunuş aynı işi yinelemesin
  RecoveryVerifyResult? _error;
  bool _enableFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final code = await ref
          .read(syncRecoveryUiServiceProvider)
          .beginRecoveryCodeSetup();
      if (!mounted) return;
      setState(() {
        _code = code;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadFailed = true;
        _loading = false;
      });
    }
  }

  Future<void> _copy() async {
    final code = _code;
    if (code == null) return;
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    setState(() => _copied = true);
    // Kod panoda kalmasın: bir dakika sonra pano hâlâ aynı koddaysa temizlenir
    // (ekran kapansa da çalışır; başka bir şey kopyalandıysa dokunulmaz).
    Future<void>.delayed(clipboardClearDelay, () async {
      final data = await Clipboard.getData(Clipboard.kTextPlain);
      if (data?.text == code) {
        await Clipboard.setData(const ClipboardData(text: ''));
      }
    });
  }

  Future<void> _check() async {
    if (_busy || _done) return;
    setState(() {
      _busy = true;
      _error = null;
      _enableFailed = false;
    });
    RecoveryVerifyResult result;
    try {
      result = await ref
          .read(syncRecoveryUiServiceProvider)
          .verifyRecoveryCode(normalizeRecoveryCode(_input.text));
    } catch (_) {
      // İstisna iletisi kod içerebilir: hiçbir yere yazılmaz, "servis yok" denir.
      result = RecoveryVerifyResult.unavailable;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _verified = result == RecoveryVerifyResult.verified;
      _error = _verified ? null : result;
    });
  }

  Future<void> _enable() async {
    if (!_verified || _busy || _done) return;
    setState(() {
      _busy = true;
      _enableFailed = false;
    });
    bool ok;
    try {
      ok = await ref.read(syncRecoveryUiServiceProvider).enableEncryptedSync();
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _enableFailed = !ok;
      _done = ok;
    });
    if (!ok) return;
    if (widget.onEnabled != null) {
      widget.onEnabled!();
    } else {
      Navigator.of(context).maybePop(true);
    }
  }

  String? _errorText(AppLocalizations l10n) => switch (_error) {
    RecoveryVerifyResult.formatInvalid => l10n.syncRecoveryErrorFormat,
    RecoveryVerifyResult.mismatch => l10n.syncRecoveryErrorMismatch,
    RecoveryVerifyResult.unavailable => l10n.syncRecoveryErrorUnavailable,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LifeScreenScaffold(
      title: _step == _SetupStep.show
          ? l10n.syncRecoverySetupTitle
          : l10n.syncRecoveryVerifyTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (_loadFailed || _code == null)
            RecoveryNotice(
              key: const Key('syncRecoveryUnavailable'),
              text: l10n.syncRecoveryErrorUnavailable,
              tone: RecoveryNoticeTone.danger,
              live: true,
            )
          else if (_step == _SetupStep.show)
            ..._showStep(context, l10n)
          else
            ..._verifyStep(context, l10n),
        ],
      ),
    );
  }

  List<Widget> _showStep(BuildContext context, AppLocalizations l10n) => [
    RecoveryWarningCard(text: l10n.syncRecoverySetupLossWarning),
    const SizedBox(height: 16),
    Text(l10n.syncRecoverySetupWhy, style: LifeType.body(context)),
    const SizedBox(height: 16),
    RecoveryCodeBox(code: _code!, semanticsLabel: l10n.syncRecoveryCodeLabel),
    const SizedBox(height: 12),
    GlassButton(
      key: const Key('syncRecoveryCopy'),
      label: l10n.syncRecoveryCopyAction,
      icon: Icons.copy_outlined,
      onPressed: _copy,
      expand: true,
    ),
    if (_copied) ...[
      const SizedBox(height: 8),
      RecoveryNotice(
        text: l10n.syncRecoveryCopied,
        tone: RecoveryNoticeTone.success,
        live: true,
      ),
    ],
    const SizedBox(height: 16),
    // Arka plandaki DecoratedBox ListTile boyasını gizlemesin diye Material.
    Material(
      type: MaterialType.transparency,
      child: CheckboxListTile(
        key: const Key('syncRecoveryAck'),
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        value: _acknowledged,
        onChanged: (v) => setState(() => _acknowledged = v ?? false),
        title: Text(l10n.syncRecoveryAckLabel, style: LifeType.body(context)),
      ),
    ),
    const SizedBox(height: 12),
    GlassButton(
      key: const Key('syncRecoveryContinue'),
      label: l10n.syncRecoveryContinueAction,
      variant: GlassButtonVariant.primary,
      size: GlassButtonSize.large,
      expand: true,
      onPressed: _acknowledged
          ? () => setState(() => _step = _SetupStep.verify)
          : null,
    ),
  ];

  List<Widget> _verifyStep(BuildContext context, AppLocalizations l10n) => [
    Text(l10n.syncRecoveryVerifyIntro, style: LifeType.body(context)),
    const SizedBox(height: 16),
    RecoveryCodeField(
      key: const Key('syncRecoveryVerifyField'),
      controller: _input,
      label: l10n.syncRecoveryInputLabel,
      enabled: !_busy,
      errorText: _errorText(l10n),
      onChanged: (_) => setState(() {
        // Metin değişince eski doğrulama geçersizdir; düğme yeniden kapanır.
        _verified = false;
        _error = null;
        _enableFailed = false;
      }),
    ),
    const SizedBox(height: 12),
    if (_verified)
      RecoveryNotice(
        key: const Key('syncRecoveryVerified'),
        text: l10n.syncRecoveryVerifiedNote,
        tone: RecoveryNoticeTone.success,
        live: true,
      ),
    if (_enableFailed)
      RecoveryNotice(
        text: l10n.syncRecoveryErrorUnavailable,
        tone: RecoveryNoticeTone.danger,
        live: true,
      ),
    const SizedBox(height: 12),
    GlassButton(
      key: const Key('syncRecoveryCheck'),
      label: l10n.syncRecoveryVerifyAction,
      expand: true,
      loading: _busy && !_verified,
      onPressed: _busy || _input.text.trim().isEmpty ? null : _check,
    ),
    const SizedBox(height: 12),
    GlassButton(
      key: const Key('syncRecoveryEnable'),
      label: l10n.syncRecoveryEnableAction,
      variant: GlassButtonVariant.primary,
      size: GlassButtonSize.large,
      expand: true,
      // Kapı: kod doğrulanmadan eşitleme düğmesi kapalı kalır.
      onPressed: _verified && !_busy && !_done ? _enable : null,
    ),
  ];
}
