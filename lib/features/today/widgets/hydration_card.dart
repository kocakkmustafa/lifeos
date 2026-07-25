import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/today_viewmodels_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Today · su kartı — günün hidrasyon toplamı + tek dokunuş ekleme.
///
/// NEDEN VAR (DEFTER L-014, 2026-07-25 canlı UI turu): su verisinin
/// ULAŞILABİLİR hiçbir yüzeyi yoktu. `/today/health/hydration` ekranı vardı
/// ama route tanımı dışında hiçbir nav kaynağı YOKTU (orphan) — yani ne
/// onboarding'in ilk su logu ne de L3 hızlı-girişinin "su 500" kaydı
/// kullanıcıya hiçbir yerde görünmüyordu. Bu kart hem o veriyi görünür kılar
/// hem de hidrasyon ekranının giriş kapısıdır.
///
/// DÜRÜSTLÜK: gösterilen sayı `hydrationFrontVMProvider`'dan gelir —
/// hidrasyon ekranının okuduğu KAYNAĞIN AYNISI. Veri yoksa uydurma yok,
/// dürüstçe "0" görünür. Ekleme, hidrasyon ekranıyla AYNI tek-yazar yolunu
/// (`healthEntriesProvider.addEntry`) kullanır; ikinci bir yazım yolu açmaz.
class HydrationCard extends ConsumerWidget {
  const HydrationCard({super.key});

  static const _quickAddMl = [250, 500];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final date = ref.watch(todayDateProvider);
    final vm = ref.watch(hydrationFrontVMProvider(date));

    return Semantics(
      button: true,
      label: '${l10n.todayHydrationTitle}: ${vm.totalMl} / ${vm.targetMl} ml',
      child: InkWell(
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        onTap: () => context.push('/today/health/hydration'),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: LifeTokens.bgInset,
            borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${vm.totalMl}',
                    style: LifeType.numLarge(context).copyWith(fontSize: 28),
                  ),
                  const SizedBox(width: 4),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '/ ${vm.targetMl} ml',
                      style: LifeType.caption(context).copyWith(fontSize: 13),
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.chevron_right,
                      size: 18, color: LifeTokens.inkTertiary),
                ],
              ),
              const SizedBox(height: 10),
              // İlerleme — hedefi aşınca çubuk dolu kalır (utandırma yok).
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: vm.progress.clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: LifeTokens.line,
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(LifeTokens.accent),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final ml in _quickAddMl) ...[
                    _AddChip(
                      ml: ml,
                      onTap: () => _addWater(ref, date, ml),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Hidrasyon ekranıyla AYNI yazım yolu — ikinci bir kaynak açılmaz.
  Future<void> _addWater(WidgetRef ref, DateTime date, int ml) async {
    HapticFeedback.selectionClick();
    await ref.read(healthEntriesProvider(date).notifier).addEntry(
          DailyEntry(
            date: date,
            trackerType: TrackerTypes.hydrationMl,
            value: ml.toDouble(),
            unit: 'ml',
            source: EntrySources.manual,
          ),
        );
  }
}

class _AddChip extends StatelessWidget {
  const _AddChip({required this.ml, required this.onTap});

  final int ml;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: LifeTokens.bgPrimary,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: LifeTokens.line),
        ),
        child: Text(
          '+$ml ml',
          style: LifeType.numCaption(context).copyWith(
            fontSize: 13,
            color: LifeTokens.accent,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
