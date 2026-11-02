import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/mentor_notice_preferences.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/features/brain/domain/mentor_notice.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart'
    show insightFactSentence;
import 'package:lifeos/features/brain/domain/memory_fact_classifier.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/settings/ai-memory` — Claude Design V2.
///
/// 1:1 port of `AI Memory.html`: serif "AI'ın hatırladığı." hero +
/// section label with fact count, inline composer (bg-inset TextField
/// + accent round "+" button), domain filter chip row, fact rows
/// (mono caps category + italic serif body + mono confidence + × del).
/// No cards — only hairline top/bottom borders.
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

  bool _classifying = false;

  Future<void> _add() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _classifying) return;
    final submittedRevision = _draftRevision;
    // v2 L-029(a) — kategori/güven artık GERÇEKTEN hesaplanır (şema-bağlı
    // Gemma çıkarımı). Model yoksa kategorisiz + tam güvenle kaydedilir;
    // ekran da bunu vaat eder (eski sabit "%72 yaşam" balonu söküldü).
    setState(() => _classifying = true);
    try {
      // Sınıflandırma patlarsa bile kaydı KAYBETME: kullanıcının yazdığı
      // gerçek, kategorisiz de olsa yazılır (denetim bulgusu: eskiden
      // isAvailable() fırlatırsa buton kalıcı ölüyordu ve metin uçuyordu).
      MemoryFactClassification result;
      try {
        result = await ref.read(memoryFactClassifierProvider).classify(text);
      } catch (_) {
        result = const MemoryFactClassification(confidence: 1.0);
      }
      if (!mounted) return;
      await ref
          .read(memoryFactsProvider.notifier)
          .add(text, category: result.category, confidence: result.confidence);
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
      if (mounted) setState(() => _classifying = false);
    }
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

    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: Icon(
                      Icons.chevron_left,
                      size: 18,
                      color: LifePalette.of(context).inkSecondary,
                    ),
                    label: Text(
                      // v2 L-031(f) — geri butonu sabit Türkçeydi.
                      AppLocalizations.of(context)!.settingsTopBarTitle,
                      style: LifeType.body(context).copyWith(
                        fontSize: 14,
                        color: LifePalette.of(context).inkSecondary,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '⋯',
                    style: LifeType.body(context).copyWith(
                      fontSize: 18,
                      color: LifePalette.of(context).inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
                children: [
                  // Hero
                  Text(
                    watchAiAvailable(ref)
                        ? l10n.settingsMemoryHero
                        : l10n.settingsMemoryHeroNoAi,
                    style: LifeType.h1(context).copyWith(fontSize: 24),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.settingsMemoryFactsCount(facts.length),
                    style: LifeType.sectionLabel(context),
                  ),
                  const SizedBox(height: 20),

                  // Composer
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: LifePalette.of(context).bgInset,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: TextField(
                            controller: _controller,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _add(),
                            style: LifeType.body(
                              context,
                            ).copyWith(fontSize: 15),
                            decoration: InputDecoration(
                              hintText: l10n.settingsMemoryComposerHint,
                              hintStyle: LifeType.body(context).copyWith(
                                fontSize: 15,
                                fontStyle: FontStyle.italic,
                                color: LifePalette.of(context).inkTertiary,
                              ),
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
                      GestureDetector(
                        onTap: _classifying ? null : _add,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _classifying
                                ? LifePalette.of(context).bgInset
                                : LifePalette.of(context).accent,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          // Denetim düzeltmesi: cihaz-içi çıkarım saniyeler
                          // sürebiliyor; eskiden buton hiç değişmiyordu,
                          // kullanıcı basıyor ve hiçbir şey olmuyor sanıyordu.
                          child: _classifying
                              ? SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: LifePalette.of(context).inkTertiary,
                                  ),
                                )
                              : Text(
                                  '+',
                                  style: LifeType.h1(context).copyWith(
                                    fontSize: 20,
                                    color: LifePalette.of(context).bgPrimary,
                                    fontWeight: FontWeight.w400,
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: LifePalette.of(context).accentSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        // L-029(a): ne olacağını DOĞRU söyler — kategorileme
                        // ancak cihaz-içi model hazırsa çalışır.
                        (ref.watch(memoryClassifierAvailableProvider).value ??
                                false)
                            ? l10n.settingsMemoryAddPreviewAi
                            : l10n.settingsMemoryAddPreviewNoAi,
                        style: LifeType.aiVoice(context).copyWith(
                          fontSize: 13,
                          color: LifePalette.of(context).inkPrimary,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Filter chips
                  SizedBox(
                    height: 32,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categoryDefs.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 6),
                      itemBuilder: (context, i) {
                        final (key, label) = categoryDefs[i];
                        final on = _filter == key;
                        return GestureDetector(
                          onTap: () => setState(() => _filter = key),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: on
                                  ? LifePalette.of(context).inkPrimary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              label,
                              style: LifeType.caption(context).copyWith(
                                fontSize: 12,
                                color: on
                                    ? LifePalette.of(context).bgPrimary
                                    : LifePalette.of(context).inkSecondary,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),

                  if (filtered.isEmpty)
                    _EmptyState(allEmpty: facts.isEmpty)
                  else
                    for (var i = 0; i < filtered.length; i++)
                      _FactRow(
                        fact: filtered[i],
                        isLast: i == filtered.length - 1,
                        // v2 L-087: silme sonucu kontrol edilir — kutu
                        // kapalıyken sessiz sahte-başarı olmaz (KVKK).
                        onDelete: _deleting.contains(filtered[i].id)
                            ? null
                            : () => _delete(filtered[i].id),
                      ),

                  const SizedBox(height: 28),
                  const _MemoryControls(),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.only(top: 18),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: LifePalette.of(context).line),
                      ),
                    ),
                    child: Text(
                      l10n.settingsMemoryFooter,
                      style: LifeType.caption(context).copyWith(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  final MemoryFact fact;
  final bool isLast;
  final VoidCallback? onDelete;

  const _FactRow({
    required this.fact,
    required this.isLast,
    required this.onDelete,
  });

  LifeDomain _domainFor(String? cat) {
    switch (cat) {
      case 'health':
        return LifeDomain.health;
      case 'finance':
        return LifeDomain.finance;
      case 'education':
        return LifeDomain.education;
      case 'vehicle':
        return LifeDomain.vehicle;
      default:
        return LifeDomain.life;
    }
  }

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
    final domain = _domainFor(fact.category);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: LifePalette.of(context).line),
          bottom: isLast
              ? BorderSide(color: LifePalette.of(context).line)
              : BorderSide.none,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 70,
            child: Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                _label(l10n, fact.category).toUpperCase(),
                style: LifeType.numCaption(context).copyWith(
                  fontSize: 10,
                  letterSpacing: 0.06 * 10,
                  color: LifePalette.of(context).domain(domain),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                  style: LifeType.aiVoice(context).copyWith(
                    fontSize: 14,
                    color: LifePalette.of(context).inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  fact.isDerived
                      ? AppLocalizations.of(context)!.settingsMemoryDerivedMeta
                      : _meta(context, fact),
                  style: LifeType.caption(context).copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Denetim düzeltmesi: güven rozeti yalnız kayıt GERÇEKTEN
          // sınıflandırıldığında (kategori var) anlamlıdır. AI yoksa/patlarsa
          // confidence 1.0 kalıyor ve kart "%100" basıyordu — eski sabit
          // "%72" yalanının yerine yeni bir sabit koymuş olurduk.
          if (fact.category != null)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Text(
                '%${(fact.confidence * 100).round()}',
                style: LifeType.numCaption(context).copyWith(
                  fontSize: 11,
                  color: LifePalette.of(context).inkTertiary,
                ),
              ),
            ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDelete,
            child: Text(
              '×',
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifePalette.of(context).inkTertiary,
              ),
            ),
          ),
        ],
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
    if (!allEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 36),
        child: Text(
          AppLocalizations.of(context)!.settingsMemoryCategoryEmpty,
          style: LifeType.aiVoice(
            context,
          ).copyWith(fontSize: 14, color: LifePalette.of(context).inkTertiary),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.only(left: 14),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: LifePalette.of(context).line, width: 2),
              ),
            ),
            child: Text(
              AppLocalizations.of(context)!.settingsMemoryEmpty,
              style: LifeType.aiVoice(context).copyWith(
                fontSize: 16,
                color: LifePalette.of(context).inkSecondary,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            AppLocalizations.of(context)!.settingsMemoryExamples,
            style: LifeType.caption(context).copyWith(fontSize: 13),
          ),
        ],
      ),
    );
  }
}

/// F3.2 / K3 — hassas kategoriler varsayılan açık; kategori başına kapatma
/// (kapatınca o kategorinin türetilmiş olguları hemen silinir) ve "hepsini
/// sıfırla". Türetilmiş olgular kaynak kayıtlar silinince kendiliğinden
/// silinir; bu metin kullanıcıya bunu söyler.
class _MemoryControls extends ConsumerWidget {
  const _MemoryControls();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final enabled =
        ref.watch(memoryCategoryPreferencesProvider).value ??
        MemoryCategoryPreferences.categories.toSet();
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.settingsMemoryCategoriesTitle,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.settingsMemoryCategoriesSub,
          style: LifeType.caption(context).copyWith(fontSize: 12),
        ),
        for (final category in MemoryCategoryPreferences.categories)
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(labels[category]!),
            value: enabled.contains(category),
            onChanged: (on) => toggle(category, on),
          ),
        TextButton.icon(
          onPressed: reset,
          icon: const Icon(Icons.restart_alt, size: 18),
          label: Text(l10n.settingsMemoryReset),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.settingsMentorNoticeTitle,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.settingsMentorNoticeSub,
          style: LifeType.caption(context).copyWith(fontSize: 12),
        ),
        const SizedBox(height: 8),
        SegmentedButton<MentorNoticeFrequency>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: MentorNoticeFrequency.daily,
              label: Text(l10n.settingsMentorNoticeDaily),
            ),
            ButtonSegment(
              value: MentorNoticeFrequency.weekly,
              label: Text(l10n.settingsMentorNoticeWeekly),
            ),
            ButtonSegment(
              value: MentorNoticeFrequency.off,
              label: Text(l10n.settingsMentorNoticeOff),
            ),
          ],
          selected: {frequency},
          onSelectionChanged: (s) => setFrequency(s.single),
        ),
      ],
    );
  }
}

/// Bildirim içeriği hafızadan kurulduğu için hafıza ya da sıklık değişince
/// bekleyen mentör bildirimi yeniden kurulur. Platform/DB yoksa (testler,
/// erken açılış) sessizce atlanır; bir sonraki açılış yeniden kurar.
void _rearmMentorNotice(WidgetRef ref) {
  try {
    ref.read(routineNotificationServiceProvider).rearmMentorNotice().ignore();
  } catch (_) {}
}
