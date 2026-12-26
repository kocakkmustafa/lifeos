import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/config/ai_limits.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/mentor_notice_preferences.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/write_gate/write_types.dart'
    show ownerRefForScope;
import 'package:lifeos/features/brain/domain/mentor_notice.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart'
    show insightFactSentence;
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/settings/appearance_preferences.dart'
    show lifeSwitchTheme;
import 'package:lifeos/features/settings/guest_memory_question.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_ben_a.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/correction_learning_ui.dart';
import 'package:lifeos/shared/design/life_format.dart';

/// `/settings/ai-memory` — Gümüş Erik (tuval Ben3).
///
/// Başlık + olgu sayısı, elle ekleme satırı (serbest metin; kaldırılmadı),
/// alan süzgeci ([LifeChip]), olgu kartı (kategori etiketi + metin + güven
/// + Unut) ve hafıza denetimleri (kategori anahtarları, sıfırla, mentor
/// bildirim sıklığı). Sohbet hafıza yazmaz; sohbet bağlantısı yoktur.
class MemoryFactsScreen extends ConsumerStatefulWidget {
  const MemoryFactsScreen({super.key});

  @override
  ConsumerState<MemoryFactsScreen> createState() => _MemoryFactsScreenState();
}

class _MemoryFactsScreenState extends ConsumerState<MemoryFactsScreen> {
  final _controller = TextEditingController();
  String? _filter; // null = all
  String _lastDraftText = '';
  int _draftRevision = 0;
  final _deleting = <String>{};

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onDraftChanged);
  }

  void _onDraftChanged() {
    final text = _controller.text;
    if (text != _lastDraftText) {
      _lastDraftText = text;
      _draftRevision++;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _saving = false;

  Future<void> _add() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _saving) return;
    final submittedRevision = _draftRevision;
    // Telefonda kategorileyen model yoktur (LIFE-093): kayıt kategorisiz ve
    // tam güvenle yazılır; kullanıcının kendi beyanı kesindir, belirsiz olan
    // yalnız kategoridir. Ekran da bunu vaat eder (önizleme balonu).
    setState(() => _saving = true);
    try {
      await ref
          .read(memoryFactsProvider.notifier)
          .add(text, category: null, confidence: 1.0);
      if (!mounted) return;
      // Text equality is insufficient: A → B → A is a new edited draft.
      if (_draftRevision == submittedRevision) _controller.clear();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context)!.settingsMemorySaveUnconfirmed,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// L2-099: the person keeps an offered relation.
  Future<void> _keep(String id) async {
    try {
      await ref.read(memoryFactsServiceProvider).approveDerived(id);
    } finally {
      await ref.read(memoryFactsProvider.notifier).refresh();
    }
    if (!mounted) return;
    // A kept relation may now be the evening note's sentence.
    ref.read(routineNotificationServiceProvider).rearmMentorNotice().ignore();
  }

  Future<void> _delete(String id) async {
    if (_deleting.contains(id)) return;
    setState(() => _deleting.add(id));
    try {
      final ok = await ref.read(memoryFactsProvider.notifier).delete(id);
      if (!ok && mounted) _showDeleteError();
    } catch (_) {
      if (mounted) _showDeleteError();
    } finally {
      if (mounted) setState(() => _deleting.remove(id));
    }
  }

  void _showDeleteError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.settingsMemoryDeleteUnconfirmed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final facts = ref.watch(memoryFactsProvider);
    final filtered = _filter == null
        ? facts
        : facts.where((f) => f.category == _filter).toList();

    // Category counts
    final counts = <String, int>{};
    for (final f in facts) {
      final k = f.category ?? 'other';
      counts[k] = (counts[k] ?? 0) + 1;
    }

    final categoryDefs = <(String? key, String label)>[
      (null, l10n.settingsMemoryFilterAll(facts.length)),
      ('health', l10n.settingsMemoryFilterHealth(counts['health'] ?? 0)),
      ('finance', l10n.settingsMemoryFilterFinance(counts['finance'] ?? 0)),
      (
        'education',
        l10n.settingsMemoryFilterEducation(counts['education'] ?? 0),
      ),
      ('life', l10n.settingsMemoryFilterLife(counts['life'] ?? 0)),
      ('vehicle', l10n.settingsMemoryFilterVehicle(counts['vehicle'] ?? 0)),
    ];

    final p = LifePalette.of(context);
    final s = LifeStrings.of(context);
    final aiOn = watchAiAvailable(ref);
    return LifeScreenScaffold(
      title: aiOn ? l10n.settingsRowAiMemoryTitle : l10n.settingsRowMemoryTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          // Hero
          Text(
            aiOn ? l10n.settingsMemoryHero : l10n.settingsMemoryHeroNoAi,
            style: LifeType.cardTitle(context),
          ),
          if (aiOn) ...[
            const SizedBox(height: 4),
            // L2-180: the daily AI limit, stated once and quietly, here only.
            Text(
              l10n.aiDailyLimitNote(kAiDailyRequestLimit),
              key: const ValueKey('ai-daily-limit-note'),
              style: LifeType.caption(context).copyWith(color: p.inkTertiary),
            ),
          ],
          const SizedBox(height: 8),
          Semantics(
            header: true,
            child: Text(
              LifeType.upperOf(
                context,
                // L2-099: an offer is not saved yet.
                l10n.settingsMemoryFactsCount(
                  facts.where((f) => !f.pending).length,
                ),
              ),
              style: LifeType.label(context),
            ),
          ),
          const SizedBox(height: 16),
          const GuestMemoryCard(),

          // Composer
          Row(
            children: [
              Expanded(
                child: Container(
                  constraints: const BoxConstraints(
                    minHeight: kLifeTouchTarget,
                  ),
                  decoration: BoxDecoration(
                    color: p.bgInset,
                    borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
                  ),
                  child: TextField(
                    controller: _controller,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _add(),
                    style: LifeType.body(context),
                    decoration: InputDecoration(
                      hintText: l10n.settingsMemoryComposerHint,
                      hintStyle: LifeType.body(
                        context,
                      ).copyWith(color: p.inkSecondary),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: s.aAddFact,
                excludeSemantics: true,
                onTap: _saving ? null : _add,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _saving ? null : _add,
                  child: SizedBox(
                    width: kLifeTouchTarget,
                    height: kLifeTouchTarget,
                    child: Center(
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _saving ? p.bgInset : p.accent,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        // Denetim düzeltmesi: cihaz-içi çıkarım saniyeler
                        // sürebiliyor; buton durumu göstermeli.
                        child: _saving
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: p.inkSecondary,
                                ),
                              )
                            : Text(
                                '+',
                                style: LifeType.h1(context).copyWith(
                                  fontSize: 20,
                                  color: p.onAccent,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Adding preview
          if (_controller.text.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: p.accentSoft,
                borderRadius: BorderRadius.circular(LifeTokens.radiusSm),
              ),
              child: Text(
                // Ne olacağını DOĞRU söyler: kategorisiz kaydedilir.
                l10n.settingsMemoryAddPreviewNoAi,
                style: LifeType.caption(context).copyWith(color: p.inkPrimary),
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Filter chips
          SizedBox(
            height: kLifeTouchTarget,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categoryDefs.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final (key, label) = categoryDefs[i];
                return LifeChip(
                  label: label,
                  selected: _filter == key,
                  onTap: () => setState(() => _filter = key),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          if (filtered.isEmpty)
            _EmptyState(allEmpty: facts.isEmpty)
          else
            LifeCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  for (var i = 0; i < filtered.length; i++)
                    _FactRow(
                      fact: filtered[i],
                      isLast: i == filtered.length - 1,
                      // v2 L-087: silme sonucu kontrol edilir — kutu
                      // kapalıyken sessiz sahte-başarı olmaz (KVKK).
                      onDelete: _deleting.contains(filtered[i].id)
                          ? null
                          : () => _delete(filtered[i].id),
                      onKeep: filtered[i].pending
                          ? () => _keep(filtered[i].id)
                          : null,
                    ),
                ],
              ),
            ),

          const SizedBox(height: 24),
          const _MemoryControls(),
          const SizedBox(height: 16),
          Text(l10n.settingsMemoryFooter, style: LifeType.caption(context)),
        ],
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  final MemoryFact fact;
  final bool isLast;
  final VoidCallback? onDelete;

  /// L2-099: set for an offered relation the person has not kept yet.
  final VoidCallback? onKeep;

  const _FactRow({
    required this.fact,
    required this.isLast,
    required this.onDelete,
    this.onKeep,
  });

  /// v2 L-031(e) — dört etiketten üçü sabit Türkçeydi (biri doğru l10n
  /// kullanıyordu, yani kopyala-yapıştır kalıntısı). AI Hafıza kartındaki
  /// kategori rozeti 10 dilde Türkçe basılıyordu.
  String _label(AppLocalizations l10n, String? cat) => switch (cat) {
    'health' => l10n.settingsDomainHealth,
    'finance' => l10n.settingsDomainFinance,
    'education' => l10n.settingsDomainEducation,
    'vehicle' => l10n.settingsDomainVehicle,
    _ => l10n.settingsDomainLife,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: p.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      LifeType.upperOf(context, _label(l10n, fact.category)),
                      style: LifeType.label(context),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      fact.isDerived && fact.sourceRefs.length == 2
                          ? insightFactSentence(
                              context,
                              a: fact.sourceRefs[0],
                              b: fact.sourceRefs[1],
                              lagDays: fact.lagDays ?? 0,
                              positive: fact.positive ?? true,
                            )
                          : '"${fact.content}"',
                      style: LifeType.body(
                        context,
                      ).copyWith(color: p.inkPrimary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      // L2-099: an offer is not memory yet; a relation the
                      // numbers no longer carry is said so, not hidden.
                      fact.pending
                          ? l10n.memoryFactPending
                          : fact.unsupported
                          ? l10n.memoryFactUnsupported
                          : fact.isDerived
                          ? l10n.memoryFactKept
                          : _meta(context, fact),
                      key: ValueKey('memory-fact-meta-${fact.id}'),
                      style: LifeType.caption(context),
                    ),
                    if (onKeep != null)
                      TextButton(
                        key: ValueKey('memory-fact-keep-${fact.id}'),
                        onPressed: onKeep,
                        child: Text(l10n.memoryProposalKeep),
                      ),
                  ],
                ),
              ),
            ),
            // Denetim düzeltmesi: güven rozeti yalnız kayıt GERÇEKTEN
            // sınıflandırıldığında (kategori var) anlamlıdır.
            if (fact.category != null)
              Padding(
                padding: const EdgeInsets.only(top: 14, left: 8),
                child: Text(
                  lifePercent(fact.confidence * 100),
                  style: LifeType.numCaption(
                    context,
                  ).copyWith(color: p.inkSecondary),
                ),
              ),
            Semantics(
              button: true,
              label: s.aForget,
              excludeSemantics: true,
              onTap: onDelete,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onDelete,
                child: SizedBox(
                  width: kLifeTouchTarget,
                  height: kLifeTouchTarget,
                  child: Center(
                    child: Text(
                      '×',
                      style: LifeType.body(
                        context,
                      ).copyWith(fontSize: 18, color: p.inkSecondary),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _meta(BuildContext context, MemoryFact f) {
    final added = f.addedAt.length >= 10
        ? f.addedAt.substring(0, 10)
        : f.addedAt;
    return AppLocalizations.of(context)!.settingsMemoryAddedOn(added);
  }
}

class _EmptyState extends StatelessWidget {
  final bool allEmpty;
  const _EmptyState({required this.allEmpty});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    if (!allEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(
          l10n.settingsMemoryCategoryEmpty,
          style: LifeType.aiVoice(context).copyWith(color: p.inkSecondary),
        ),
      );
    }
    return LifeCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.settingsMemoryEmpty,
            style: LifeType.aiVoice(context).copyWith(color: p.inkSecondary),
          ),
          const SizedBox(height: 12),
          Text(l10n.settingsMemoryExamples, style: LifeType.caption(context)),
        ],
      ),
    );
  }
}

/// F3.2 / K3, L2-096 — memory asks first: a sensitive category not answered
/// yet is off and says so; one switch stops all learning; kategori başına
/// kapatma
/// (kapatınca o kategorinin türetilmiş olguları hemen silinir) ve "hepsini
/// sıfırla". Türetilmiş olgular kaynak kayıtlar silinince kendiliğinden
/// silinir; bu metin kullanıcıya bunu söyler.
class _MemoryControls extends ConsumerWidget {
  const _MemoryControls();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final enabled =
        ref.watch(memoryCategoryPreferencesProvider).value ?? const <String>{};
    // L2-096: a category not answered yet is off and says it waits for the
    // person's answer.
    final unanswered =
        ref.watch(memoryUnansweredCategoriesProvider).value ?? const <String>{};
    final learning = ref.watch(memoryLearningProvider).value ?? true;
    final labels = {
      'health': l10n.settingsDomainHealth,
      'finance': l10n.settingsDomainFinance,
      'relationships': l10n.settingsMemoryCategoryRelationships,
    };

    Future<void> toggle(String category, bool on) async {
      await ref
          .read(memoryCategoryPreferencesProvider.notifier)
          .setEnabled(category, on);
      if (!on) {
        await ref
            .read(memoryFactsServiceProvider)
            .removeDerivedWithSensitive(category);
        await ref.read(memoryFactsProvider.notifier).refresh();
      }
      _rearmMentorNotice(ref);
    }

    Future<void> setLearning(bool on) async {
      await ref.read(memoryLearningProvider.notifier).set(on);
      _rearmMentorNotice(ref);
    }

    Future<void> setFrequency(MentorNoticeFrequency value) async {
      await ref.read(mentorNoticePreferencesProvider.notifier).set(value);
      _rearmMentorNotice(ref);
    }

    final frequency =
        ref.watch(mentorNoticePreferencesProvider).value ??
        MentorNoticeFrequency.daily;

    Future<void> reset() async {
      final material = MaterialLocalizations.of(context);
      final ok = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          content: Text(l10n.settingsMemoryResetConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(material.cancelButtonLabel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.settingsMemoryReset),
            ),
          ],
        ),
      );
      if (ok != true) return;
      await ref.read(memoryFactsServiceProvider).resetAll();
      await ref.read(memoryFactsProvider.notifier).refresh();
      _rearmMentorNotice(ref);
    }

    final p = LifePalette.of(context);
    Widget label(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
      child: Semantics(
        header: true,
        child: Text(
          LifeType.upperOf(context, text),
          style: LifeType.label(context),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        label(l10n.settingsMemoryCategoriesTitle),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(
            l10n.settingsMemoryCategoriesSub,
            style: LifeType.caption(context),
          ),
        ),
        LifeCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Theme(
            data: Theme.of(context).copyWith(switchTheme: lifeSwitchTheme(p)),
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  key: const ValueKey('memory-learning-switch'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    l10n.settingsMemoryLearning,
                    style: LifeType.body(context),
                  ),
                  value: learning,
                  onChanged: setLearning,
                ),
                for (final category in MemoryCategoryPreferences.categories)
                  SwitchListTile.adaptive(
                    key: ValueKey('memory-category-$category'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      labels[category]!,
                      style: LifeType.body(context),
                    ),
                    subtitle: unanswered.contains(category)
                        ? Text(
                            l10n.settingsMemoryCategoryUnanswered,
                            style: LifeType.caption(context),
                          )
                        : null,
                    value: enabled.contains(category),
                    onChanged: (on) => toggle(category, on),
                  ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: reset,
                    style: TextButton.styleFrom(
                      foregroundColor: p.accentText,
                      minimumSize: const Size(
                        kLifeTouchTarget,
                        kLifeTouchTarget,
                      ),
                    ),
                    icon: const Icon(Icons.restart_alt, size: 18),
                    label: Text(
                      l10n.settingsMemoryReset,
                      style: LifeType.body(context),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // L2-085: rules learned from corrections (nothing while off).
        CorrectionRulesEntry(
          activeOwner: () => ownerRefForScope(ScopeService.currentScope()),
        ),
        const SizedBox(height: 16),
        label(l10n.settingsMentorNoticeTitle),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(
            l10n.settingsMentorNoticeSub,
            style: LifeType.caption(context),
          ),
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final option in [
              (MentorNoticeFrequency.daily, l10n.settingsMentorNoticeDaily),
              (MentorNoticeFrequency.weekly, l10n.settingsMentorNoticeWeekly),
              (MentorNoticeFrequency.off, l10n.settingsMentorNoticeOff),
            ])
              LifeChip(
                label: option.$2,
                selected: frequency == option.$1,
                onTap: () => setFrequency(option.$1),
              ),
          ],
        ),
      ],
    );
  }
}

/// Bildirim ancak hafızada uygun bir olgu varken kurulur: hafıza ya da sıklık
/// değişince bekleyen mentör bildirimi yeniden kurulur. Platform/DB yoksa (testler,
/// erken açılış) sessizce atlanır; bir sonraki açılış yeniden kurar.
void _rearmMentorNotice(WidgetRef ref) {
  try {
    ref.read(routineNotificationServiceProvider).rearmMentorNotice().ignore();
  } catch (_) {}
}
