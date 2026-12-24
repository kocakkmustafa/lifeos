import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/export/full_export_actions.dart';
import 'package:lifeos/features/export/records_pdf_labels.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/settings/export-all` · "Tüm verilerimi indir (okunabilir)" (YENİ-59),
/// as a ZIP or (L2-049) as a readable PDF.
///
/// Tek ZIP, sistem paylaşım sayfasıyla. Pro kapısı YOK (K7: kullanıcının kendi
/// verisi ücret duvarına girmez). Dosya şifresizdir; uyarı hep görünür.
/// Dosya geçici dizindedir, paylaşımdan sonra (başarı ya da iptal) ve ekran
/// kapanınca silinir.
class FullExportScreen extends ConsumerStatefulWidget {
  const FullExportScreen({super.key});

  @override
  ConsumerState<FullExportScreen> createState() => _FullExportScreenState();
}

class _FullExportScreenState extends ConsumerState<FullExportScreen> {
  late final FullExportActions _actions;
  bool _working = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    // dispose() içinde `ref` kullanılamaz: sağlayıcı burada alınır.
    _actions = ref.read(fullExportActionsProvider);
  }

  @override
  void dispose() {
    _actions.discard();
    super.dispose();
  }

  Future<void> _run(
    BuildContext buttonContext,
    Future<File> Function() make,
  ) async {
    if (_working) return;
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    setState(() {
      _working = true;
      _failed = false;
    });
    try {
      final file = await make();
      if (!mounted) {
        await _actions.discard();
        return;
      }
      await _actions.shareAndCleanup(file, origin: origin);
      if (!mounted) return;
      setState(() => _working = false);
    } on BackupOperationCancelled {
      // LIFE-248: hesap değişimiyle iptal bir hata değildir; sessiz kalır.
      if (!mounted) return;
      setState(() => _working = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _working = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = LifePalette.of(context);
    return LifeScreenScaffold(
      title: l10n.fullExportRowTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(l10n.fullExportIntro, style: LifeType.body(context)),
          const SizedBox(height: LifeTokens.space4),
          Semantics(
            container: true,
            label: l10n.fullExportWarning,
            excludeSemantics: true,
            child: LifeCard(
              key: const ValueKey('full-export-warning'),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: palette.inkSecondary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.fullExportWarning,
                      style: LifeType.body(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: LifeTokens.space4),
          if (_working) ...[
            LinearProgressIndicator(semanticsLabel: l10n.fullExportWorking),
            const SizedBox(height: 8),
            Text(
              l10n.fullExportWorking,
              style: TextStyle(color: palette.inkTertiary),
            ),
          ] else ...[
            if (_failed) ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  l10n.fullExportError,
                  key: const ValueKey('full-export-error'),
                  style: TextStyle(color: palette.inkSecondary),
                ),
              ),
              const SizedBox(height: 12),
            ],
            Builder(
              builder: (buttonContext) => FilledButton.icon(
                key: const ValueKey('full-export-button'),
                onPressed: () => _run(
                  buttonContext,
                  () => _actions.create(readme: l10n.fullExportReadme),
                ),
                icon: const Icon(Icons.ios_share),
                label: Text(l10n.fullExportButton),
              ),
            ),
            // L2-049: the same records as a readable PDF, free as well.
            const SizedBox(height: LifeTokens.space4),
            Text(l10n.recordsPdfHint, style: LifeType.body(context)),
            const SizedBox(height: 8),
            Builder(
              builder: (buttonContext) => OutlinedButton.icon(
                key: const ValueKey('records-pdf-button'),
                onPressed: () => _run(
                  buttonContext,
                  () => _actions.createPdf(
                    labels: recordsPdfLabelsOf(Localizations.localeOf(context)),
                  ),
                ),
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: Text(l10n.recordsPdfButton),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
