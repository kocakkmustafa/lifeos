import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/integrations/flutter_gemma_local_ai_service.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/brain/presentation/ai_report_sheet.dart';
import 'package:lifeos/features/brain/presentation/cycle_tracking.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Beynin aktif cihaz-içi AI modelinin durumu (FutureProvider).
///
/// [LocalAiService.isAvailable] + [LocalAiService.activeModel] tek atışta
/// okunur; ekran bunu `.when` ile gösterir. Gemma/indirme yokken stub
/// `AiModelInfo.none` + `false` döner → "henüz indirilmedi" dalı çizilir.
final brainModelStatusProvider =
    FutureProvider<({bool available, AiModelInfo model})>((ref) async {
      final ai = ref.watch(localAiServiceProvider);
      final available = await ai.isAvailable();
      final model = await ai.activeModel();
      return (available: available, model: model);
    });

/// Beyne kaç bilgi hücresi işlendiğini sayar. Ekran kapandıktan sonra
/// önbelleği bırakır: kurulum/yakalama/silme repository kimliğini değiştirmez.
final brainCellCountProvider = FutureProvider.autoDispose<int>(
  (ref) async => ref.watch(brainRepositoryProvider).cellCount(),
);

/// `/brain/settings` — "Beyin Ayarları" (LifeOS v2 beyni).
///
/// Dört bölüm:
///  1. **🔒 Gizlilik** — beynin %100 cihazda + şifreli; hiçbir kişisel veri
///     dışarı çıkmaz vurgusu (en üstte, [AiCard]).
///  2. **🧩 AI model durumu** — [brainModelStatusProvider] ile aktif model /
///     tier / yetenekler; model yoksa "henüz indirilmedi" + indir butonu
///     (gerçek indirmeyi tetikler: isAvailable → ensureReady → indir + yükle).
///  3. **📊 Beyin istatistiği** — [brainCellCountProvider] ile hücre sayısı.
///  4. **🗑 Beyni sıfırla** — onay → atomik store silme + canlı durum yenileme.
///
/// [BrainInsightsScreen]/[ZReportScreen] ile aynı iskelet: [LifePageScaffold] +
/// [LifeTopBar], async durumlar `.when`/`setState` ile; renk/tipo yalnız
/// tokens'tan. Beyin domain/data/integration mantığına DOKUNMAZ — yalnız
/// repo'yu + AI soyutlamasını OKUR (yazma yalnız "sıfırla" akışında).
class BrainSettingsScreen extends ConsumerStatefulWidget {
  const BrainSettingsScreen({super.key});

  @override
  ConsumerState<BrainSettingsScreen> createState() =>
      _BrainSettingsScreenState();
}

class _BrainSettingsScreenState extends ConsumerState<BrainSettingsScreen> {
  bool _resetting = false;
  bool _preparing = false;

  // ── AI beynini indir + yükle ──────────────────────────────────────
  //
  // Model URL'leri YAPILANDIRILDI (GemmaModelSpec, flutter_gemma kataloğu). Bu
  // buton GERÇEK indirmeyi tetikler: isAvailable() → ensureReady() (tek-uçuş
  // guard'lı → aynı anda açık olabilen otomatik indirmeyle çakışmaz) → indir +
  // yükle. İlk model büyük (standard ~2.4GB) olduğundan async + "hazırlanıyor"
  // durumu gösterilir. (Canlı % ilerleme çubuğu ileri polish; şimdilik durum
  // loaded/none olarak güncellenir.)
  Future<void> _downloadModel() async {
    if (_preparing) return;
    final l10n = AppLocalizations.of(context)!;

    // Apple 4.2.3(ii): multi-GB indirme öncesi boyut + hücresel-veri uyarılı
    // açık onay. Onay kalıcı — daha önce verildiyse dialog atlanır.
    if (!FlutterGemmaLocalAiService.hasDownloadConsent()) {
      final ok = await _confirmModelDownload();
      if (ok != true || !mounted) return;
      await FlutterGemmaLocalAiService.grantDownloadConsent();
      if (!mounted) return;
    }

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _preparing = true);
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.brainSettingsDownloadSnack)),
    );

    final ai = ref.read(localAiServiceProvider);
    var ok = false;
    try {
      // ensureReady'yi tetikler (indir + yükle); model/ağ/bellek yoksa servis
      // güvenli false döner, ASLA patlamaz.
      ok = await ai.isAvailable();
    } catch (_) {
      ok = false;
    }

    if (!mounted) return;
    setState(() => _preparing = false);
    ref.invalidate(brainModelStatusProvider);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? l10n.brainSettingsDownloadSuccess
              : l10n.brainSettingsDownloadFailed,
        ),
      ),
    );
  }

  /// 4.2.3(ii) — büyük indirme onayı: boyut (~2.4 GB) + Wi-Fi önerisi.
  Future<bool?> _confirmModelDownload() {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifePalette.of(context).bgPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        ),
        title: Row(
          children: [
            Icon(
              Icons.cloud_download_outlined,
              color: LifePalette.of(context).accent,
              size: 22,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                AppLocalizations.of(ctx)!.brainModelDownloadConfirmTitle,
                style: LifeType.h2(ctx),
              ),
            ),
          ],
        ),
        content: Text(
          AppLocalizations.of(ctx)!.brainModelDownloadConfirmBody,
          style: LifeType.body(ctx).copyWith(fontSize: 14, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              AppLocalizations.of(ctx)!.brainSettingsCancel,
              style: LifeType.body(
                ctx,
              ).copyWith(color: LifePalette.of(context).inkTertiary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LifePalette.of(context).accent,
              foregroundColor: LifePalette.of(context).bgPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppLocalizations.of(ctx)!.brainModelDownloadConfirmCta),
          ),
        ],
      ),
    );
  }

  // ── Beyni sıfırla ─────────────────────────────────────────────────
  Future<void> _resetBrain() async {
    if (_resetting) return;

    // await öncesi messenger'ı yakala (context.mounted güvenliği).
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    final revision = BackupLifecycle.revision;
    setState(() => _resetting = true);
    var erased = false;
    try {
      final confirmed = await _confirmReset();
      if (confirmed != true ||
          !mounted ||
          BackupLifecycle.isWiping ||
          revision != BackupLifecycle.revision) {
        return;
      }
      await BackupLifecycle.run((operation) async {
        await ref.read(brainSessionProvider.notifier).erase();
        operation.checkCurrent();
      });
      erased = true;
    } catch (_) {
      // A failed transaction is not successful erasure. Keep retry available.
    } finally {
      if (mounted) setState(() => _resetting = false);
    }
    if (!mounted ||
        revision != BackupLifecycle.revision ||
        BackupLifecycle.isWiping) {
      return;
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(erased ? l10n.brainSettingsResetDone : l10n.genericError),
      ),
    );
  }

  /// Geri-alınamaz sıfırlama için açık onay dialog'u (hesap-sil deseni).
  Future<bool?> _confirmReset() {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifePalette.of(context).bgPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        ),
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: LifePalette.of(context).danger,
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              AppLocalizations.of(ctx)!.brainSettingsResetButton,
              style: LifeType.h2(ctx),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(ctx)!.brainSettingsResetDialogBody,
              style: LifeType.body(ctx).copyWith(fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(ctx)!.brainSettingsResetIrreversible,
              style: LifeType.caption(
                ctx,
              ).copyWith(fontSize: 12, color: LifePalette.of(context).danger),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              AppLocalizations.of(ctx)!.brainSettingsCancel,
              style: LifeType.body(
                ctx,
              ).copyWith(color: LifePalette.of(context).inkTertiary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LifePalette.of(context).danger,
              foregroundColor: LifePalette.of(context).bgPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(AppLocalizations.of(ctx)!.brainSettingsResetButton),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusAsync = ref.watch(brainModelStatusProvider);
    final countAsync = ref.watch(brainCellCountProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: AppLocalizations.of(context)!.brainSettingsTopBar,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          Text(
            AppLocalizations.of(context)!.brainSettingsTopBar,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 6),
          Text(
            AppLocalizations.of(context)!.brainSettingsSubtitle,
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space6),

          // ── 1. Gizlilik (en üstte) ─────────────────────────────────
          Text(
            AppLocalizations.of(context)!.brainSettingsPrivacySection,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          const _PrivacyCard(),

          const SizedBox(height: LifeTokens.space6),

          // ── 2. AI model durumu ─────────────────────────────────────
          Text(
            AppLocalizations.of(context)!.brainSettingsAiModelSection,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          statusAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => _InfoCard(
              icon: Icons.error_outline,
              message: AppLocalizations.of(
                context,
              )!.brainSettingsModelReadError('$e'),
            ),
            data: (status) => _ModelStatusView(
              available: status.available,
              model: status.model,
            ),
          ),
          const SizedBox(height: LifeTokens.space4),
          SizedBox(
            width: double.infinity,
            child: LifeButton(
              label: _preparing
                  ? AppLocalizations.of(context)!.brainSettingsPreparing
                  : AppLocalizations.of(context)!.brainSettingsDownloadAi,
              icon: Icons.download_outlined,
              onPressed: _preparing ? null : _downloadModel,
            ),
          ),
          if (_preparing) ...[
            const SizedBox(height: LifeTokens.space4),
            const Center(child: CircularProgressIndicator()),
          ],

          const SizedBox(height: LifeTokens.space6),

          // ── 3. Beyin istatistiği ───────────────────────────────────
          // ── Regl / döngü takibi (opt-in, gizli başlar) ─────────────
          Text(
            AppLocalizations.of(context)!.brainSettingsCycleSection,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space2),
          Text(
            AppLocalizations.of(context)!.brainSettingsCycleDesc,
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          SizedBox(
            width: double.infinity,
            child: LifeButton.ghost(
              label: AppLocalizations.of(
                context,
              )!.brainSettingsOpenCycleTracking,
              icon: Icons.favorite_border,
              onPressed: () {
                ref.read(cycleGateOpenController.notifier).state = true;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppLocalizations.of(
                        context,
                      )!.brainSettingsCycleCardOpened,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: LifeTokens.space6),

          Text(
            AppLocalizations.of(context)!.brainSettingsStatsSection,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          countAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => _InfoCard(
              icon: Icons.error_outline,
              message: AppLocalizations.of(
                context,
              )!.brainSettingsCellCountReadError('$e'),
            ),
            data: (count) => _CellCountView(count: count),
          ),

          const SizedBox(height: LifeTokens.space6),

          // ── AI yanıtını bildir (GenAI-safety report — cihaz-içi) ───
          Text(
            AppLocalizations.of(context)!.aiReportTitle,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space2),
          Text(
            AppLocalizations.of(context)!.brainSettingsReportDesc,
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          SizedBox(
            width: double.infinity,
            child: LifeButton.ghost(
              label: AppLocalizations.of(context)!.aiReportTitle,
              icon: Icons.flag_outlined,
              onPressed: () => showAiReportSheet(context),
            ),
          ),
          const SizedBox(height: LifeTokens.space6),

          // ── 4. Beyni sıfırla ───────────────────────────────────────
          Text(
            AppLocalizations.of(context)!.brainSettingsResetSection,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          Text(
            AppLocalizations.of(context)!.brainSettingsResetDesc,
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          SizedBox(
            width: double.infinity,
            child: LifeButton(
              label: _resetting
                  ? AppLocalizations.of(context)!.brainSettingsResetting
                  : AppLocalizations.of(context)!.brainSettingsResetButton,
              icon: Icons.delete_outline,
              style: LifeButtonStyle.ghost,
              onPressed: _resetting ? null : _resetBrain,
            ),
          ),
          if (_resetting) ...[
            const SizedBox(height: LifeTokens.space4),
            const Center(child: CircularProgressIndicator()),
          ],

          // ── Disclaimer dipnotu ─────────────────────────────────────
          const SizedBox(height: LifeTokens.space7),
          Container(
            padding: const EdgeInsets.only(top: 16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: LifePalette.of(context).line),
              ),
            ),
            child: Text(
              // Denetim düzeltmesi: bu cümle de KOŞULSUZ "şifreli" diyordu —
              // düşüş kipinde kullanıcı uyarı kartıyla bu cümleyi AYNI
              // ekranda yan yana görüyordu.
              ref.watch(brainStorageModeProvider) ==
                      BrainStorageMode.inMemoryFallback
                  ? AppLocalizations.of(context)!.brainSettingsDisclaimerPlain
                  : AppLocalizations.of(context)!.brainSettingsDisclaimer,
              style: LifeType.caption(context).copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gizlilik kartı — beynin tamamen cihazda + şifreli olduğunu anlatır.
///
/// v2 L-027 — KOŞULLU: "şifreli (sqlite3mc)" iddiası yalnız depolama gerçekten
/// [BrainStorageMode.encrypted] iken kurulur. Şifreli açılış başarısız olup
/// bellek-içi yedeğe düşüldüğünde kart uyarı kipine geçer ve o oturumda
/// yazılanların KALICI OLMADIĞINI söyler (eskiden kart koşulsuz "şifreli"
/// diyordu — kullanıcı veri kaybını hiç öğrenemiyordu).
class _PrivacyCard extends ConsumerWidget {
  const _PrivacyCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final degraded =
        ref.watch(brainStorageModeProvider) ==
        BrainStorageMode.inMemoryFallback;

    final accent = degraded
        ? LifePalette.of(context).warning
        : LifePalette.of(context).accent;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: degraded
            ? LifePalette.of(context).bgInset
            : LifePalette.of(context).accentSoft,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: accent),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            degraded ? Icons.lock_open_outlined : Icons.lock_outline,
            size: 18,
            color: accent,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              degraded
                  ? l10n.brainStorageFallbackWarning
                  : l10n.brainSettingsPrivacyCard,
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifePalette.of(context).inkPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Aktif AI model durumunun görsel özeti.
///
/// Model indirilmiş + yüklüyse: tier + indir/yükle durumu + yetenek rozetleri.
/// Yoksa (tier none / indirilmemiş): "AI beyni henüz indirilmedi" bilgi kartı.
class _ModelStatusView extends StatelessWidget {
  const _ModelStatusView({required this.available, required this.model});

  final bool available;
  final AiModelInfo model;

  @override
  Widget build(BuildContext context) {
    // Hazır değil / model yok → nazik "henüz indirilmedi" durumu.
    if (!available || model.tier == AiTier.none || !model.downloaded) {
      return _InfoCard(
        icon: Icons.cloud_download_outlined,
        message: AppLocalizations.of(context)!.brainSettingsModelNotDownloaded,
      );
    }

    // Model var → durum satırları + yetenekler.
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MetricRow(label: l10n.brainSettingsModelLabel, value: model.modelId),
        MetricRow(
          label: l10n.brainSettingsTierLabel,
          value: _tierLabel(context, model.tier),
        ),
        MetricRow(
          label: l10n.brainSettingsStatusLabel,
          value: model.loaded
              ? l10n.brainSettingsStatusLoaded
              : (model.downloaded
                    ? l10n.brainSettingsStatusDownloaded
                    : l10n.brainSettingsStatusNotDownloaded),
        ),
        if (model.capabilities.isNotEmpty) ...[
          const SizedBox(height: LifeTokens.space3),
          Text(
            l10n.brainSettingsCapabilitiesLabel,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space2),
          Wrap(
            spacing: LifeTokens.space2,
            runSpacing: LifeTokens.space2,
            children: [
              for (final cap in model.capabilities)
                ChipAtom(label: _capabilityLabel(context, cap)),
            ],
          ),
        ],
      ],
    );
  }

  static String _tierLabel(BuildContext context, AiTier tier) {
    final l10n = AppLocalizations.of(context)!;
    return switch (tier) {
      AiTier.basic => l10n.brainTierBasic,
      AiTier.standard => l10n.brainTierStandard,
      AiTier.full => l10n.brainTierFull,
      AiTier.none => l10n.brainTierNone,
    };
  }

  static String _capabilityLabel(BuildContext context, AiCapability cap) {
    final l10n = AppLocalizations.of(context)!;
    return switch (cap) {
      AiCapability.generate => l10n.brainCapabilityGenerate,
      AiCapability.embed => l10n.brainCapabilityEmbed,
      AiCapability.functionCall => l10n.brainCapabilityFunctionCall,
      AiCapability.transcribe => l10n.brainCapabilityTranscribe,
      AiCapability.vision => l10n.brainCapabilityVision,
    };
  }
}

/// Beyne işlenen hücre sayısının insan-okur özeti.
class _CellCountView extends StatelessWidget {
  const _CellCountView({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count == 0) {
      return _InfoCard(
        icon: Icons.psychology_outlined,
        message: AppLocalizations.of(context)!.brainSettingsCellCountEmpty,
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.psychology_outlined,
            size: 18,
            color: LifePalette.of(context).accent,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.brainSettingsCellCount(count),
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifePalette.of(context).inkPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bilgilendirici kart (model yok / boş beyin / hata) — bgInset, tertiary ikon.
/// [ZReportScreen]'deki _InfoCard ile aynı dil.
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: LifePalette.of(context).inkTertiary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifePalette.of(context).inkSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
