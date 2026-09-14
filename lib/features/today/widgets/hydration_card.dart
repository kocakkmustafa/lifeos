import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/di/exports/today_models.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/today_viewmodels_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';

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
        child: LifeGlass(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.water,
                      style: LifeType.body(context).copyWith(
                        fontWeight: FontWeight.w600,
                        color: LifePalette.of(context).accent,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: LifePalette.of(context).inkTertiary,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 4,
                crossAxisAlignment: WrapCrossAlignment.end,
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
                ],
              ),
              const SizedBox(height: 10),
              // İlerleme — hedefi aşınca çubuk dolu kalır (utandırma yok).
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: vm.progress.clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: LifePalette.of(context).line,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    LifePalette.of(context).accent,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 4,
                runSpacing: 6,
                children: [
                  for (final ml in _quickAddMl)
                    _AddChip(ml: ml, onTap: () => _addWater(ref, date, ml)),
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
    await ref
        .read(healthEntriesProvider(date).notifier)
        .addEntry(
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
    return Semantics(
      button: true,
      label: '+$ml ml',
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: LifePalette.of(context).bgPrimary,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: LifePalette.of(context).line),
          ),
          child: Text(
            '+$ml ml',
            style: LifeType.numCaption(context).copyWith(
              fontSize: 13,
              color: LifePalette.of(context).accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
