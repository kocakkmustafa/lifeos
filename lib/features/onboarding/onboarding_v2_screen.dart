import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';

import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/app/di/onboarding_providers.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/entitlement_sign_in_check.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/features/home/start_screen_choice.dart';
import 'package:lifeos/features/onboarding/domain/onboarding_v2_seeder.dart';
import 'package:lifeos/features/brain/presentation/twin.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/domain/today/priority/today_focus.dart';
import 'package:lifeos/features/today/domain/today_focus_providers.dart';
import 'package:lifeos/features/today/widgets/today_focus_picker.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';

/// `/onboarding` — V2 (Claude Design Brief A, handoff 2026-06-11).
///
/// İlke: değer önce, veri sonra. ≤90 sn · 7 ekran · serbest yazı yok.
/// Ekran 1 medical disclaimer'ı İÇERİR (ayrı soğuk kapı yok — flag yine
/// yazılır, store compliance kaydı korunur). Ekran 4 SAHİCİ seed (gerçek
/// rutin kurulur), ekran 5 ilk log = aha (gerçek su yazımı).
///
/// Edge-case'ler (spec): izin reddi akışı kesmez; geri navigasyon seçimleri
/// korur; "Şimdilik geç" (ekran 2+) → default "Genel denge" seed'iyle
/// tamamlar; dark pattern yok.
class OnboardingV2Screen extends ConsumerStatefulWidget {
  const OnboardingV2Screen({super.key});

  @override
  ConsumerState<OnboardingV2Screen> createState() => _OnboardingV2State();
}

class _OnboardingV2State extends ConsumerState<OnboardingV2Screen> {
  final _page = PageController();
  int _step = 0;

  // Ekran 1
  bool _ack = false;
  // Ekran 2
  OnboardingIntent? _intent;
  // Ekran 2, atlanabilir: Bugün odak alanları (boş = genel sıralama).
  Set<TodayFocusArea> _focusAreas = const {};
  bool _focusPersisted = false;
  // Ekran 3 (uyku bağlamı — diğer niyetlerde ekran atlanır)
  String? _bedtime;
  String? _wake;
  double _sleepTarget = 7.5;
  // Ekran 4
  String? _routineId;
  bool _seeding = false;
  // Ekran 5
  int _cups = 0;
  bool _waterLogged = false;
  bool _savingWater = false;
  // Ekran 6: persist the choice before leaving; never borrow a fresh lifetime
  // when the OS prompt returns after disposal or a private-data wipe.
  bool _savingReminder = false;
  final _reminderLifetime = PrivateDataLifetime();
  static const _steps = 7;
  static final _log = Logger('OnboardingV2');
  bool get _savingChoice => _savingReminder || _savingWater;

  /// L2-088: a new person starts with the simple start screen, marked at
  /// the end of the first setup. Someone who finished the setup before, or
  /// left it for later in an older version, keeps the start screen they
  /// know; so does a phone that already holds records (a restore, a
  /// transfer, a sign-in). [setupFinished] is read before this setup writes
  /// its own end. Best effort: a failure leaves the former start screen.
  Future<void> _markStart({required bool setupFinished}) async {
    try {
      await ref.read(startNewPersonMarkProvider)(
        setupFinished: setupFinished,
        setupLoggedWater: _waterLogged,
      );
      ref.invalidate(startScreenChoiceProvider);
    } catch (e) {
      _log.fine('start screen choice not stored: $e');
    }
  }

  @override
  void dispose() {
    _reminderLifetime.dispose();
    _page.dispose();
    super.dispose();
  }

  // ── Akış ────────────────────────────────────────────────────────────

  Future<void> _go(int step) async {
    // Ekran 2'den uyku bağlamına ileri geçiş: odak seçimi burada yazılır.
    if (_step == 1 && step == 2) await _saveFocusChoice();
    setState(() => _step = step);
    // Spec geçişi: 200ms ease-out (PageView opacity+translate'i üstlenir).
    await _page.animateToPage(
      step,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  bool get _sleepIntent => _intent == OnboardingIntent.sleep;

  /// Geri giderken bir ÖNCEKİ GERÇEKTEN GÖSTERİLMİŞ adıma döner.
  ///
  /// Adım 2 (ekran "3/7", uyku mikro-bağlamı) yalnızca hedef "daha iyi uyku"
  /// ise ileri yönde gösteriliyor (bkz. 2/7 footer'ı: `_sleepIntent ? _go(2)
  /// : _seedAndShow()`). Geri butonu ise koşulsuz `_step - 1` yapıyordu:
  /// "Genel denge" seçen kullanıcı 4/7'den geri basınca hiç görmediği
  /// "3/7 · DAHA İYİ UYKU" ekranına düşüyor, oradaki yatış/uyanma/uyku-hedefi
  /// sorularını cevaplarsa istemediği uyku tercihleri seed'leniyordu.
  int get _previousStep {
    final target = _step - 1;
    if (target == 2 && !_sleepIntent) return 1;
    return target;
  }

  String _routineName(AppLocalizations l10n, OnboardingIntent i) => switch (i) {
    OnboardingIntent.sleep => l10n.onb2RoutineSleep,
    OnboardingIntent.energy => l10n.onb2RoutineEnergy,
    OnboardingIntent.money => l10n.onb2RoutineMoney,
    OnboardingIntent.focus => l10n.onb2RoutineFocus,
    OnboardingIntent.habit => l10n.onb2RoutineHabit,
    OnboardingIntent.balance => l10n.onb2RoutineBalance,
  };

  Future<void> _acceptStart() async {
    // Ekran 1 CTA: disclaimer onayı = compliance flag'i (eski ayrı kapının
    // kaydı korunuyor). Yazım başarısızsa router yeniden kapılar — akış
    // burada ÇÖKMEZ (test ortamında Hive kapalı olabilir).
    try {
      await HiveService.writeMedicalDisclaimerAccepted(true);
    } catch (_) {}
    if (!mounted) return;
    await _go(1);
  }

  /// Ekran 2 "Devam": isteğe bağlı odak seçimi, ekrandan çıkarken yazılır.
  /// Hiç seçilmediyse hiçbir şey yazılmaz ("Şimdilik geç" de yazmaz); daha önce
  /// yazılmış bir seçim geri dönüp kaldırıldıysa boş küme yazılarak temizlenir.
  /// Yazım hatası akışı kesmez; kullanıcı Ayarlar'dan sonra da seçebilir.
  Future<void> _saveFocusChoice() async {
    if (_focusAreas.isEmpty && !_focusPersisted) return;
    try {
      await ref.read(todayFocusAreasProvider.notifier).save(_focusAreas);
      _focusPersisted = _focusAreas.isNotEmpty;
    } catch (_) {}
  }

  Future<void> _seedAndShow() async {
    // Çift dokunuşta ikinci çağrı, ilk bitmeden ilerlemesin.
    if (_seeding) return;
    final l10n = AppLocalizations.of(context)!;
    final intent = _intent ?? OnboardingIntent.balance;
    setState(() => _seeding = true);
    try {
      await _saveFocusChoice();
      if (_routineId == null) {
        try {
          _routineId = await ref
              .read(onboardingV2SeederProvider)
              .seedRoutine(
                intent: intent,
                localizedName: _routineName(l10n, intent),
              );
        } catch (_) {
          // Seed başarısız olsa da akış kesilmez — Today boş-durum teaser'ı
          // şablon kütüphanesine yönlendirir.
        }
      }
    } finally {
      if (mounted) setState(() => _seeding = false);
    }
    if (mounted) await _go(3);
  }

  Future<void> _logWaterAndContinue() async {
    if (_savingWater || _step != 4 || !_reminderLifetime.isCurrent) return;
    setState(() => _savingWater = true);
    try {
      if (_cups > 0 && !_waterLogged) {
        await ref.read(onboardingV2SeederProvider).logFirstWater(cups: _cups);
        if (!mounted || !_reminderLifetime.isCurrent) return;
        setState(() => _waterLogged = true);
      }
      if (mounted && _reminderLifetime.isCurrent) await _go(5);
    } on HealthValueNotAllowed {
      // Told already; the first steps go on without the water.
      if (mounted && _reminderLifetime.isCurrent) await _go(5);
    } catch (_) {
      if (mounted && _reminderLifetime.isCurrent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.genericError)),
        );
      }
    } finally {
      if (mounted) setState(() => _savingWater = false);
    }
  }

  Future<void> _setReminder({required bool enabled}) async {
    if (_savingReminder) return;
    setState(() => _savingReminder = true);
    try {
      final id = _routineId;
      if (id != null) {
        final svc = ref.read(routineNotificationServiceProvider);
        final repository = ref.read(routineRepositoryProviderForOnb);
        final intent = _intent ?? OnboardingIntent.balance;
        // A user-controlled OS prompt holds no local IO lease.
        final allowed = enabled && await svc.init();
        if (!mounted || !_reminderLifetime.isCurrent) return;
        await _reminderLifetime.run(() async {
          final metadata = await repository.metadataFor(id);
          _reminderLifetime.checkCurrent();
          final time = allowed ? OnboardingV2Seeder.reminderFor(intent) : null;
          if (time != null) {
            metadata['reminderTime'] = time;
          } else {
            metadata.remove('reminderTime');
          }
          await repository.update(id, metadata: metadata);
          _reminderLifetime.checkCurrent();
          final current = await repository.byId(id);
          _reminderLifetime.checkCurrent();
          if (current == null) throw StateError('Reminder routine unavailable');
          final readback = jsonDecode(current.metadataJson);
          if (readback is! Map ||
              readback['reminderTime'] != time ||
              (time == null && readback.containsKey('reminderTime'))) {
            throw StateError('Reminder choice was not saved');
          }
          // No time means cancel. Drain this short DB/platform operation
          // before erasure clears all notifications; the OS prompt is above.
          if (!await svc.schedule(current)) {
            throw StateError('Reminder platform operation failed');
          }
        });
      }
      if (mounted && _reminderLifetime.isCurrent) await _go(6);
    } catch (e) {
      // The reason without any content: the type, or our own fixed sentence.
      _log.warning(
        'reminder step failed: ${e is StateError ? e.message : e.runtimeType}',
      );
      if (mounted && _reminderLifetime.isCurrent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.genericError)),
        );
      }
    } finally {
      if (mounted) setState(() => _savingReminder = false);
    }
  }

  /// Read before this setup writes its own end; in doubt "finished", so
  /// the former start screen stays.
  static bool _setupFinishedBefore() {
    try {
      return HiveService.readOnboardingCompleted() ||
          HiveService.readOnboardingExitMode() == 'finish_later';
    } catch (_) {
      return true;
    }
  }

  Future<void> _complete({bool openPaywall = false}) async {
    final setupFinished = _setupFinishedBefore();
    // Onboarding'in BİTTİ kaydı Drift'e (OnboardingStates) yazılmak ZORUNDA:
    // Drift doğruluk kaynağı, Hive yalnız router'ın açılışta okuduğu hızlı
    // önbellek. Açılışta `OnboardingRepository.normalize()` (boot manager'dan)
    // Hive'ı HER ZAMAN Drift'ten yeniden kurar.
    //
    // ESKİ HATA (2026-07-25 canlı simülatör turunda reprodüke edildi):
    // burada YALNIZ Hive bayrağı yazılıyordu; Drift'te exitMode 'none'
    // kaldığı için normalize() bir sonraki açılışta bayrağı false'a çeviriyor
    // ve kullanıcı onboarding anketine geri atılıyordu — her soğuk açılışta.
    try {
      await ref.read(onboardingRepositoryProvider).complete();
    } catch (_) {
      // Drift erişilemiyorsa en azından hızlı bayrağı koy: kullanıcı bu
      // oturumda ankete geri düşmesin (normalize sonraki açılışta düzeltir).
      try {
        await HiveService.writeOnboardingCompleted(true);
      } catch (_) {}
    }
    if (!mounted) return;
    await _markStart(setupFinished: setupFinished);
    if (!mounted) return;
    if (openPaywall) {
      await showPaywall(context);
      if (!mounted) return;
    }
    context.go('/home');
  }

  /// "Şimdilik geç" (ekran 2+): default denge seed'i + tamamla → Today.
  Future<void> _finishEarly() async {
    final l10n = AppLocalizations.of(context)!;
    if (_routineId == null) {
      try {
        _routineId = await ref
            .read(onboardingV2SeederProvider)
            .seedRoutine(
              intent: _intent ?? OnboardingIntent.balance,
              localizedName: _routineName(
                l10n,
                _intent ?? OnboardingIntent.balance,
              ),
            );
      } catch (_) {}
    }
    await _complete();
  }

  // ── UI ──────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pal = LifePalette.of(context);
    return Scaffold(
      backgroundColor: pal.bgPrimary,
      body: AuroraBackdrop(
        child: SafeArea(
          child: Column(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: pal.bgPrimary,
                  border: Border(bottom: BorderSide(color: pal.line)),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 20, 4),
                  child: Row(
                    children: [
                      if (_step > 0)
                        Semantics(
                          button: true,
                          enabled: !_savingChoice,
                          label: l10n.onboardingBack,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: _savingChoice
                                ? null
                                : () => _go(_previousStep),
                            child: SizedBox(
                              width: kLifeTouchTarget,
                              height: kLifeTouchTarget,
                              child: Icon(
                                Icons.arrow_back,
                                size: 20,
                                color: pal.inkPrimary,
                              ),
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 12, height: kLifeTouchTarget),
                      const SizedBox(width: 4),
                      Expanded(
                        child: _ProgressBar(total: _steps, current: _step),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _page,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _promise(l10n),
                    _intentStep(l10n),
                    _contextStep(l10n),
                    _seedStep(l10n),
                    _firstLogStep(l10n),
                    _notifStep(l10n),
                    _paywallStep(l10n),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _frame({
    required String? stepLabel,
    required List<Widget> children,
    required Widget footer,
  }) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 12),
            children: [
              if (stepLabel != null) ...[
                Text(
                  stepLabel,
                  style: LifeType.sectionLabel(
                    context,
                  ).copyWith(color: LifePalette.of(context).inkTertiary),
                ),
                const SizedBox(height: 14),
              ],
              ...children,
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 18),
          child: footer,
        ),
      ],
    );
  }

  // Grows with large text instead of cutting the label.
  Widget _primaryCta(String label, VoidCallback? onTap) => ConstrainedBox(
    constraints: const BoxConstraints(
      minWidth: double.infinity,
      minHeight: kLifeTouchTarget + 4,
    ),
    child: FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: LifePalette.of(context).accent,
        foregroundColor: LifePalette.of(context).onAccent,
        disabledBackgroundColor: LifePalette.of(context).accentSoft,
        shape: const StadiumBorder(),
        textStyle: LifeType.body(
          context,
        ).copyWith(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      child: Text(label),
    ),
  );

  Widget _footerRow(
    String secondary,
    VoidCallback? onSecondary,
    String primary,
    VoidCallback? onPrimary,
  ) => Row(
    children: [
      TextButton(
        style: TextButton.styleFrom(
          minimumSize: const Size(kLifeTouchTarget, kLifeTouchTarget),
        ),
        onPressed: onSecondary,
        child: Text(
          secondary,
          style: LifeType.body(
            context,
          ).copyWith(fontSize: 14, color: LifePalette.of(context).inkTertiary),
        ),
      ),
      const Spacer(),
      // Grows with large text instead of cutting the label.
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kLifeTouchTarget),
        child: _primaryButton(primary, onPrimary),
      ),
    ],
  );

  Widget _primaryButton(String label, VoidCallback? onPressed) => FilledButton(
    key: const ValueKey('onb2-next'),
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: LifePalette.of(context).accent,
      foregroundColor: LifePalette.of(context).onAccent,
      disabledBackgroundColor: LifePalette.of(context).accentSoft,
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 28),
      textStyle: LifeType.body(
        context,
      ).copyWith(fontSize: 15, fontWeight: FontWeight.w600),
    ),
    child: Text(label),
  );

  // ── 1/7 Açılış / Vaat ──
  Widget _promise(AppLocalizations l10n) {
    return _frame(
      stepLabel: null,
      children: [
        const SizedBox(height: 18),
        const Center(child: Twin(state: TwinState.empty, size: 64)),
        const SizedBox(height: 18),
        Center(
          child: Text(
            'LifeOS',
            style: LifeType.sectionLabel(
              context,
            ).copyWith(color: LifePalette.of(context).accent),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          // Rule 2026-10-23: no AI promise until the provider is live.
          watchAiAvailable(ref) ? l10n.onb2HeroTitle : l10n.onb2HeroTitleNoAi,
          textAlign: TextAlign.center,
          style: LifeType.h1(context),
        ),
        const SizedBox(height: 8),
        Text(
          '"${l10n.onb2HeroQuote}"',
          textAlign: TextAlign.center,
          style: LifeType.aiVoice(
            context,
          ).copyWith(color: LifePalette.of(context).inkSecondary),
        ),
        const SizedBox(height: 26),
        _ProofRow(title: l10n.onb2Proof1T, desc: l10n.onb2Proof1D),
        _ProofRow(title: l10n.onb2Proof2T, desc: l10n.onb2Proof2D),
        if (watchAiAvailable(ref))
          _ProofRow(title: l10n.onb2Proof3T, desc: l10n.onb2Proof3D),
        const SizedBox(height: 22),
        // Medical disclaimer — ayrı kapı değil, vaade yedirilmiş onay satırı.
        Semantics(
          button: true,
          enabled: true,
          checked: _ack,
          child: GestureDetector(
            onTap: () => setState(() => _ack = !_ack),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: LifePalette.of(context).bgInset,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    _ack ? Icons.check_circle : Icons.radio_button_unchecked,
                    size: 18,
                    color: _ack
                        ? LifePalette.of(context).success
                        : LifePalette.of(context).inkTertiary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${l10n.onb2Disclaimer} — ${l10n.onb2DisclaimerAck}',
                      style: LifeType.caption(
                        context,
                      ).copyWith(fontSize: 12, height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        // 7.4 "telefonun yeter" anlatısı — akıllı saat/wearable şart
        // değil, cihazdaki veriler + elle giriş yeterli (kısa varyantı
        // health_screen'de HealthConnectCard'ın yanında tekrarlanır).
        Text(
          l10n.onboardingPhoneEnough,
          textAlign: TextAlign.center,
          style: LifeType.caption(
            context,
          ).copyWith(fontSize: 12, color: LifePalette.of(context).inkTertiary),
        ),
        const SizedBox(height: 18),
        // 10.4 aha-moment — "ilk 60 saniyede değer" kartı. ÖRNEK etiketli
        // çapraz-alan korelasyon; SAHTE kişisel içgörü değil (_AhaExampleCard
        // yapısal olarak etiketsiz render'ı imkansız kılar, bkz. tanımı).
        _AhaExampleCard(l10n: l10n),
      ],
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _primaryCta(l10n.onb2Start, _ack ? _acceptStart : null),
          // LIFE-142 PR3: yeni telefonda eski telefondan taşıma dosyası.
          TextButton(
            key: const ValueKey('onb2-transfer-entry'),
            onPressed: () => context.push('/onboarding/transfer'),
            child: Text(
              l10n.xferNewPhoneEntry,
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

  // ── 2/7 Niyet ──
  Widget _intentStep(AppLocalizations l10n) {
    final cards = <(OnboardingIntent, String, String)>[
      (OnboardingIntent.sleep, l10n.onb2IntentSleep, l10n.onb2IntentSleepD),
      (OnboardingIntent.energy, l10n.onb2IntentEnergy, l10n.onb2IntentEnergyD),
      (OnboardingIntent.money, l10n.onb2IntentMoney, l10n.onb2IntentMoneyD),
      (OnboardingIntent.focus, l10n.onb2IntentFocus, l10n.onb2IntentFocusD),
      (OnboardingIntent.habit, l10n.onb2IntentHabit, l10n.onb2IntentHabitD),
      (
        OnboardingIntent.balance,
        l10n.onb2IntentBalance,
        l10n.onb2IntentBalanceD,
      ),
    ];
    return _frame(
      stepLabel: '2 / 7',
      children: [
        Text(
          l10n.onb2IntentTitle,
          style: LifeType.h1(context).copyWith(fontSize: 32),
        ),
        const SizedBox(height: 8),
        Text(l10n.onb2IntentSub, style: LifeType.caption(context)),
        const SizedBox(height: 18),
        for (final (intent, title, sub) in cards)
          _IntentCard(
            key: ValueKey('onb2-intent-${intent.name}'),
            title: title,
            sub: sub,
            selected: _intent == intent,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _intent = intent);
            },
          ),
        const SizedBox(height: 18),
        Text(
          l10n.todayFocusOnbTitle,
          style: LifeType.body(context).copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 10),
        TodayFocusPicker(
          selected: _focusAreas,
          onChanged: (next) => setState(() => _focusAreas = next),
        ),
      ],
      footer: _footerRow(
        l10n.onb2SkipForNow,
        _finishEarly,
        l10n.onb2Continue,
        _intent == null ? null : () => _sleepIntent ? _go(2) : _seedAndShow(),
      ),
    );
  }

  // ── 3/7 Mikro-bağlam (uyku) ──
  Widget _contextStep(AppLocalizations l10n) {
    return _frame(
      stepLabel: '3 / 7 · ${l10n.onb2IntentSleep.toUpperCase()}',
      children: [
        Text(l10n.onb2ContextTitle, style: LifeType.h1(context)),
        const SizedBox(height: 8),
        Text(l10n.onb2ContextSub, style: LifeType.caption(context)),
        const SizedBox(height: 20),
        Text(
          l10n.onb2BedtimeQ,
          style: LifeType.body(
            context,
          ).copyWith(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: 10),
        _PillRow(
          options: [
            l10n.onb2BedBefore22,
            '23:00',
            '00:00',
            l10n.onb2BedAfter01,
          ],
          selected: _bedtime,
          onSelect: (v) => setState(() => _bedtime = v),
        ),
        const SizedBox(height: 18),
        Text(
          l10n.onb2WakeQ,
          style: LifeType.body(
            context,
          ).copyWith(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: 10),
        _PillRow(
          options: ['06:00', '07:00', '08:00', l10n.onb2WakeVariable],
          selected: _wake,
          onSelect: (v) => setState(() => _wake = v),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Text(
              l10n.onb2SleepTargetLabel,
              style: LifeType.body(
                context,
              ).copyWith(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            const Spacer(),
            Text(
              '${_sleepTarget.toStringAsFixed(1)} ${l10n.unitHourShort}',
              style: LifeType.numCaption(
                context,
              ).copyWith(color: LifePalette.of(context).accent),
            ),
          ],
        ),
        MergeSemantics(
          child: Semantics(
            label: l10n.onb2SleepTargetLabel,
            child: Slider(
              value: _sleepTarget,
              semanticFormatterCallback: (value) =>
                  '${value.toStringAsFixed(1)} ${l10n.settingsProfileUnitHours}',
              min: 6,
              max: 9,
              divisions: 6,
              activeColor: LifePalette.of(context).accent,
              inactiveColor: LifePalette.of(context).bgInset,
              onChanged: (v) => setState(() => _sleepTarget = v),
            ),
          ),
        ),
      ],
      footer: _footerRow(
        l10n.onb2SkipStep,
        _seedAndShow,
        l10n.onb2Continue,
        _seedAndShow,
      ),
    );
  }

  // ── 4/7 Twin kuruluyor ──
  Widget _seedStep(AppLocalizations l10n) {
    final intent = _intent ?? OnboardingIntent.balance;
    return _frame(
      stepLabel: '4 / 7',
      children: [
        // Doğum anı (Brief D): seed gerçekleşince sparse + ilk iplik.
        Center(
          child: Twin(
            state: _routineId != null ? TwinState.sparse : TwinState.empty,
            size: 96,
            threads: _routineId != null ? 1 : 0,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          l10n.onb2TwinForming,
          textAlign: TextAlign.center,
          style: LifeType.h1(context),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.onb2TwinFormingSub,
          textAlign: TextAlign.center,
          style: LifeType.caption(context),
        ),
        const SizedBox(height: 22),
        _SeedRow(
          done: _routineId != null,
          pending: _seeding,
          title: _routineName(l10n, intent),
          sub: l10n.onb2SeedRoutineSub,
        ),
        _SeedRow(
          done: true,
          title: l10n.onb2SeedTrackingT,
          sub: l10n.onb2SeedTrackingD,
        ),
        _SeedRow(
          done: false,
          title: l10n.onb2SeedInsightT,
          sub: l10n.onb2SeedInsightD,
        ),
      ],
      footer: _primaryCta(l10n.onb2Ready, _seeding ? null : () => _go(4)),
    );
  }

  // ── 5/7 İlk log = aha ──
  Widget _firstLogStep(AppLocalizations l10n) {
    return _frame(
      stepLabel: '5 / 7',
      children: [
        Text(l10n.onb2FirstTouchTitle, style: LifeType.h1(context)),
        const SizedBox(height: 8),
        Text(l10n.onb2FirstTouchSub, style: LifeType.caption(context)),
        const SizedBox(height: 26),
        Center(
          child: Column(
            children: [
              Text(
                l10n.onb2WaterCup,
                style: LifeType.body(
                  context,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.onb2WaterHint,
                style: LifeType.caption(
                  context,
                ).copyWith(color: LifePalette.of(context).inkTertiary),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 1; i <= 5; i++)
                    Semantics(
                      button: true,
                      enabled: !_savingWater && !_waterLogged,
                      selected: i == _cups,
                      label: l10n.onb2WaterCupSemantics(
                        l10n.water,
                        MaterialLocalizations.of(
                          context,
                        ).formatDecimal(i * 250),
                      ),
                      child: GestureDetector(
                        onTap: _savingWater || _waterLogged
                            ? null
                            : () {
                                HapticFeedback.lightImpact();
                                setState(() => _cups = i);
                              },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Icon(
                            i <= _cups
                                ? Icons.local_drink
                                : Icons.local_drink_outlined,
                            size: 34,
                            color: i <= _cups
                                ? LifePalette.of(context).domainHealth
                                : LifePalette.of(context).inkTertiary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        AnimatedOpacity(
          duration: const Duration(milliseconds: 200),
          opacity: _cups > 0 ? 1 : 0,
          child: Container(
            padding: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: LifePalette.of(context).accent,
                  width: 2,
                ),
              ),
            ),
            child: Text(
              '"${_waterLogged ? l10n.onb2WaterRecorded : l10n.onb2FirstLogCelebrate}"',
              style: LifeType.aiVoice(context),
            ),
          ),
        ),
      ],
      footer: _footerRow(
        l10n.onb2DoLater,
        _savingWater ? null : () => _go(5),
        l10n.onb2Continue,
        _cups > 0 && !_savingWater ? _logWaterAndContinue : null,
      ),
    );
  }

  // ── 6/7 Bildirim pre-prompt ──
  Widget _notifStep(AppLocalizations l10n) {
    return _frame(
      stepLabel: '6 / 7',
      children: [
        Text(l10n.onb2NotifTitle, style: LifeType.h1(context)),
        const SizedBox(height: 8),
        Text(l10n.onb2NotifSub, style: LifeType.caption(context)),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: LifePalette.of(context).bgElevated,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: LifePalette.of(context).line),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: LifePalette.of(context).accentSoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  'L',
                  style: LifeType.h2(context).copyWith(
                    fontSize: 16,
                    color: LifePalette.of(context).accent,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.onb2NotifPreviewApp,
                      style: LifeType.caption(context).copyWith(
                        fontWeight: FontWeight.w600,
                        color: LifePalette.of(context).inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${l10n.routineReminderTitle}\n'
                      '${l10n.routineReminderBodyCalm}',
                      style: LifeType.body(context).copyWith(fontSize: 13.5),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      OnboardingV2Seeder.reminderFor(
                        _intent ?? OnboardingIntent.balance,
                      ),
                      style: LifeType.caption(context).copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.onb2NotifFootnote,
          style: LifeType.caption(
            context,
          ).copyWith(fontSize: 12, color: LifePalette.of(context).inkTertiary),
        ),
        const SizedBox(height: 4),
        // 10.3 izin mikro-kopyası — her ayrı izin isteğinde kısa, bağlama
        // özel teyit (bu ekran bildirim izni istiyor).
        Text(
          l10n.privacyHookPermissionMicro,
          style: LifeType.caption(
            context,
          ).copyWith(fontSize: 12, color: LifePalette.of(context).inkTertiary),
        ),
      ],
      footer: _footerRow(
        l10n.onb2NotifDecline,
        _savingReminder ? null : () => _setReminder(enabled: false),
        l10n.onb2NotifAccept,
        _savingReminder ? null : () => _setReminder(enabled: true),
      ),
    );
  }

  // ── 7/7 Soft paywall ──
  Widget _paywallStep(AppLocalizations l10n) => ListenableBuilder(
    // L2-181: right after a sign-in the server's answer is open.
    listenable: ref.read(entitlementSignInCheckProvider),
    builder: (context, _) => _paywallStepBody(l10n),
  );

  Widget _paywallStepBody(AppLocalizations l10n) {
    // L2-181: while the server's answer for an account just signed in is
    // open, neither a right nor an offer is shown (the storage may still be
    // the account before).
    final check = ref.read(entitlementSignInCheckProvider);
    final phase = check.current;
    Widget startFooter() => Align(
      alignment: AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kLifeTouchTarget),
        child: _primaryButton(l10n.onb2Start, () => _complete()),
      ),
    );
    // The storage may still hold the account before: nothing of it is shown.
    ref.watch(appRefreshProvider);
    final tier = ref.watch(premiumServiceProvider).currentTier;
    final hasRight = tier == PremiumTier.plus || tier == PremiumTier.pro;
    if (check.storageMoving ||
        (!hasRight && phase == EntitlementCheckPhase.checking)) {
      return _frame(
        stepLabel: '7 / 7',
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.pw2CheckingAccount,
              key: const ValueKey('onb2-checking-account'),
              style: LifeType.h1(context),
            ),
          ),
        ],
        footer: startFooter(),
      );
    }
    // L2-181: whoever already has a right sees no offer, decided by the local
    // entitlement as on the purchase screen (L2-180), never by the store.
    if (hasRight) {
      return _frame(
        stepLabel: '7 / 7',
        children: [
          Text(
            tier == PremiumTier.plus
                ? l10n.onb2PlusActive
                : l10n.pw2AlreadyPremium,
            key: const ValueKey('onb2-has-right'),
            style: LifeType.h1(context),
          ),
        ],
        footer: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: kLifeTouchTarget),
            child: _primaryButton(l10n.onb2Start, () => _complete()),
          ),
        ),
      );
    }
    if (phase == EntitlementCheckPhase.failed) {
      // Nothing offered to someone who may already hold a right; said, with
      // a way to ask again.
      return _frame(
        stepLabel: '7 / 7',
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.pw2CheckFailed,
              key: const ValueKey('onb2-check-failed'),
              style: LifeType.body(context),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            key: const ValueKey('onb2-check-retry'),
            onPressed: check.retry,
            style: TextButton.styleFrom(
              minimumSize: const Size(kLifeTouchTarget, kLifeTouchTarget),
            ),
            child: Text(l10n.retry),
          ),
        ],
        footer: startFooter(),
      );
    }
    final products = ref.watch(subscriptionProductsProvider);
    // v2 P1-1 (adversarial tur 2026-07-29): burası `tier == pro` ile İLK
    // ürünü alıyordu — L-077'nin paywall'da öldürdüğü desenin AYNISI, altıncı
    // halka. `loadProducts` tier içinde YILLIĞI öne sıralıyor; yıllık SKU
    // açıldığı gün bu kart "₺1.199,99" gösterip periyot yazmıyor, iki dokunuş
    // sonraki paywall ise "₺149,99/ay" diyordu — aynı planın iki ekranda iki
    // fiyatı. Onboarding'de kasıtlı olarak AYLIK gösterilir (giriş fiyatı).
    final pro = products.value
        ?.where(
          (p) =>
              SubscriptionService.isNewSaleProductId(p.id) &&
              p.tier == SubscriptionTier.pro &&
              p.period == SubscriptionPeriod.monthly,
        )
        .firstOrNull;
    return _frame(
      stepLabel: '7 / 7',
      children: [
        Text(l10n.onb2PaywallTitle, style: LifeType.h1(context)),
        const SizedBox(height: 8),
        Text(l10n.onb2PaywallSub, style: LifeType.caption(context)),
        const SizedBox(height: 20),
        _MiniPlanCard(
          // YENİ-69 (a): plan adı "Free" her dilde çevrilir; "Premium"
          // marka olarak İngilizce kalır.
          name: l10n.miscPaywallFree,
          price: l10n.miscPaywallFree,
          features: l10n.onb2FreeFeatures,
          highlighted: false,
        ),
        const SizedBox(height: 10),
        _MiniPlanCard(
          name: 'Premium',
          // Fiyat YALNIZCA mağazadan (3.1.2); yoksa "—".
          price: pro?.price ?? '—',
          features: watchAiAvailable(ref)
              ? l10n.onb2ProFeatures
              : l10n.onb2ProFeaturesNoAi,
          highlighted: true,
        ),
      ],
      footer: _footerRow(
        l10n.onb2ContinueFree,
        () => _complete(),
        l10n.onb2TryPro,
        () => _complete(openPaywall: true),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────
// Komponentler (Brief A envanteri)
// ─────────────────────────────────────────────────────────────────────

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.total, required this.current});
  final int total;
  final int current;

  @override
  Widget build(BuildContext context) =>
      LifeBar(value: (current + 1) / total, animate: true);
}

class _ProofRow extends StatelessWidget {
  const _ProofRow({required this.title, required this.desc});
  final String title;
  final String desc;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              title,
              style: LifeType.body(context).copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: LifePalette.of(context).accent,
              ),
            ),
          ),
          Expanded(
            child: Text(
              desc,
              style: LifeType.caption(context).copyWith(height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}

/// 10.4 "ilk 60 saniyede değer" kartı — ÖRNEK çapraz-alan korelasyon.
///
/// Dürüstlük sözleşmesi: bu henüz kullanıcının GERÇEK verisi değil, bir
/// örnek. [AiCard.roleTag] (ÖRNEK İÇGÖRÜ etiketi) ve [AiCard.body] (örnek
/// içgörü metni) AYNI [AiCard] çağrısında, birbirinden ayrılamaz şekilde
/// verilir — kod yolunda etiketsiz içgörü render eden bir dal YOKTUR.
/// Altındaki alt metin ("2 hafta veri girince...") örnekliği bir kez daha
/// açıkça belirtir. Kilit testi: `onboarding_v2_screen_test.dart`.
class _AhaExampleCard extends StatelessWidget {
  const _AhaExampleCard({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AiCard(
          roleTag: l10n.onboardingAhaExampleTag,
          body: l10n.onboardingAhaExampleInsight,
        ),
        const SizedBox(height: 6),
        Text(
          l10n.onboardingAhaExampleSubtitle,
          style: LifeType.caption(
            context,
          ).copyWith(fontSize: 12, color: LifePalette.of(context).inkTertiary),
        ),
      ],
    );
  }
}

class _IntentCard extends StatelessWidget {
  const _IntentCard({
    super.key,
    required this.title,
    required this.sub,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final String sub;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: selected
                ? LifePalette.of(context).bgElevated
                : LifePalette.of(context).bgPrimary,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? LifePalette.of(context).accent
                  : LifePalette.of(context).line,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected
                      ? LifePalette.of(context).accent
                      : LifePalette.of(context).line,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: LifeType.body(
                        context,
                      ).copyWith(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      sub,
                      style: LifeType.caption(context).copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillRow extends StatelessWidget {
  const _PillRow({
    required this.options,
    required this.selected,
    required this.onSelect,
  });
  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in options)
          Semantics(
            button: true,
            enabled: true,
            selected: selected == o,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onSelect(o);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: selected == o
                      ? LifePalette.of(context).accentSoft
                      : LifePalette.of(context).bgInset,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: selected == o
                        ? LifePalette.of(context).accent
                        : LifePalette.of(context).line,
                  ),
                ),
                child: Text(
                  o,
                  style: LifeType.body(context).copyWith(fontSize: 13),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SeedRow extends StatelessWidget {
  const _SeedRow({
    required this.done,
    required this.title,
    required this.sub,
    this.pending = false,
  });
  final bool done;
  final bool pending;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (pending)
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: LifePalette.of(context).accent,
              ),
            )
          else
            Icon(
              done ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 18,
              color: done
                  ? LifePalette.of(context).success
                  : LifePalette.of(context).inkTertiary,
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: LifeType.body(
                    context,
                  ).copyWith(fontSize: 14.5, fontWeight: FontWeight.w600),
                ),
                Text(
                  sub,
                  style: LifeType.caption(context).copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniPlanCard extends StatelessWidget {
  const _MiniPlanCard({
    required this.name,
    required this.price,
    required this.features,
    required this.highlighted,
  });
  final String name;
  final String price;
  final String features;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlighted
            ? LifePalette.of(context).bgElevated
            : LifePalette.of(context).bgPrimary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlighted
              ? LifePalette.of(context).accent
              : LifePalette.of(context).line,
          width: highlighted ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(name, style: LifeType.h2(context).copyWith(fontSize: 16)),
              const Spacer(),
              Text(
                price,
                style: LifeType.numCaption(
                  context,
                ).copyWith(color: LifePalette.of(context).accent),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            features,
            style: LifeType.caption(
              context,
            ).copyWith(fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }
}

/// Onboarding'in rutin okuması için ince takma ad — testlerde override
/// kolaylığı (gerçek provider routine_repository.dart'ta).
final routineRepositoryProviderForOnb = routineRepositoryProvider;
