import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart';
import 'package:lifeos/features/transfer/presentation/legacy_backup_card.dart';
import 'package:lifeos/features/transfer/presentation/transfer_widgets.dart';
import 'package:lifeos/features/transfer/transfer_actions.dart';
import 'package:lifeos/features/transfer/transfer_problem.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Ayarlar → "Telefon değiştiriyorum" (eski telefonda). Şifreli taşıma
/// dosyasını ve kodunu üretir; dosya yalnız kullanıcı paylaşınca telefondan
/// çıkar. Uygulama klasörüne düz dosya yazılmaz.
class TransferExportScreen extends ConsumerStatefulWidget {
  const TransferExportScreen({super.key});

  @override
  ConsumerState<TransferExportScreen> createState() =>
      _TransferExportScreenState();
}

enum _Phase { idle, working, ready, failed }

class _TransferExportScreenState extends ConsumerState<TransferExportScreen> {
  late final TransferActions _actions = ref.read(transferActionsProvider);
  // Ekrandan çıkılsa bile dil/görünüm tercihlerini yeniden yükleyebilmek için
  // kapsayıcı baştan tutulur (`ref` ekran kapanınca kullanılamaz).
  late final ProviderContainer _container = ProviderScope.containerOf(
    context,
    listen: false,
  );
  _Phase _phase = _Phase.idle;
  TransferPackage? _package;
  TransferExportProblem? _problem;

  @override
  void dispose() {
    // Paylaşım için yazılmış geçici dosya ekrandan çıkınca silinir.
    if (_package != null) _actions.discardOutput();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() {
      _phase = _Phase.working;
      _problem = null;
    });
    try {
      final package = await _createAndRehydrate();
      if (!mounted) {
        await _actions.discardOutput();
        return;
      }
      setState(() {
        _package = package;
        _phase = _Phase.ready;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _problem = TransferExportProblem.from(error);
        _phase = _Phase.failed;
      });
    }
  }

  /// Paket yazılırken özel veri kaynakları kapanıp açılır ve önbellekler
  /// geçersiz kılınır (dil/görünüm tercihleri "yüklenmedi"ye döner). Başarıda
  /// da hatada da tercihler depodan yeniden okunur.
  Future<TransferPackage> _createAndRehydrate() async {
    try {
      return await _actions.createPackage();
    } finally {
      _rehydratePreferences();
    }
  }

  void _rehydratePreferences() {
    try {
      _container.read(localePreferencesProvider.notifier).hydrateFromStorage();
      _container
          .read(appearancePreferencesProvider.notifier)
          .hydrateFromStorage();
    } catch (_) {
      // Okunamazsa bir sonraki açılış (BootScreen) yeniden yükler.
    }
  }

  Future<void> _share(BuildContext buttonContext) async {
    final package = _package;
    if (package == null) return;
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    try {
      await _actions.share(package.file, origin: origin);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _problem = TransferExportProblem.other;
        _phase = _Phase.failed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = LifePalette.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.xferFeatureName)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const LegacyBackupCard(),
          Text(l10n.xferExportIntro, style: const TextStyle(height: 1.45)),
          const SizedBox(height: 16),
          if (_phase == _Phase.working) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 8),
            Text(
              l10n.xferExportWorking,
              style: TextStyle(color: palette.inkTertiary),
            ),
          ] else if (_phase == _Phase.ready && _package != null) ...[
            Text(
              l10n.xferExportCodeTitle,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.bgInset,
                borderRadius: BorderRadius.circular(12),
              ),
              child: SelectableText(
                _package!.code,
                key: const ValueKey('transfer-code'),
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.xferExportCodeNote,
              style: TextStyle(color: palette.inkSecondary, height: 1.45),
            ),
            const SizedBox(height: 14),
            Builder(
              builder: (buttonContext) => FilledButton.icon(
                key: const ValueKey('transfer-share'),
                onPressed: () => _share(buttonContext),
                icon: const Icon(Icons.ios_share),
                label: Text(l10n.xferExportShare),
              ),
            ),
          ] else ...[
            if (_problem != null) ...[
              TransferMessageBox(
                message: _problem!.message(l10n),
                offersSupport: _problem!.offersSupport,
              ),
              const SizedBox(height: 12),
            ],
            FilledButton(
              key: const ValueKey('transfer-create'),
              onPressed: _create,
              child: Text(l10n.xferExportCreate),
            ),
          ],
        ],
      ),
    );
  }
}
