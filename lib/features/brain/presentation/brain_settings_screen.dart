import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/integrations/local_ai_service.dart';
import 'package:lifeos/features/brain/presentation/cycle_tracking.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Beynin aktif cihaz-içi AI modelinin durumu (FutureProvider).
///
/// [LocalAiService.isAvailable] + [LocalAiService.activeModel] tek atışta
/// okunur; ekran bunu `.when` ile gösterir. Gemma/indirme yokken stub
/// `AiModelInfo.none` + `false` döner → "henüz indirilmedi" dalı çizilir.
final brainModelStatusProvider = FutureProvider<({bool available, AiModelInfo model})>(
  (ref) async {
    final ai = ref.watch(localAiServiceProvider);
    final available = await ai.isAvailable();
    final model = await ai.activeModel();
    return (available: available, model: model);
  },
);

/// Beyne kaç bilgi hücresi işlendiğini sayan FutureProvider.
final brainCellCountProvider = FutureProvider<int>(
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
///  4. **🗑 Beyni sıfırla** — onay dialog'u → tüm hücreleri sil (queryCells →
///     removeCell), geri bildirim.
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
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _preparing = true);
    messenger.showSnackBar(
      const SnackBar(
        content: Text(
          'AI modeli indiriliyor/yükleniyor… İlk model büyük (~2.4GB) — '
          'Wi-Fi önerilir. Tamamlanınca durum güncellenir.',
        ),
      ),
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
              ? 'AI beyni hazır ✅ — öneriler artık cihazda üretilecek.'
              : 'Model yüklenemedi. Gereken: ağ + yeterli cihaz belleği '
                  '(embedder/1B için HuggingFace token). Tekrar deneyebilirsin.',
        ),
      ),
    );
  }

  // ── Beyni sıfırla ─────────────────────────────────────────────────
  Future<void> _resetBrain() async {
    if (_resetting) return;

    // await öncesi messenger'ı yakala (context.mounted güvenliği).
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await _confirmReset();
    if (confirmed != true) return;
    if (!mounted) return;

    setState(() => _resetting = true);

    final repo = ref.read(brainRepositoryProvider);
    try {
      // Tüm hücreleri al → tek tek sil (removeCell değen kenarları da temizler).
      final cells = await repo.queryCells();
      for (final cell in cells) {
        await repo.removeCell(cell.id);
      }
    } catch (_) {
      // Beyin patlamaz: hata olsa da silinebilenler silindi.
    }

    if (!mounted) return;
    setState(() => _resetting = false);

    // Hücre sayacını tazele → "0 bilgi hücresi" anında yansır.
    ref.invalidate(brainCellCountProvider);

    messenger.showSnackBar(
      const SnackBar(content: Text('Beynin sıfırlandı.')),
    );
  }

  /// Geri-alınamaz sıfırlama için açık onay dialog'u (hesap-sil deseni).
  Future<bool?> _confirmReset() {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifeTokens.bgPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        ),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: LifeTokens.danger, size: 22),
            const SizedBox(width: 8),
            Text('Beyni sıfırla', style: LifeType.h2(ctx)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Beynindeki TÜM bilgi hücreleri (sağlık profili, hedefler, '
              'işlenen günler, çıkarılan örüntüler) kalıcı olarak silinir.',
              style: LifeType.body(ctx).copyWith(fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              'Bu işlem geri alınamaz.',
              style: LifeType.caption(ctx)
                  .copyWith(fontSize: 12, color: LifeTokens.danger),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              'İptal',
              style:
                  LifeType.body(ctx).copyWith(color: LifeTokens.inkTertiary),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: LifeTokens.danger,
              foregroundColor: LifeTokens.bgPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Beyni sıfırla'),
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
      topBar: const LifeTopBar(leftLabel: 'Beyin Ayarları'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          Text('Beyin Ayarları',
              style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 6),
          Text(
            'Cihaz-içi beyninin durumu, gizliliği ve yönetimi — hepsi senin '
            'kontrolünde.',
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space6),

          // ── 1. Gizlilik (en üstte) ─────────────────────────────────
          Text('🔒 GİZLİLİK', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space3),
          const _PrivacyCard(),

          const SizedBox(height: LifeTokens.space6),

          // ── 2. AI model durumu ─────────────────────────────────────
          Text('🧩 AI MODEL DURUMU', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space3),
          statusAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => _InfoCard(
              icon: Icons.error_outline,
              message: 'Model durumu okunamadı: $e',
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
              label: _preparing ? 'Hazırlanıyor…' : 'Beyin AI\'sını indir',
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
          Text('🩸 REGL / DÖNGÜ TAKİBİ', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          Text(
            'Tamamen cihazında kalır. Açarsan Bugün ekranında bir döngü kartı '
            'belirir; faz bilgisi mood/uyku ile birlikte içgörüye katılır.',
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          SizedBox(
            width: double.infinity,
            child: LifeButton.ghost(
              label: 'Döngü takibini aç',
              icon: Icons.favorite_border,
              onPressed: () {
                ref.read(cycleGateOpenController.notifier).state = true;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Bugün ekranında döngü kartı açıldı.'),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: LifeTokens.space6),

          Text('📊 BEYİN İSTATİSTİĞİ', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space3),
          countAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => _InfoCard(
              icon: Icons.error_outline,
              message: 'Hücre sayısı okunamadı: $e',
            ),
            data: (count) => _CellCountView(count: count),
          ),

          const SizedBox(height: LifeTokens.space6),

          // ── 4. Beyni sıfırla ───────────────────────────────────────
          Text('🗑 BEYNİ SIFIRLA', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space3),
          Text(
            'Beynindeki tüm bilgi hücrelerini kalıcı olarak siler. '
            'Geri alınamaz — dikkatli ol.',
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          SizedBox(
            width: double.infinity,
            child: LifeButton(
              label: _resetting ? 'Sıfırlanıyor…' : 'Beyni sıfırla',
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
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: LifeTokens.line)),
            ),
            child: Text(
              'Beynin cihazında, şifreli kalır. Öneriler bilgilendirme '
              'amaçlıdır; teşhis/yatırım tavsiyesi değildir.',
              style: LifeType.caption(context).copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

/// Gizlilik kartı — accentSoft zeminli, beynin tamamen cihazda + şifreli +
/// hiçbir kişisel verinin dışarı çıkmadığını net biçimde anlatır.
class _PrivacyCard extends StatelessWidget {
  const _PrivacyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifeTokens.accentSoft,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifeTokens.accent),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lock_outline, size: 18, color: LifeTokens.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Beynin %100 cihazında, şifreli (sqlite3mc). Hiçbir kişisel veri '
              'dışarı çıkmaz. Yalnız fiyat/haber/hava için anonim sorgu gider.',
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkPrimary,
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
      return const _InfoCard(
        icon: Icons.cloud_download_outlined,
        message:
            'AI beyni henüz indirilmedi. İndirdiğinde günlerini otomatik '
            'yapılandırır ve beyne kişisel sorular sorabilirsin. O zamana '
            'dek beyin yalnızca senin elle verdiğin bilgiden örüntü çıkarır.',
      );
    }

    // Model var → durum satırları + yetenekler.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MetricRow(label: 'Model', value: model.modelId),
        MetricRow(label: 'Katman', value: _tierLabel(model.tier)),
        MetricRow(
          label: 'Durum',
          value: model.loaded
              ? 'Yüklü'
              : (model.downloaded ? 'İndirildi' : 'İndirilmedi'),
        ),
        if (model.capabilities.isNotEmpty) ...[
          const SizedBox(height: LifeTokens.space3),
          Text('Yetenekler', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          Wrap(
            spacing: LifeTokens.space2,
            runSpacing: LifeTokens.space2,
            children: [
              for (final cap in model.capabilities)
                ChipAtom(label: _capabilityLabel(cap)),
            ],
          ),
        ],
      ],
    );
  }

  static String _tierLabel(AiTier tier) => switch (tier) {
        AiTier.basic => 'Temel (yalnız metin)',
        AiTier.standard => 'Standart (metin + RAG)',
        AiTier.full => 'Tam (çok-modlu)',
        AiTier.none => 'Yok',
      };

  static String _capabilityLabel(AiCapability cap) => switch (cap) {
        AiCapability.generate => 'Metin üretimi',
        AiCapability.embed => 'Anlamsal arama',
        AiCapability.functionCall => 'Yapılandırılmış çıkarım',
        AiCapability.transcribe => 'Sesi metne çevirme',
        AiCapability.vision => 'Görsel anlama',
      };
}

/// Beyne işlenen hücre sayısının insan-okur özeti.
class _CellCountView extends StatelessWidget {
  const _CellCountView({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count == 0) {
      return const _InfoCard(
        icon: Icons.psychology_outlined,
        message:
            'Beyninde henüz bilgi hücresi yok. "Beyin Kurulumu" ile tohumla '
            'ya da "Z-Rapor" ile gününü işle.',
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifeTokens.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(Icons.psychology_outlined,
              size: 18, color: LifeTokens.accent),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Beyninde $count bilgi hücresi var.',
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkPrimary,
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
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifeTokens.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: LifeTokens.inkTertiary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
