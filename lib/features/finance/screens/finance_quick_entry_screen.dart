import 'package:lifeos/features/finance/finance_invalidate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/app/di/exports/finance_models.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/domain/manual_finance_intent.dart';
import 'package:lifeos/features/finance/finance_a_parts.dart' show finCategory;
import 'package:lifeos/features/finance/finance_display.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/today/presentation/widgets/health_front_page.dart'
    show HealthKvRow;
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_finans_b.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance/quick-entry` — Finans kaydı geçidi (LIFE-UI-05, tuval Finans6).
///
/// Ekranlar gösterir, sohbet yazar: hızlı işlem formu (tutar tuş takımı,
/// kategori ızgarası) kalktı; ekran kullanıcıyı sohbete yönlendirir. Sohbet
/// gider ve gelir işlemini Drift `financeTransactions` tablosuna yazar, bu
/// yüzden "Sohbette ekle" burada dürüsttür. Fiş fotoğrafı sohbetin + düğmesinden
/// eklenir.
///
/// Eski formdan kalan TEK davranış: yarıda kalmış (bekleyen) bir manuel kaydı
/// tamamlama. `ManualFinanceCoordinator`/`FinanceEntryService` değişmedi; yeni
/// bekleyen kayıt artık bu ekrandan doğmaz, ama güncelleme öncesinden kalan
/// kayıt kaybolmasın diye "Kaydı tamamla" düğmesi durur.
class FinanceQuickEntryScreen extends ConsumerStatefulWidget {
  const FinanceQuickEntryScreen({super.key});

  @override
  ConsumerState<FinanceQuickEntryScreen> createState() =>
      _FinanceQuickEntryScreenState();
}

class _FinanceQuickEntryScreenState
    extends ConsumerState<FinanceQuickEntryScreen> {
  bool _resuming = false;

  @override
  void initState() {
    super.initState();
    BackupLifecycle.changes.addListener(_scopeChanged);
  }

  void _scopeChanged() {
    // A -> B -> A dahil her değişimde bekleyen liste yeniden okunur; başka
    // hesabın kaydı bu ekranda bir kare bile görünmez (build'de süzülür).
    if (!mounted) return;
    ref.invalidate(manualFinancePendingProvider);
    setState(() {});
  }

  @override
  void dispose() {
    BackupLifecycle.changes.removeListener(_scopeChanged);
    super.dispose();
  }

  String _typeLabel(String type, LifeStrings s) => switch (type) {
    FinanceEntryType.income => s.financeTypeIncome,
    FinanceEntryType.savings => s.financeTypeSavings,
    _ => s.financeTypeExpense,
  };

  String _summary(ManualFinanceIntent item, String locale) {
    final amount = formatFinanceAmount(
      item.entry.amount,
      locale: locale,
      symbol: '',
    );
    return '$amount · ${DateFormat.yMd(locale).format(item.entry.date)}';
  }

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    return LifeScreenScaffold(
      title: s.financeRecordTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          LifeInsightCard(tag: s.financeRecordTag, text: s.financeRecordHow),
          const SizedBox(height: 12),
          // Dürüst: sohbet gider/gelir işlemini yazar.
          LifeChatLink(label: s.chatAdd),
          _pending(context, s),
        ],
      ),
    );
  }

  Widget _pending(BuildContext context, LifeStrings s) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final pending = ref.watch(manualFinancePendingProvider);
    return pending.when(
      skipLoadingOnRefresh: false,
      skipLoadingOnReload: false,
      loading: () => const SizedBox.shrink(),
      error: (_, _) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: _resuming
                ? null
                : () => ref.invalidate(manualFinancePendingProvider),
            style: TextButton.styleFrom(
              minimumSize: const Size(kLifeTouchTarget, kLifeTouchTarget),
            ),
            child: Text(s.financeRecordRetry),
          ),
        ),
      ),
      data: (allItems) {
        // AsyncValue önceki başarılı sonucu tutabilir; başka hesabın bekleyen
        // kaydı asla çizilmez.
        final items = allItems
            .where((item) => item.scope == ScopeService.currentScope())
            .toList();
        if (items.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: LifeCard(
            title: s.financeRecordPendingTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.financeRecordPendingNote,
                  style: LifeType.caption(context),
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < items.length; i++)
                  HealthKvRow(
                    title: _summary(items[i], locale),
                    subtitle: [
                      _typeLabel(items[i].entry.type, s),
                      if (items[i].entry.category != null)
                        finCategory(context, items[i].entry.category!),
                    ].join(' · '),
                    divider: i < items.length - 1,
                    trailing: TextButton(
                      key: ValueKey('finance-manual-resume-${items[i].id}'),
                      onPressed: _resuming ? null : () => _resume(items[i].id),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(
                          kLifeTouchTarget,
                          kLifeTouchTarget,
                        ),
                      ),
                      child: Text(s.financeRecordResume),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _resume(String id) async {
    if (_resuming) return;
    final revision = BackupLifecycle.revision;
    setState(() => _resuming = true);
    try {
      await ref.read(financeEntryServiceProvider).resumeManual(id);
      if (revision != BackupLifecycle.revision || BackupLifecycle.isWiping) {
        throw const BackupOperationCancelled();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.genericError)),
        );
      }
      return;
    } finally {
      if (mounted) {
        ref.invalidate(manualFinancePendingProvider);
        setState(() => _resuming = false);
      }
    }
    _showRecordedFeedback();
  }

  void _showRecordedFeedback() {
    if (!mounted) return;
    // Hub yığında canlı kaldığı için "bugün" listesi kendiliğinden tazelenmez.
    invalidateFinanceProviders(ref.invalidate);
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.todaySaved)));
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/finance');
    }
  }
}
