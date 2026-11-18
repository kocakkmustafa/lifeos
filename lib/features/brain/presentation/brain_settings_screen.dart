import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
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

          Text(
            AppLocalizations.of(context)!.aiGatewayTitle,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          // Status follows the live gateway probe (server policy + provider
          // key), not a hard-coded "unavailable" sentence.
          _InfoCard(
            icon: Icons.cloud_outlined,
            message:
                '${AppLocalizations.of(context)!.aiGatewayDescription} '
                '${watchAiAvailable(ref) ? AppLocalizations.of(context)!.aiGatewayStatusAvailable : AppLocalizations.of(context)!.aiGatewayStatusUnavailable}',
          ),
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
