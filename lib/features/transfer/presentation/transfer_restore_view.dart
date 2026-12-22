import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/features/transfer/presentation/transfer_widgets.dart';
import 'package:lifeos/features/transfer/transfer_actions.dart';
import 'package:lifeos/features/transfer/transfer_problem.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Yeni telefonda: taşıma dosyasını seç + kodu gir + taşı. Bir [Navigator]
/// gerektirmez (kurtarma ekranında olduğu gibi yönlendiricinin dışında da
/// çalışır): onay iç adımdır, pencere değil.
///
/// Başarıdan sonra çalışan uygulamanın bağlantıları KAPALIDIR; görünüm
/// "kapatıp yeniden açın" yüzeyine geçer ve başka işlem sunmaz.
class TransferRestoreView extends ConsumerStatefulWidget {
  const TransferRestoreView({super.key, this.onBack});

  /// Verilirse (kurtarma ekranında gömülüyken) geri dönüş düğmesi çıkar.
  final VoidCallback? onBack;

  @override
  ConsumerState<TransferRestoreView> createState() =>
      _TransferRestoreViewState();
}

enum _RestorePhase { form, working, done }

class _TransferRestoreViewState extends ConsumerState<TransferRestoreView> {
  final _code = TextEditingController();
  File? _file;
  _RestorePhase _phase = _RestorePhase.form;
  TransferRestoreProblem? _problem;
  bool _setAside = false;

  @override
  void dispose() {
    // Süren taşıma dosyayı hâlâ okur; o zaman [_start] bitince siler.
    if (_phase != _RestorePhase.working) _discard(_file);
    _code.dispose();
    super.dispose();
  }

  /// Seçicinin geçici kopyasını siler; kullanıcının kendi dosyası kalır.
  void _discard(File? file) =>
      unawaited(AppTempFiles.deleteAfterUse(file?.path));

  Future<void> _pick() async {
    try {
      final file = await ref.read(transferActionsProvider).pickPackageFile();
      if (file == null) return;
      final previous = _file;
      if (!mounted || _phase != _RestorePhase.form) {
        // Süren taşımanın okuduğu dosya ise ona [_start] bakar.
        if (_phase != _RestorePhase.working || file.path != previous?.path) {
          _discard(file);
        }
        return;
      }
      setState(() {
        _file = file;
        _problem = null;
      });
      if (previous?.path != file.path) _discard(previous);
    } catch (_) {
      if (mounted) setState(() => _problem = TransferRestoreProblem.other);
    }
  }

  Future<void> _start() async {
    final file = _file;
    if (file == null) return;
    setState(() {
      _phase = _RestorePhase.working;
      _problem = null;
    });
    try {
      final result = await ref
          .read(transferActionsProvider)
          .restore(file, _code.text);
      if (!mounted) return;
      if (result == null) {
        setState(() {
          _phase = _RestorePhase.form;
          _problem = TransferRestoreProblem.codeFormat;
        });
        return;
      }
      setState(() {
        _setAside = result.setAside.isNotEmpty;
        _phase = _RestorePhase.done;
      });
      _discard(file);
    } catch (error) {
      var problem = TransferRestoreProblem.from(error);
      if (problem == TransferRestoreProblem.other) {
        // Bilinmeyen hata: işaret kalmışsa bağlantılar kapalı/yarım olabilir;
        // form açılmaz, kullanıcı uygulamayı yeniden açmaya yönlendirilir.
        try {
          if (await ref.read(transferActionsProvider).hasPendingResume()) {
            problem = TransferRestoreProblem.resumePending;
          }
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() {
        _phase = _RestorePhase.form;
        _problem = problem;
      });
      // Yeniden açılış hazırlık klasöründen sürer; bu kopya artık okunmaz.
      if (problem.needsRestart) _discard(file);
    } finally {
      if (!mounted) _discard(file);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Çalışırken ve bittikten sonra geri yok: uygulamanın bağlantıları bu
    // sürede kapalıdır / eski veriye aittir.
    final locked =
        _phase != _RestorePhase.form || (_problem?.needsRestart ?? false);
    if (_phase == _RestorePhase.done) {
      return PopScope(
        canPop: false,
        child: SafeArea(child: TransferDoneView(asideNote: _setAside)),
      );
    }
    final l10n = AppLocalizations.of(context)!;
    final palette = LifePalette.of(context);
    final working = _phase == _RestorePhase.working;
    final restartOnly = _problem?.needsRestart ?? false;
    return PopScope(
      canPop: !locked,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.xferRestoreIntro, style: const TextStyle(height: 1.45)),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            key: const ValueKey('transfer-pick'),
            onPressed: working ? null : _pick,
            icon: const Icon(Icons.insert_drive_file_outlined),
            label: Text(l10n.xferRestorePickFile),
          ),
          if (_file != null) ...[
            const SizedBox(height: 6),
            Text(
              l10n.xferRestoreFileChosen(p.basename(_file!.path)),
              key: const ValueKey('transfer-file-name'),
              style: TextStyle(color: palette.inkSecondary),
            ),
          ],
          const SizedBox(height: 14),
          TextField(
            key: const ValueKey('transfer-code-input'),
            controller: _code,
            enabled: !working,
            autocorrect: false,
            enableSuggestions: false,
            textCapitalization: TextCapitalization.characters,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: l10n.xferRestoreCodeLabel),
          ),
          const SizedBox(height: 14),
          if (_problem != null) ...[
            TransferMessageBox(
              message: _problem!.message(l10n),
              offersSupport: _problem!.offersSupport,
            ),
            const SizedBox(height: 12),
          ],
          if (working) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Text(
              l10n.xferRestoreWorking,
              style: TextStyle(color: palette.inkTertiary),
            ),
          ] else if (!restartOnly)
            FilledButton(
              key: const ValueKey('transfer-restore-start'),
              onPressed: _file == null ? null : _start,
              child: Text(l10n.xferRestoreStart),
            ),
          if (widget.onBack != null && !working) ...[
            const SizedBox(height: 8),
            TextButton(
              key: const ValueKey('transfer-back'),
              onPressed: widget.onBack,
              child: Text(l10n.sysRecoveryCancel),
            ),
          ],
        ],
      ),
    );
  }
}

/// Yönlendirici içindeki tam ekran: Ayarlar dışından (ilk açılış) açılır.
class TransferRestoreScreen extends StatelessWidget {
  const TransferRestoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.xferNewPhoneEntry)),
      body: const TransferRestoreView(),
    );
  }
}
