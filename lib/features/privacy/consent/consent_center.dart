import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/usage_counting_switch.dart';
import 'package:lifeos/domain/consent/ai_task_consent.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/features/privacy/consent/consent_copy.dart';
import 'package:lifeos/features/privacy/consent/meaning_consent_section.dart';

/// Rıza merkezi: AYRI izin satırları (R5 yalnız sayım açıkken) + yapay zekâ görevlerinin durumu
/// (LIFE-155). Toplu "hepsini kabul et" YOKTUR; "Şimdi değil" hiçbir kayıt
/// yazmaz ve hiçbir ağ çağrısı yapmaz (izin kapalı kalır, ceza yok).
///
/// Sunum bileşenidir: ekranın kabuğunu (başlık, geri, kaydırma) ve metinleri
/// ([ConsentCopy], ARB'den) Arayüz verir. Karar yazma tek yoldan geçer:
/// [consentServiceProvider].
class ConsentCenter extends ConsumerStatefulWidget {
  const ConsentCenter({
    super.key,
    required this.copy,
    this.source = 'consent.center',
    this.onNotNow,
    this.highlight = const {},
    this.counting = kUsageCounting,
  });

  /// L2-220a: whether the row R5 is offered ([consentCenterShowsPurpose]).
  final bool counting;

  final ConsentCopy copy;

  /// Eksik olduğu söylenen veri sınıfları (`?missing=`): R1'de `finance` /
  /// `relationships` ön seçili gelir; `health` (R6'dır) ile birlikte ilgili
  /// kartlar vurgulanır. Hiçbir şey kaydedilmez; karar yine kullanıcıdadır.
  final Set<AiDataClass> highlight;

  /// Kayda yazılan ekran adı.
  final String source;

  /// "Şimdi değil" dokunuşu: ekran sahibi geri döner / kapatır. Bileşen hiçbir
  /// şey kaydetmez.
  final VoidCallback? onNotNow;

  @override
  ConsumerState<ConsentCenter> createState() => _ConsentCenterState();
}

class _ConsentCenterState extends ConsumerState<ConsentCenter> {
  @override
  void initState() {
    super.initState();
    // Açılırken sunucudaki kayıt yerel karardan geride kaldıysa eşitle (eşitse
    // ağ çağrısı yok).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(consentServiceProvider).retryPending();
    });
  }

  final _last = <ConsentPurpose, ConsentOutcome>{};
  final _chosen = <AiDataClass>{};
  bool _chosenInit = false;

  /// [_last] ve [_chosen]ın ait olduğu hesap: biri çıkıp başkası girerse
  /// öncekinin seçimleri yeni hesabın iznine karışmaz.
  String? _account;

  ConsentService get _service => ref.read(consentServiceProvider);

  Future<void> _grant(
    ConsentPurpose p, {
    Set<AiDataClass> aiScope = const {},
    bool addToScope = false,
  }) => _show(
    p,
    _service.grant(
      p,
      source: widget.source,
      aiScope: aiScope,
      addToScope: addToScope,
    ),
  );

  Future<void> _withdraw(ConsentPurpose p) =>
      _show(p, _service.withdraw(p, source: widget.source));

  /// Sonucu, karar hangi hesapta verildiyse yalnız onun ekranında gösterir.
  Future<void> _show(ConsentPurpose p, Future<ConsentResult?> decision) async {
    final account = _account;
    final r = await decision;
    if (r == null || !mounted || account != _account) return;
    setState(() => _last[p] = r.outcome);
  }

  Future<void> _grantRequirement(
    ConsentRequirement req,
    ConsentSnapshot s,
    String? account,
  ) {
    if (req == ConsentRequirement.health) {
      return _grant(ConsentPurpose.aiHealth);
    }
    // Açık izinde seçim kayıttakine eklenir; kapalıyken ekrandaki seçimler.
    final open = s.isGranted(ConsentPurpose.aiTransfer, accountId: account);
    final scope = {if (!open) ..._chosen};
    if (req == ConsentRequirement.finance) scope.add(AiDataClass.finance);
    if (req == ConsentRequirement.relationships) {
      scope.add(AiDataClass.relationships);
    }
    return _grant(ConsentPurpose.aiTransfer, aiScope: scope, addToScope: true);
  }

  @override
  Widget build(BuildContext context) {
    final copy = widget.copy;
    final snapshot = ref.watch(consentSnapshotProvider);
    final account = ref.watch(consentAccountIdProvider);
    if (!_chosenInit || account != _account) {
      _chosenInit = true;
      _account = account;
      _chosen.clear();
      _last.clear();
      _chosen.addAll(
        snapshot
                .entry(ConsentPurpose.aiTransfer, accountId: account)
                ?.aiScope ??
            const {},
      );
      _chosen.addAll(
        widget.highlight.where(
          (c) => c == AiDataClass.finance || c == AiDataClass.relationships,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(copy.title, style: Theme.of(context).textTheme.titleLarge),
        for (final p in ConsentPurpose.values)
          if (consentCenterShowsPurpose(
            p,
            snapshot.status(p, accountId: account),
            counting: widget.counting,
          ))
            _purposeCard(context, p, snapshot, account),
        const SizedBox(height: 16),
        Text(copy.aiTasksTitle, style: Theme.of(context).textTheme.titleMedium),
        for (final task in consentCenterAiTasks)
          if (consentCenterShowsTask(task))
            _taskTile(context, task, snapshot, account),
        const MeaningConsentSection(),
      ],
    );
  }

  Widget _purposeCard(
    BuildContext context,
    ConsentPurpose p,
    ConsentSnapshot snapshot,
    String? account,
  ) {
    final copy = widget.copy;
    final c = copy.purposes[p]!;
    final status = snapshot.status(p, accountId: account);
    final note = _last[p] == null ? null : copy.outcome(_last[p]!);
    final isR1 = p == ConsentPurpose.aiTransfer;
    final on = status == ConsentStatus.granted;
    final emphasized = switch (p) {
      ConsentPurpose.aiTransfer => widget.highlight.any(
        (c) => c != AiDataClass.normal,
      ),
      ConsentPurpose.aiHealth => widget.highlight.contains(AiDataClass.health),
      _ => false,
    };
    return Card(
      key: ValueKey('consent-card-${p.code}'),
      shape: emphasized
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: Theme.of(context).colorScheme.primary,
                width: 2,
              ),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (emphasized)
              Semantics(
                container: true,
                label: copy.requiredBadge,
                child: ExcludeSemantics(
                  child: Text(
                    copy.requiredBadge,
                    key: ValueKey('consent-required-${p.code}'),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            Text(c.title, style: Theme.of(context).textTheme.titleSmall),
            Text(c.body),
            if (c.destination.isNotEmpty)
              Text(
                c.destination,
                key: ValueKey('consent-destination-${p.code}'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            Text(
              copy.status(status),
              key: ValueKey('consent-status-${p.code}'),
            ),
            if (isR1) ...[
              CheckboxListTile(
                key: const ValueKey('consent-R1-finance'),
                contentPadding: EdgeInsets.zero,
                title: Text(copy.scopeFinance),
                value: _scopeChecked(snapshot, account, AiDataClass.finance),
                onChanged: (v) =>
                    _toggleScope(AiDataClass.finance, v ?? false, on),
              ),
              CheckboxListTile(
                key: const ValueKey('consent-R1-relationships'),
                contentPadding: EdgeInsets.zero,
                title: Text(copy.scopeRelationships),
                value: _scopeChecked(
                  snapshot,
                  account,
                  AiDataClass.relationships,
                ),
                onChanged: (v) =>
                    _toggleScope(AiDataClass.relationships, v ?? false, on),
              ),
            ],
            if (note != null)
              Text(note, key: ValueKey('consent-note-${p.code}')),
            Wrap(
              spacing: 8,
              children: [
                if (!on)
                  FilledButton(
                    key: ValueKey('consent-${p.code}-grant'),
                    onPressed: () =>
                        _grant(p, aiScope: isR1 ? {..._chosen} : const {}),
                    child: Text(
                      status == ConsentStatus.needsReconsent
                          ? c.reconsent
                          : c.grant,
                    ),
                  ),
                if (on || status == ConsentStatus.needsReconsent)
                  OutlinedButton(
                    key: ValueKey('consent-${p.code}-withdraw'),
                    onPressed: () => _withdraw(p),
                    child: Text(c.withdraw),
                  ),
                if (!on)
                  TextButton(
                    key: ValueKey('consent-${p.code}-notnow'),
                    onPressed:
                        widget.onNotNow ?? () => Navigator.maybePop(context),
                    child: Text(c.notNow),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  bool _scopeChecked(ConsentSnapshot s, String? account, AiDataClass c) =>
      s.isGranted(ConsentPurpose.aiTransfer, accountId: account)
      ? s
            .entry(ConsentPurpose.aiTransfer, accountId: account)!
            .aiScope
            .contains(c)
      : _chosen.contains(c);

  /// R1 açıkken seçim değişince kayıt (ve sunucu kapsamı) güncellenir; kapalıyken
  /// yalnız ekran seçimi değişir (izin verilene kadar hiçbir şey kaydedilmez).
  void _toggleScope(AiDataClass c, bool value, bool r1On) {
    setState(() => value ? _chosen.add(c) : _chosen.remove(c));
    if (r1On) {
      // Kapsam ekrandaki görüntüden değil, sırası gelince kayıttan türetilir:
      // hızlı art arda seçim öncekini ezmez, geri çekilmiş izni açmaz.
      _show(
        ConsentPurpose.aiTransfer,
        _service.setAiScope(c, value, source: widget.source),
      );
    }
  }

  Widget _taskTile(
    BuildContext context,
    String task,
    ConsentSnapshot snapshot,
    String? account,
  ) {
    final copy = widget.copy;
    final a = aiTaskAvailability(snapshot, task, accountId: account);
    return Column(
      key: ValueKey('consent-task-$task'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${copy.taskNames[task] ?? task}: '
          '${a.available ? copy.taskOpen : copy.taskClosed}',
          key: ValueKey('consent-task-$task-state'),
        ),
        if (!a.available) ...[
          if (a.needsHealthAndFinance)
            Text(
              copy.extractionNeedsBoth,
              key: ValueKey('consent-task-$task-reason'),
            ),
          for (final req in ConsentRequirement.values)
            if (a.missing.contains(req))
              TextButton(
                key: ValueKey('consent-task-$task-grant-${req.name}'),
                onPressed: () => _grantRequirement(req, snapshot, account),
                child: Text(copy.requirementLabels[req]!),
              ),
        ],
      ],
    );
  }
}
