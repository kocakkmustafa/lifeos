// LIFE-UX-04 adım B — Anlat/Sor katmanı (yalnız metin; ses v1 dışı).
// Girdi niyete göre ayrılır: soru → hafızadan kaynaklı yanıt (kayıt AÇILMAZ);
// kayıt → "Anladığım" onay kartı; onaysız kalıcı yazım YOK (ADR-0001 canPersist).
import 'package:lifeos/features/finance/finance_invalidate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/application/memory/memory_query_service.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart'
    show captureDayOf, captureExplicitCurrencyCode;
import 'package:lifeos/domain/memory/memory_query.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/nehir/nehir_abonelik.dart';
import 'package:lifeos/features/nehir/nehir_b_strings.dart';
import 'package:lifeos/features/nehir/nehir_duzeltme.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_niyet.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/nehir/nehir_satir_karti.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/features/nehir/nehir_taslak.dart';
import 'package:lifeos/features/nehir/nehir_yazim.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/today_priority_providers.dart';
import 'package:lifeos/features/nehir/nehir_c_strings.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/capture_day_order.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/life_format.dart';

/// Girdi satırı: metin alanı + gönder + Alanlar.
class NehirAnlatSor extends ConsumerStatefulWidget {
  const NehirAnlatSor({super.key, required this.onAlanlar, this.onHizli});
  final VoidCallback onAlanlar;

  /// "+ Hızlı kayıt" (manuel giriş, ikincil katman).
  final VoidCallback? onHizli;

  @override
  ConsumerState<NehirAnlatSor> createState() => _NehirAnlatSorState();
}

class _NehirAnlatSorState extends ConsumerState<NehirAnlatSor> {
  final _ctrl = TextEditingController();
  bool _busy = false;

  /// Girdideki yarım metne ne zaman başlandı (boş girdide null).
  DateTime? _basladi;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() {
      _basladi = _ctrl.text.trim().isEmpty
          ? null
          : _basladi ?? ref.read(dayClockProvider)();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  CaptureDayReader _gunOkuyucu(DateTime now, bool? dayFirst, String dilKodu) {
    final dil = Localizations.localeOf(context);
    final d = DateFormat.MMMM(dil.toLanguageTag()).dateSymbols;
    return (raw, {sleep = false}) => captureDayOf(
      raw,
      now: now,
      dayFirst: dayFirst,
      sleep: sleep,
      languageCode: dilKodu,
      countryCode: captureCountryOf(context),
      monthNames: [...d.MONTHS, ...d.STANDALONEMONTHS, ...d.SHORTMONTHS],
    );
  }

  Future<void> _gonder() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _busy) return;
    final b = NehirB.of(context);
    final uygulamaDili = Localizations.localeOf(context).languageCode;
    final dayFirst = captureDayFirstOf(context);
    final bugun = ref.read(appDayProvider.notifier).check();
    var now = ref.read(dayClockProvider)();
    final simdi = now;
    var seciliGun = ref.read(nehirSeciliGunProvider);
    // Gece yarısından önce başlanmış yarım metin, başlandığı günün
    // kaydıdır ("dün" de o güne göre okunur); kart günü gösterir. Elle
    // seçilmiş gün bir tarihtir: dün seçilen "yarın" bugün olsa da kalır.
    final basladi = _basladi;
    if (basladi != null && nehirGunu(basladi).isBefore(bugun)) {
      now = basladi;
      if (seciliGun == bugun) {
        final secilen = ref.read(nehirSeciliGunProvider.notifier).secilen;
        seciliGun = nehirGunu(basladi);
        if (secilen != null && secilen.isAfter(seciliGun)) seciliGun = secilen;
      }
    }
    // L2-053: soru / plan / kayıt / değişiklik / olumsuzluk kararı tek yerde
    // (routeMessage); yalnız kayıt parçaları ayrıştırıcıya gider.
    final ayrim = nehirAyir(
      text,
      now,
      dil: uygulamaDili,
      adayla: (metin, dil) => nehirGunleri(
        parseCaptureCandidates(
          metin,
          now: now,
          dayFirst: dayFirst,
          languageCode: dil,
        ),
        seciliGun: seciliGun,
        bugun: now,
        languageCode: dil,
        dayOf: _gunOkuyucu(now, dayFirst, dil),
      ),
    );
    final yanit = ref.read(nehirYanitProvider.notifier);
    setState(() => _busy = true);
    try {
      if (ayrim.kayitVar) {
        ref
            .read(nehirBekleyenProvider.notifier)
            .ekle(text, ayrim.adaylar, seciliGun);
      }
      switch (ayrim.yanit) {
        case NehirNiyet.hafizaSorusu:
          final sonuc =
              await MemoryQueryService(
                ref.read(captureCandidateStoreProvider),
              ).ask(
                question: ayrim.soruMetni ?? text,
                ownerRef: currentCaptureOwnerRef(),
                now: simdi,
              );
          yanit.koy(NehirHafizaYaniti(ayrim.soruMetni ?? text, sonuc));
        case NehirNiyet.kapsamDisiSoru:
          yanit.koy(NehirMesajYaniti(ayrim.soruMetni ?? text, b.outOfScope));
        case NehirNiyet.plan:
          yanit.koy(NehirMesajYaniti(text, b.planNotSaved));
        case NehirNiyet.olumsuz:
          yanit.koy(NehirMesajYaniti(text, b.negationNotSaved));
        case NehirNiyet.degisiklik:
          yanit.koy(NehirMesajYaniti(text, b.changeAsk));
        case NehirNiyet.anlasilmadi:
          yanit.koy(NehirMesajYaniti(text, b.notUnderstood));
        case NehirNiyet.kayit:
          yanit.temizle();
      }
      _ctrl.clear();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = NehirB.of(context);
    final p = LifePalette.of(context);
    ref.listen<String?>(nehirOnDoldurProvider, (_, metin) {
      if (metin == null) return;
      _ctrl.text = metin;
      _ctrl.selection = TextSelection.collapsed(offset: metin.length);
      ref.read(nehirOnDoldurProvider.notifier).tuket();
    });
    return Row(
      children: [
        if (widget.onHizli != null)
          IconButton(
            key: const ValueKey('nehir-hizli'),
            tooltip: NehirC.of(context).quickTooltip,
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            onPressed: widget.onHizli,
            icon: Icon(Icons.add_circle_outline, color: p.accent),
          ),
        IconButton(
          key: const ValueKey('nehir-alanlar'),
          tooltip: b.areas,
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          onPressed: widget.onAlanlar,
          icon: Icon(Icons.grid_view_outlined, color: p.accent),
        ),
        Expanded(
          child: TextField(
            key: const ValueKey('nehir-girdi'),
            controller: _ctrl,
            minLines: 1,
            maxLines: 3,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _gonder(),
            decoration: InputDecoration(
              hintText: b.inputHint,
              border: InputBorder.none,
              isDense: true,
            ),
          ),
        ),
        IconButton(
          key: const ValueKey('nehir-gonder'),
          tooltip: b.send,
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          onPressed: _busy ? null : _gonder,
          icon: Icon(Icons.arrow_upward, color: p.accent),
        ),
      ],
    );
  }
}

/// Üst katman: Sor yanıtı + onay şeridi (oturum içi Algılandı taslaklar).
class NehirUstKatman extends ConsumerWidget {
  const NehirUstKatman({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yanit = ref.watch(nehirYanitProvider);
    final taslaklar = ref.watch(nehirBekleyenProvider);
    final acik = ref.watch(nehirSeritAcikProvider);
    if (yanit == null && taslaklar.isEmpty) return const SizedBox.shrink();
    final b = NehirB.of(context);
    final p = LifePalette.of(context);
    final secili = ref.watch(nehirSeciliGunProvider);
    // Büyük yazı ölçeğinde üst katman küçülür (kaydırılabilir): gövde ve girdi
    // satırı için yer kalır, 2.0 ölçekte taşma olmaz.
    final olcek = MediaQuery.textScalerOf(context).scale(10) / 10;
    final maxH =
        MediaQuery.sizeOf(context).height * .3 / (olcek < 1 ? 1 : olcek);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxH),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: LifeTokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (yanit != null) NehirYanitKarti(yanit: yanit),
            if (taslaklar.isNotEmpty) ...[
              _SeritBasligi(adet: taslaklar.length),
              if (acik) ...[
                for (final t in taslaklar)
                  NehirOnayKarti(
                    key: ValueKey('nehir-onay-${t.id}'),
                    taslak: t,
                    secili: secili,
                  ),
                Padding(
                  padding: const EdgeInsets.only(bottom: LifeTokens.space2),
                  child: Text(
                    b.pendingNote,
                    style: LifeType.caption(
                      context,
                    ).copyWith(color: p.inkSecondary),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// Onay şeridi başlığı: "Onay bekleyen N" + aç/kapa. Tek eylem: Semantics
/// onTap dışta, InkWell ExcludeSemantics içinde; hedef >=48dp.
class _SeritBasligi extends ConsumerWidget {
  const _SeritBasligi({required this.adet});
  final int adet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = NehirB.of(context);
    final p = LifePalette.of(context);
    final acik = ref.watch(nehirSeritAcikProvider);
    void degistir() => ref.read(nehirSeritAcikProvider.notifier).degistir();
    return Semantics(
      container: true,
      button: true,
      expanded: acik,
      label: b.pendingTitle(adet),
      onTap: degistir,
      child: ExcludeSemantics(
        child: InkWell(
          key: const ValueKey('nehir-serit-ac'),
          onTap: degistir,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: 48,
              minWidth: double.infinity,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    b.pendingTitle(adet),
                    key: const ValueKey('nehir-serit-baslik'),
                    style: LifeType.sectionLabel(context),
                  ),
                ),
                Icon(
                  acik ? Icons.expand_less : Icons.expand_more,
                  color: p.inkSecondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Sor yanıtı: yalnız onaylı kayıtlardan; kaynak etiketi; kayıt oluşturmaz.
class NehirYanitKarti extends ConsumerWidget {
  const NehirYanitKarti({super.key, required this.yanit});
  final NehirYanit yanit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = NehirB.of(context);
    final s = NehirStrings.of(context);
    final l10n = AppLocalizations.of(context)!;
    final p = LifePalette.of(context);
    final govde = <Widget>[];
    switch (yanit) {
      case NehirMesajYaniti(:final soru, :final mesaj):
        govde.add(
          Text(
            soru,
            style: LifeType.caption(context).copyWith(color: p.inkSecondary),
          ),
        );
        govde.add(
          Text(
            mesaj,
            key: const ValueKey('nehir-yanit-mesaj'),
            style: LifeType.body(context),
          ),
        );
      case NehirHafizaYaniti(:final soru, :final sonuc):
        govde.add(
          Text(
            '${b.askedLabel}: $soru',
            style: LifeType.caption(context).copyWith(color: p.inkSecondary),
          ),
        );
        govde.addAll(_hafiza(context, l10n, b, s, sonuc));
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: LifeTokens.space2),
      child: DecoratedBox(
        key: const ValueKey('nehir-yanit'),
        decoration: BoxDecoration(
          color: p.bgElevated,
          borderRadius: BorderRadius.circular(LifeTokens.radiusSm),
          border: Border.all(color: p.line),
        ),
        child: Padding(
          padding: const EdgeInsets.all(LifeTokens.space3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ...govde,
              const SizedBox(height: LifeTokens.space1),
              Text(
                b.noWriteNote,
                style: LifeType.caption(
                  context,
                ).copyWith(color: p.inkSecondary),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: 48,
                    minWidth: 48,
                  ),
                  child: TextButton(
                    key: const ValueKey('nehir-yanit-kapat'),
                    onPressed: ref.read(nehirYanitProvider.notifier).temizle,
                    child: Text(b.close),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _hafiza(
    BuildContext context,
    AppLocalizations l10n,
    NehirB b,
    NehirStrings s,
    MemoryQueryResult sonuc,
  ) {
    final p = LifePalette.of(context);
    Widget metin(String t, {Key? key}) =>
        Text(t, key: key, style: LifeType.body(context));
    final a = sonuc.answer;
    if (sonuc.kind == MemoryResultKind.unreadable) {
      return [metin(l10n.memoryUnreadable)];
    }
    if (a == null) return [metin(b.outOfScope)];
    final konu = switch (a.query.topic) {
      MemoryTopic.bill => l10n.memoryTopicBill,
      MemoryTopic.appointment => l10n.memoryTopicAppointment,
      _ => l10n.memoryTopicWarranty,
    };
    final baslik = switch (a.status) {
      MemoryAnswerStatus.found => l10n.memoryHeadlineFound(a.count, konu),
      MemoryAnswerStatus.none => l10n.memoryNoneInRange(konu),
      MemoryAnswerStatus.noRecords => l10n.memoryNoRecords(konu),
      MemoryAnswerStatus.unsupported => l10n.memoryUnsupported,
    };
    return [
      metin(baslik, key: const ValueKey('nehir-yanit-baslik')),
      if (a.items.isNotEmpty) ...[
        const SizedBox(height: LifeTokens.space1),
        Text(b.answerSources, style: LifeType.sectionLabel(context)),
        for (final i in a.items)
          Padding(
            key: ValueKey('nehir-yanit-madde-${i.sourceId}'),
            padding: const EdgeInsets.only(top: LifeTokens.space1),
            child: Text(
              [
                i.raw,
                if (i.date != null) s.dateTitle(i.date!),
                if (i.amount != null) NehirB.amountText(_oge(i)),
                '${s.sourcePrefix}: ${s.kaynakEtiketi(i.source)}',
              ].join(' · '),
              style: LifeType.caption(context).copyWith(color: p.inkPrimary),
            ),
          ),
      ],
      const SizedBox(height: LifeTokens.space1),
      for (final l in a.limits)
        Text(switch (l) {
          MemoryLimit.onlyConfirmed => l10n.memoryLimitOnlyConfirmed,
          MemoryLimit.billNoPaymentStatus => l10n.memoryLimitBillNoPayment,
          MemoryLimit.warrantyDateIsEnd => l10n.memoryLimitWarrantyEnd,
        }, style: LifeType.caption(context).copyWith(color: p.inkSecondary)),
    ];
  }

  CaptureCandidate _oge(MemoryItem i) => CaptureCandidate(
    kind: i.kind,
    raw: i.raw,
    amount: i.amount,
    unit: i.unit,
    provenance: SourceProvenance(
      source: i.source,
      createdAt: i.confirmedAt,
      confidence: 1,
    ),
  );
}

/// "Anladığım" onay kartı (W4/W6): Algılandı biçimi (kesik çizgi + ikon + etiket).
class NehirOnayKarti extends ConsumerStatefulWidget {
  const NehirOnayKarti({super.key, required this.taslak, required this.secili});
  final NehirTaslak taslak;
  final DateTime secili;

  @override
  ConsumerState<NehirOnayKarti> createState() => _NehirOnayKartiState();
}

class _NehirOnayKartiState extends ConsumerState<NehirOnayKarti> {
  bool _busy = false;

  /// Geçmiş günün ruh hâli değişecek: kullanıcı ayrıca onaylar.
  MoodReplaceNeeded? _degisim;

  NehirTaslak get t => widget.taslak;

  @override
  void didUpdateWidget(NehirOnayKarti old) {
    super.didUpdateWidget(old);
    // Hata/ikiz satırı eklenince üst katman (kaydırılabilir, ekranın %30'u)
    // kartın alt kenarı + düğmeler görünene dek kayar; kesik kalmaz.
    final yeni =
        (t.mesaj != null && t.mesaj != old.taslak.mesaj) ||
        (t.ikizBekliyor && !old.taslak.ikizBekliyor);
    if (yeni) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Scrollable.ensureVisible(
          context,
          alignment: 1,
          duration: Duration.zero,
        );
      });
    }
  }

  Future<void> _onayla({
    bool ikizeIzin = false,
    bool ruhHaliDegissin = false,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    final bekleyen = ref.read(nehirBekleyenProvider.notifier);
    // Şerit kapanınca kart dispose olur: await sonrası `ref` kullanılmaz.
    final container = ProviderScope.containerOf(context);
    final commitSvc = ref.read(captureCommitProvider);
    final ownerRef = currentCaptureOwnerRef();
    final b = NehirB.of(context);
    final messenger = ScaffoldMessenger.of(context);
    String? profilKodu;
    try {
      final sonuc = await nehirYaz(
        commit: commitSvc,
        ownerRef: ownerRef,
        paraBirimi: () async {
          final kod = await container.refresh(currencyCodeProvider.future);
          profilKodu = kod;
          return kod;
        },
        taslak: t,
        ikizeIzin: ikizeIzin,
        ruhHaliDegissin: ruhHaliDegissin,
      );
      switch (sonuc) {
        case NehirYazimSonucu.yazildi:
        case NehirYazimSonucu.tekrar:
          bekleyen.kaldir(t.id);
          _tazele(container);
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                sonuc == NehirYazimSonucu.yazildi
                    ? b.savedOk
                    : b.savedDuplicate,
              ),
            ),
          );
        case NehirYazimSonucu.zatenVar:
          bekleyen.mesaj(t.id, b.twinTitle);
        case NehirYazimSonucu.ikiz:
          bekleyen.ikiz(t.id);
        case NehirYazimSonucu.reddedildi:
          bekleyen.mesaj(t.id, b.rejectedWrite);
        case NehirYazimSonucu.paraBirimi:
          final metinKodu = captureExplicitCurrencyCode(
            t.aday.raw,
            profileCurrency: profilKodu,
          );
          bekleyen.mesaj(
            t.id,
            metinKodu == null || profilKodu == null
                ? b.currencyMismatch
                : b.currencyMismatchDetail(metinKodu, profilKodu!),
          );
        case NehirYazimSonucu.hata:
          bekleyen.mesaj(t.id, b.writeError);
      }
    } on MoodReplaceNeeded catch (e) {
      if (mounted) setState(() => _degisim = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Yazdıktan sonra okuma indeksi ve Bugün'ün bağlı sağlayıcıları tazelenir
  /// (eski giriş çubuğuyla aynı; `todayDateProvider`'a DOKUNULMAZ).
  void _tazele(ProviderContainer ref) {
    ref.invalidate(nehirIndeksProvider);
    ref.invalidate(brainCrossMetricInsightsProvider);
    ref.invalidate(moodTodayProvider);
    ref.invalidate(moodHistoryProvider);
    invalidateFinanceProviders(ref.invalidate);
    ref.invalidate(todayPriorityCardsProvider);
  }

  Future<void> _duzelt() async {
    final sonuc = await showDialog<NehirDuzeltme>(
      context: context,
      builder: (_) => NehirDuzeltDialog(
        tutar: t.aday.amount,
        tutarDuzenlenebilir: t.aday.kind.requiresAmount,
        baslangicTarih: t.yazimGunu ?? widget.secili,
      ),
    );
    if (sonuc == null || !mounted) return;
    setState(() => _degisim = null);
    ref
        .read(nehirBekleyenProvider.notifier)
        .duzelt(t.id, tutar: sonuc.tutar, tarih: sonuc.tarih);
  }

  @override
  Widget build(BuildContext context) {
    final b = NehirB.of(context);
    final s = NehirStrings.of(context);
    final p = LifePalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final gun = t.yazimGunu;
    final bugun = ref.watch(appDayProvider);
    final c = t.aday;
    final abonelik = c.kind == CandidateKind.subscription;
    final donem = switch (c.abonelikDonemi) {
      'weekly' => l10n.categoriesCadenceWeekly,
      'monthly' => l10n.categoriesCadenceMonthly,
      'yearly' => l10n.categoriesCadenceYearly,
      _ => null,
    };
    final gelecek =
        gun != null && nehirGelecekKayit(c.kind, gun, DateTime.now());
    Widget alan(String ad, String deger, {Key? key}) => Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            child: Text(
              ad,
              style: LifeType.caption(context).copyWith(color: p.inkSecondary),
            ),
          ),
          Expanded(
            child: Text(deger, key: key, style: LifeType.body(context)),
          ),
        ],
      ),
    );
    final notlar = <String>[
      if (t.tarihOneri && gun != null && gun == nehirGunu(widget.secili))
        '(${b.dateIsSelectedDay})',
    ];
    return NehirAlgilandiCerceve(
      child: Padding(
        padding: const EdgeInsets.all(LifeTokens.space3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '“${t.metin}”',
              style: LifeType.caption(context).copyWith(color: p.inkSecondary),
            ),
            Text(b.understood, style: LifeType.sectionLabel(context)),
            alan(b.fieldKind, b.kindLabel(c.kind)),
            if (abonelik)
              alan(
                l10n.stripFieldName,
                c.abonelikAdi ?? '',
                key: ValueKey('nehir-onay-ad-${t.id}'),
              ),
            if (c.amount != null)
              alan(
                b.fieldAmount,
                donem == null
                    ? NehirB.amountText(c)
                    : '${NehirB.amountText(c)} / $donem',
                key: ValueKey('nehir-onay-tutar-${t.id}'),
              ),
            if (abonelik)
              Text(
                c.date == null
                    ? l10n.storySubscriptionNoDay
                    : '${l10n.stripFieldNextCharge}: ${s.dateTitle(c.date!)}',
                key: ValueKey('nehir-onay-sonraki-${t.id}'),
                style: LifeType.caption(
                  context,
                ).copyWith(color: p.inkSecondary),
              )
            else
              alan(
                b.fieldDate,
                gun == null
                    ? b.dateMissing
                    : [s.dateTitle(gun), ...notlar].join(' '),
                key: ValueKey('nehir-onay-tarih-${t.id}'),
              ),
            if (gun == null)
              Text(
                b.dateAskHint,
                style: LifeType.caption(context).copyWith(color: p.warning),
              ),
            // Gün dönümünden önce başlanmış kayıt da gününü açıkça söyler.
            if (gun != null &&
                !abonelik &&
                !gelecek &&
                (widget.secili != bugun || (t.tarihOneri && gun != bugun)))
              Text(
                b.willBeSavedOn(s.dateTitle(gun)),
                key: ValueKey('nehir-onay-kayitgunu-${t.id}'),
                style: LifeType.caption(context).copyWith(color: p.warning),
              ),
            if (gelecek)
              Text(
                b.futureMeasureNote,
                key: ValueKey('nehir-onay-gelecek-${t.id}'),
                style: LifeType.caption(context).copyWith(color: p.warning),
              ),
            if (c.kind.requiresDate)
              Text(
                b.timeNote,
                style: LifeType.caption(
                  context,
                ).copyWith(color: p.inkSecondary),
              ),
            Text(
              '${s.sourcePrefix}: ${s.kaynakEtiketi(c.provenance.source)} · '
              '${lifePercent(c.provenance.confidence * 100)}',
              style: LifeType.caption(context).copyWith(color: p.inkSecondary),
            ),
            if (t.dusukGuven) ...[
              Text(
                b.lowConfidence,
                style: LifeType.caption(context).copyWith(color: p.warning),
              ),
              Material(
                color: Colors.transparent,
                child: CheckboxListTile(
                  key: ValueKey('nehir-kontrol-${t.id}'),
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: t.kontrolEdildi,
                  onChanged: (v) => ref
                      .read(nehirBekleyenProvider.notifier)
                      .kontrol(t.id, v ?? false),
                  title: Text(b.checkedLabel),
                ),
              ),
            ],
            Semantics(
              label: '${s.statusPrefix}: ${b.detectedBadge}',
              container: true,
              child: ExcludeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      nehirDurumSimgesi(NehirDurum.algilandi),
                      size: 16,
                      color: p.inkSecondary,
                    ),
                    const SizedBox(width: LifeTokens.space1),
                    Flexible(
                      child: Text(
                        b.detectedBadge,
                        style: LifeType.caption(context).copyWith(
                          color: p.inkPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Text(
              b.detectedNotDone,
              style: LifeType.caption(context).copyWith(color: p.inkSecondary),
            ),
            if (t.mesaj != null)
              Text(
                t.mesaj!,
                key: ValueKey('nehir-onay-mesaj-${t.id}'),
                style: LifeType.caption(context).copyWith(color: p.danger),
              ),
            if (t.ikizBekliyor)
              Text(
                b.twinTitle,
                key: ValueKey('nehir-ikiz-${t.id}'),
                style: LifeType.caption(context).copyWith(color: p.warning),
              ),
            if (_degisim case final d?)
              Text(
                '${l10n.chatEditFixTitle}\n'
                '${l10n.chatFixRow('${b.kindLabel(c.kind)} ${d.from} · ${s.dateTitle(d.day)}', '${d.to}')}',
                key: ValueKey('nehir-degisim-${t.id}'),
                style: LifeType.caption(context).copyWith(color: p.warning),
              ),
            Wrap(
              spacing: LifeTokens.space2,
              children: [
                if (_degisim != null)
                  _Dugme(
                    key: ValueKey('nehir-degistir-${t.id}'),
                    etiket: l10n.chatConfirmFix,
                    onPressed: _busy
                        ? null
                        : () => _onayla(ruhHaliDegissin: true),
                  )
                else if (t.ikizBekliyor)
                  _Dugme(
                    key: ValueKey('nehir-ikiz-ekle-${t.id}'),
                    etiket: b.twinAdd,
                    onPressed: (_busy || gelecek)
                        ? null
                        : () => _onayla(ikizeIzin: true),
                  )
                else
                  _Dugme(
                    key: ValueKey('nehir-onayla-${t.id}'),
                    etiket: b.confirm,
                    onPressed: (_busy || gelecek || !t.onaylanabilir)
                        ? null
                        : _onayla,
                  ),
                _Dugme(
                  key: ValueKey('nehir-duzelt-${t.id}'),
                  etiket: b.fix,
                  onPressed: _busy ? null : _duzelt,
                ),
                _Dugme(
                  key: ValueKey('nehir-vazgec-${t.id}'),
                  etiket: b.discard,
                  onPressed: _busy
                      ? null
                      : () => ref
                            .read(nehirBekleyenProvider.notifier)
                            .kaldir(t.id),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Dugme extends StatelessWidget {
  const _Dugme({super.key, required this.etiket, required this.onPressed});
  final String etiket;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
    child: TextButton(onPressed: onPressed, child: Text(etiket)),
  );
}
