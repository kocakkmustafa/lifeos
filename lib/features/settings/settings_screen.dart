import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/services/theme_mode_provider.dart';
import 'package:lifeos/features/today/widgets/life_main_tabs.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/settings` — Claude Design V2.
///
/// Flat list of settings sections. Three-tier ink, hairline dividers,
/// no cards, no glassmorphism. Every row is a tap-target to a
/// dedicated screen.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return LifePageScaffold(
      topBar: const LifeTopBar(
        leftLabel: 'Ayarlar',
        sync: SyncStatus.synced,
      ),
      bottomBar: const LifeMainTabs(activeId: 'me'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text('Ben.', style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 10),

          // ── Görünüm ──────────────────────────────────────
          Text('GÖRÜNÜM', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _ThemeSegment(
            mode: themeMode,
            onChanged: (m) =>
                ref.read(themeModeProvider.notifier).setThemeMode(m),
          ),

          // ── Profil ───────────────────────────────────────
          const SizedBox(height: LifeTokens.space5),
          Text('PROFİL', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _Row(
            title: 'Kimliğin',
            sub: 'Biyometriler, hedef, sleep window',
            onTap: () => context.push('/settings/profile'),
          ),
          _Row(
            title: 'Mentor Persona',
            sub: 'AI koçluk tonunu seç',
            onTap: () => context.push('/settings/mentor-persona'),
          ),
          _Row(
            title: 'AI Hafıza',
            sub: 'AI\'ın senin hakkında hatırladığı gerçekler',
            onTap: () => context.push('/settings/ai-memory'),
          ),
          _Row(
            title: 'Rutinlerim',
            sub: 'Aktif rutinleri gör, tamamla, düzenle',
            onTap: () => context.push('/routines'),
          ),
          _Row(
            title: 'İçgörüler',
            sub: 'Tutarlılık, en istikrarlı rutin, modül dağılımı',
            onTap: () => context.push('/routines/insights'),
          ),
          _Row(
            title: 'Beyin Kurulumu',
            sub: 'Sağlık profili + şu-anki/hayalimdeki ben + hedeflerle beyni tohumla',
            onTap: () => context.push('/brain/setup'),
          ),
          _Row(
            title: 'Beyin İçgörüleri',
            sub: 'Alanlar-arası örüntüler + beyne kişisel soru sor',
            onTap: () => context.push('/brain/insights'),
          ),
          _Row(
            title: 'Z-Rapor (Günlük)',
            sub: 'Akşam sesli/yazılı raporla günü beyne işle',
            onTap: () => context.push('/brain/z-report'),
          ),
          _Row(
            title: 'Beyin Ayarları',
            sub: 'Model durumu + indirme + gizlilik + beyni sıfırla',
            onTap: () => context.push('/brain/settings'),
          ),
          _Row(
            title: 'Programlar',
            sub: 'Çok günlük programlar — 21 gün sabah reset, vb.',
            onTap: () => context.push('/programs'),
          ),
          _Row(
            title: 'Hane',
            sub: 'Aile / eşle veri paylaşımı',
            onTap: () => context.push('/settings/household'),
          ),

          // ── Finans ───────────────────────────────────────
          const SizedBox(height: LifeTokens.space5),
          Text('FİNANS', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _Row(
            title: 'Otomatik kategori kuralları',
            sub: 'Merchant → kategori atama',
            onTap: () => context.push('/settings/finance-rules'),
          ),
          _Row(
            title: 'Abonelikler',
            sub: 'Aktif + kullanılmayan abonelik takibi',
            onTap: () => context.push('/finance/subscriptions'),
          ),

          // ── Hesap ────────────────────────────────────────
          const SizedBox(height: LifeTokens.space5),
          Text('HESAP', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _Row(
            title: 'Giriş yap / Kayıt ol',
            sub: 'Bulut senkronizasyonu için',
            onTap: () => context.push('/auth'),
            isLast: false,
          ),
          _Row(
            title: 'Planlar / Yükselt',
            sub: 'Free / Orta / Tam — 1 ay ücretsiz deneme',
            onTap: () => context.push('/paywall'),
          ),

          // ── Veri ─────────────────────────────────────────
          const SizedBox(height: LifeTokens.space5),
          Text('VERİ', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _Row(
            title: 'Kategoriler',
            sub: 'Aktif + arşivli takip kategorileri',
            onTap: () => context.push('/categories'),
          ),
          _Row(
            title: 'Şablon kütüphanesi',
            sub: '60+ hazır plan · antrenman, beslenme, finans, alışkanlık',
            onTap: () => context.push('/templates/library'),
          ),
          _Row(
            title: 'Şimdi senkronize et',
            sub: 'Bulutla manuel sync',
            onTap: () async {
              await SyncService.syncNow();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content: Text('Senkronizasyon başlatıldı.')),
                );
              }
            },
          ),
          _Row(
            title: 'Dışa aktar',
            sub: 'JSON / CSV indirme',
            onTap: () => context.push('/settings/export'),
          ),
          _Row(
            title: 'Yedek',
            sub: 'iCloud / Google Drive',
            onTap: () => context.push('/settings/backup'),
          ),
          _Row(
            title: 'Arşiv',
            sub: 'Tüm aylık raporlar',
            onTap: () => context.push('/settings/archive-center'),
          ),

          // ── Geliştirici / Tanılama ───────────────────────
          const SizedBox(height: LifeTokens.space5),
          Text('TANILAMA', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _Row(
            title: 'Tanılama',
            sub: 'App health logs, crash reports',
            onTap: () => context.push('/settings/diagnostics'),
          ),
          _Row(
            title: 'Sağlık logları',
            sub: 'Detaylı app health journal',
            onTap: () => context.push('/settings/health-logs'),
          ),
          _Row(
            title: 'Gizlilik',
            sub: 'KVKK & Sentry opt-out',
            onTap: () => context.push('/settings/privacy'),
          ),
          _Row(
            title: 'Gizlilik politikası',
            sub: 'Veri kullanımı, KVKK, GDPR',
            onTap: () => context.push('/legal/privacy'),
          ),
          _Row(
            title: 'Kullanım koşulları',
            sub: 'Hizmet şartları, abonelik kuralları',
            onTap: () => context.push('/legal/terms'),
          ),

          // ── Hesap işlemleri ──────────────────────────────
          const SizedBox(height: LifeTokens.space5),
          Text('HESAP İŞLEMLERİ', style: LifeType.sectionLabel(context)),
          const SizedBox(height: LifeTokens.space2),
          _Row(
            title: 'Hesabımı kalıcı olarak sil',
            sub: 'Tüm verilerin silinir. Geri alınamaz.',
            onTap: () => _showDeleteAccountDialog(context, ref),
            isLast: true,
          ),

          const SizedBox(height: LifeTokens.space5),
          Container(
            padding: const EdgeInsets.only(top: 18),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: LifeTokens.line)),
            ),
            child: Text(
              'LifeOS v1.5.0 · Offline-first kişisel yaşam işletim sistemi.',
              style: LifeType.caption(context).copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showDeleteAccountDialog(
      BuildContext context, WidgetRef ref) async {
    final confirmCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifeTokens.bgPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: LifeTokens.danger, size: 22),
            const SizedBox(width: 8),
            Text('Hesabı sil', style: LifeType.h2(ctx)),
          ],
        ),
        content: StatefulBuilder(
          builder: (ctx, setState) {
            final canDelete =
                confirmCtrl.text.trim().toUpperCase() == 'SİL';
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hesabını silersen şunlar olur:',
                  style: LifeType.body(ctx).copyWith(fontSize: 14),
                ),
                const SizedBox(height: 8),
                Text('• Tüm verilerin (alışkanlık, hedef, log) silinir.',
                    style: LifeType.caption(ctx).copyWith(fontSize: 12)),
                Text(
                    '• Aktif aboneliğin VARSA App Store/Play\'den ayrıca iptal etmen gerekir.',
                    style: LifeType.caption(ctx).copyWith(fontSize: 12)),
                Text('• Bu işlem geri alınamaz.',
                    style: LifeType.caption(ctx).copyWith(
                        fontSize: 12, color: LifeTokens.danger)),
                const SizedBox(height: 14),
                Text('Onaylamak için aşağıya "SİL" yaz:',
                    style: LifeType.caption(ctx).copyWith(fontSize: 12)),
                const SizedBox(height: 8),
                TextField(
                  controller: confirmCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    hintText: 'SİL',
                    filled: true,
                    fillColor: LifeTokens.bgInset,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: Text('İptal',
                          style: LifeType.body(ctx).copyWith(
                              color: LifeTokens.inkTertiary)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canDelete
                            ? LifeTokens.danger
                            : LifeTokens.line,
                        foregroundColor: LifeTokens.bgPrimary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: canDelete
                          ? () => Navigator.pop(ctx, true)
                          : null,
                      child: const Text('Hesabımı sil'),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );

    if (confirmed != true) return;
    try {
      await ref.read(authServiceProvider).deleteAccount();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Hesabın silindi. Çıkış yapılıyor...')),
      );
      await Future.delayed(const Duration(seconds: 1));
      if (context.mounted) {
        context.go('/onboarding');
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hesap silinemedi: $e')),
      );
    }
  }
}

class _ThemeSegment extends StatelessWidget {
  final ThemeMode mode;
  final ValueChanged<ThemeMode> onChanged;
  const _ThemeSegment({required this.mode, required this.onChanged});

  Widget _btn(BuildContext c, ThemeMode m, String label) {
    final on = mode == m;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(m),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: on ? LifeTokens.bgPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(7),
            boxShadow: on
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 2,
                      offset: const Offset(0, 1),
                    )
                  ]
                : null,
          ),
          child: Text(
            label,
            style: LifeType.body(c).copyWith(
              fontSize: 14,
              color: on ? LifeTokens.inkPrimary : LifeTokens.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: LifeTokens.bgElevated,
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          _btn(context, ThemeMode.system, 'Sistem'),
          _btn(context, ThemeMode.light, 'Açık'),
          _btn(context, ThemeMode.dark, 'Koyu'),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String title;
  final String sub;
  final VoidCallback onTap;
  final bool isLast;
  const _Row({
    required this.title,
    required this.sub,
    required this.onTap,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            top: const BorderSide(color: LifeTokens.line),
            bottom: isLast
                ? const BorderSide(color: LifeTokens.line)
                : BorderSide.none,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: LifeType.h2(context).copyWith(fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(sub,
                      style: LifeType.caption(context).copyWith(fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right,
                size: 18, color: LifeTokens.inkTertiary),
          ],
        ),
      ),
    );
  }
}
