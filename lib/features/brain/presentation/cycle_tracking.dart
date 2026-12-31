// lib/features/cycle/presentation/cycle_tracking.dart
//
// Regl / Döngü Takibi — opt-in, gizlilik-önce.
// Tüm veri cihazda kalır. Hiçbir renk/ölçü/font hardcoded değildir —
// hepsi LifeTokens / LifeType üzerinden gelir.
//
// Koşullu mantık:
//   • cycleProfileProvider == null  → opt-in YOK → modülü tamamen GİZLE
//     (kapı sorusunu yalnız kullanıcı açıkça etkinleştirmek isterse göster).
//   • profil var                     → faz durum kartı.
//
// İçerik:
//   • CycleSection      — yerleştirilecek tek giriş noktası (akıllı sarmalayıcı).
//   • CycleOptInCard    — kapı sorusu (Evet / Hayır / Atla).
//   • CycleSetupForm    — kurulum formu.
//   • CycleStatusCard   — kurulduktan sonra faz kartı.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/presentation/brain_privacy_boundary.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/domain/compute/cycle_sync.dart';
import 'package:lifeos/features/brain/cycle_brain_controller.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Sabitler
// ─────────────────────────────────────────────────────────────────────────────

const int _kMinCycle = 21;
const int _kMaxCycle = 40;
const int _kDefaultCycle = 28;

const List<String> _kRegularity = <String>['düzenli', 'düzensiz'];

const List<String> _kStatusOptions = <String>[
  'gebelik',
  'emzirme',
  'doğum kontrolü',
  'perimenopoz',
];

/// Faz başına kısa, yargılamayan açıklama — yerelleştirilmiş, render anında.
String _phaseBlurb(BuildContext context, CyclePhase phase) {
  final l10n = AppLocalizations.of(context)!;
  switch (phase) {
    case CyclePhase.menstrual:
      return l10n.brainCyclePhaseBlurbMenstrual;
    case CyclePhase.follicular:
      return l10n.brainCyclePhaseBlurbFollicular;
    case CyclePhase.ovulation:
      return l10n.brainCyclePhaseBlurbOvulation;
    case CyclePhase.luteal:
      return l10n.brainCyclePhaseBlurbLuteal;
  }
}

/// Faz GÖRÜNTÜ adı — kimlik her zaman [CyclePhase] enum'undan gelir (bkz.
/// cycle_brain_controller.dart'taki `tr` getter'ı — o SAKLAMA/Cell.data
/// içindir, buraya DOKUNULMADI). Burada yalnız render metni üretilir; hiçbir
/// yerde string-eşleşmeli karşılaştırma YOK — bu yüzden EN/AR/JA dahil her
/// dilde doğru başlık + faz şeridi highlight'ı garantidir (P1-2 fix).
String _phaseLabel(BuildContext context, CyclePhase phase) {
  final l10n = AppLocalizations.of(context)!;
  switch (phase) {
    case CyclePhase.menstrual:
      return l10n.brainCyclePhaseMenstrual;
    case CyclePhase.follicular:
      return l10n.brainCyclePhaseFollicular;
    case CyclePhase.ovulation:
      return l10n.brainCyclePhaseOvulation;
    case CyclePhase.luteal:
      return l10n.brainCyclePhaseLuteal;
  }
}

// ── KN5: görüntü etiketleri l10n'dan, SAKLANAN değer değişmez ────────────────
//
// `_kRegularity`/`_kStatusOptions` içindeki değerler hem UI seçenek anahtarı
// HEM DE `CycleProfile.regularity`/`status` alanına yazılıp beyin hücresine
// (Cell.data) öylece kaydedilen ham değerdir. Kayıtlı formatı değiştirmek
// (ör. makine-anahtarına çevirmek) mevcut kullanıcıların hücrelerini
// sessizce bozardı — bu yüzden anahtarlar AYNEN kalır; yalnız render anında
// yerelleştirilmiş metne çevrilir. Tanınmayan/eski bir değer gelirse (asla
// veri kaybetmemek için) ham metin aynen gösterilir.

String _regularityLabel(BuildContext context, String key) {
  final l10n = AppLocalizations.of(context)!;
  switch (key) {
    case 'düzenli':
      return l10n.brainCycleRegularityRegular;
    case 'düzensiz':
      return l10n.brainCycleRegularityIrregular;
    default:
      return key;
  }
}

String _statusLabel(BuildContext context, String key) {
  final l10n = AppLocalizations.of(context)!;
  switch (key) {
    case 'gebelik':
      return l10n.brainCycleStatusPregnancy;
    case 'emzirme':
      return l10n.brainCycleStatusBreastfeeding;
    case 'doğum kontrolü':
      return l10n.brainCycleStatusBirthControl;
    case 'perimenopoz':
      return l10n.brainCycleStatusPerimenopause;
    default:
      return key;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Tek giriş noktası: CycleSection
//
// `enabled`, kullanıcının cinsiyet/kimlik tercihine göre bu modülün UYGUN olup
// olmadığını üst katmandan alır. Uygun değilse HİÇBİR ŞEY çizilmez.
// ─────────────────────────────────────────────────────────────────────────────

class CycleSection extends ConsumerWidget {
  const CycleSection({super.key, this.enabled = true});

  /// Profil/kimlik bu modüle uygun değilse `false` geç → hiçbir şey gösterme.
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!enabled) return const SizedBox.shrink();

    final AsyncValue<CycleProfile?> profile = ref.watch(cycleProfileProvider);

    return profile.when(
      loading: () => const _CycleShell(child: _CycleLoading()),
      error: (_, _) => const SizedBox.shrink(), // sessizce gizle
      data: (CycleProfile? prof) {
        if (prof != null) {
          return _CycleShell(child: CycleStatusCard(profile: prof));
        }
        // Opt-in YOK. Kapı sorusunu yalnız kullanıcı açtıysa göster;
        // varsayılan: tamamen gizli.
        final bool gateOpen = ref.watch(_gateOpenProvider);
        if (!gateOpen) return const SizedBox.shrink();

        final bool formOpen = ref.watch(_formOpenProvider);
        return _CycleShell(
          child: formOpen ? const CycleSetupForm() : const CycleOptInCard(),
        );
      },
    );
  }
}

/// Modülü dışarıdan etkinleştirmek için (ör. Ayarlar → "Döngü takibini aç").
final cycleGateOpenController = _gateOpenProvider;

final _gateOpenProvider = StateProvider<bool>((ref) {
  ref.watch(brainSessionProvider);
  return false;
});
final _formOpenProvider = StateProvider.autoDispose<bool>((ref) {
  ref.watch(brainSessionProvider);
  return false;
});

// ── ortak yüzey ──────────────────────────────────────────────────────────────

class _CycleShell extends StatelessWidget {
  const _CycleShell({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(LifeTokens.space5),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: child,
    );
  }
}

class _CycleLoading extends StatelessWidget {
  const _CycleLoading();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: LifeTokens.space5),
      child: Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 1) Kapı sorusu — CycleOptInCard
// ─────────────────────────────────────────────────────────────────────────────

class CycleOptInCard extends ConsumerWidget {
  const CycleOptInCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          AppLocalizations.of(context)!.brainCycleOptInQuestion,
          style: LifeType.h2(context),
        ),
        const SizedBox(height: LifeTokens.space3),

        // Gizlilik cümlesi — AiCard ile yumuşak, vurgulu.
        AiCard(body: AppLocalizations.of(context)!.brainCycleOptInPrivacy),
        const SizedBox(height: LifeTokens.space4),

        // Evet / Hayır / Atla
        LifeButton.accent(
          label: AppLocalizations.of(context)!.brainCycleOptInYes,
          onPressed: () => ref.read(_formOpenProvider.notifier).state = true,
        ),
        const SizedBox(height: LifeTokens.space2),
        Row(
          children: <Widget>[
            Expanded(
              child: LifeButton.ghost(
                label: AppLocalizations.of(context)!.brainCycleOptInNo,
                onPressed: () => _dismiss(ref),
              ),
            ),
            const SizedBox(width: LifeTokens.space2),
            Expanded(
              child: LifeButton.ghost(
                label: AppLocalizations.of(context)!.brainCycleOptInSkip,
                onPressed: () => _dismiss(ref),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _dismiss(WidgetRef ref) {
    // Modülü tekrar gizle. Opt-in yapılmadı → hiçbir veri yazılmaz.
    ref.read(_formOpenProvider.notifier).state = false;
    ref.read(_gateOpenProvider.notifier).state = false;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 2) Kurulum formu — CycleSetupForm
// ─────────────────────────────────────────────────────────────────────────────

class CycleSetupForm extends ConsumerStatefulWidget {
  const CycleSetupForm({super.key, this.initial});

  /// Düzenleme modunda mevcut profil; null ise yeni kurulum.
  final CycleProfile? initial;

  @override
  ConsumerState<CycleSetupForm> createState() => _CycleSetupFormState();
}

class _CycleSetupFormState extends ConsumerState<CycleSetupForm> {
  late final BrainSession _initialSession;

  @override
  void initState() {
    super.initState();
    _initialSession = ref.read(brainSessionProvider);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(brainSessionProvider);
    // A still-open edit sheet must never rehydrate its old constructor value.
    return BrainPrivacyBoundary(
      child: _CycleSetupBody(
        initial: _initialSession.isCurrent ? widget.initial : null,
      ),
    );
  }
}

class _CycleSetupBody extends ConsumerStatefulWidget {
  const _CycleSetupBody({this.initial});
  final CycleProfile? initial;

  @override
  ConsumerState<_CycleSetupBody> createState() => _CycleSetupBodyState();
}

class _CycleSetupBodyState extends ConsumerState<_CycleSetupBody>
    with BrainPrivateState {
  late int _cycleLength;
  late DateTime _lastStart;
  late String _regularity;
  String? _status;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final CycleProfile? init = widget.initial;
    _cycleLength = init?.cycleLength ?? _kDefaultCycle;
    _lastStart =
        init?.lastPeriodStart ??
        DateTime.now().subtract(const Duration(days: 1));
    _regularity = init?.regularity ?? _kRegularity.first;
    _status = init?.status;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          AppLocalizations.of(context)!.brainCycleSetupTitle,
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: LifeTokens.space4),

        // Ortalama döngü uzunluğu
        Text(
          AppLocalizations.of(context)!.brainCycleAvgLength,
          style: LifeType.caption(context),
        ),
        const SizedBox(height: LifeTokens.space2),
        _CycleStepper(
          value: _cycleLength,
          min: _kMinCycle,
          max: _kMaxCycle,
          onChanged: (int v) => setState(() => _cycleLength = v),
        ),

        const SizedBox(height: LifeTokens.space4),

        // Son adet başlangıcı
        Text(
          AppLocalizations.of(context)!.brainCycleLastPeriodStart,
          style: LifeType.caption(context),
        ),
        const SizedBox(height: LifeTokens.space2),
        _DateField(value: _lastStart, onTap: _pickDate),

        // Sağlık verisinden senkron — yalnız DÜZENLEME modunda (zaten
        // kurulu bir profil varken). Yeni kurulumda henüz güncellenecek
        // bir çapa olmadığı için gösterilmez.
        if (widget.initial != null) ...<Widget>[
          const SizedBox(height: LifeTokens.space3),
          _HealthSyncRow(
            profile: widget.initial!,
            onSynced: (DateTime d) => setState(() => _lastStart = d),
          ),
        ],

        const SizedBox(height: LifeTokens.space4),

        // Düzenlilik (tek-seçim)
        Text(
          AppLocalizations.of(context)!.brainCycleRegularityLabel,
          style: LifeType.caption(context),
        ),
        const SizedBox(height: LifeTokens.space2),
        Wrap(
          spacing: LifeTokens.space2,
          children: <Widget>[
            for (final String r in _kRegularity)
              ChipAtom(
                label: _regularityLabel(context, r),
                accent: _regularity == r,
                onTap: () => setState(() => _regularity = r),
              ),
          ],
        ),

        const SizedBox(height: LifeTokens.space4),

        // Durum (opsiyonel, tek-seçim, atlanabilir)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              AppLocalizations.of(context)!.brainCycleStatusOptional,
              style: LifeType.caption(context),
            ),
            if (_status != null)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _status = null),
                child: Text(
                  AppLocalizations.of(context)!.brainCycleClear,
                  style: LifeType.caption(
                    context,
                  ).copyWith(color: LifePalette.of(context).accent),
                ),
              ),
          ],
        ),
        const SizedBox(height: LifeTokens.space2),
        Wrap(
          spacing: LifeTokens.space2,
          runSpacing: LifeTokens.space2,
          children: <Widget>[
            for (final String s in _kStatusOptions)
              ChipAtom(
                label: _statusLabel(context, s),
                accent: _status == s,
                onTap: () =>
                    setState(() => _status = (_status == s) ? null : s),
              ),
          ],
        ),

        const SizedBox(height: LifeTokens.space5),

        LifeButton.accent(
          label: _submitting
              ? AppLocalizations.of(context)!.brainCycleSaving
              : AppLocalizations.of(context)!.brainCycleSave,
          onPressed: _submitting ? null : _submit,
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    if (!brainIsCurrent) return;
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _lastStart,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now, // gelecekte olamaz
      builder: (context, child) => Consumer(
        builder: (context, ref, _) {
          ref.watch(brainSessionProvider);
          return brainIsCurrent ? child! : const SizedBox.shrink();
        },
      ),
    );
    if (brainIsCurrent && picked != null) setState(() => _lastStart = picked);
  }

  Future<void> _submit() async {
    if (_submitting || !brainIsCurrent) return;
    setState(() => _submitting = true);
    try {
      await ref
          .read(cycleBrainControllerProvider)
          .submit(
            CycleProfile(
              cycleLength: _cycleLength,
              lastPeriodStart: _lastStart,
              regularity: _regularity,
              status: _status,
            ),
          );
      if (!brainIsCurrent) return;
      ref.invalidate(cycleProfileProvider);
      ref.read(_formOpenProvider.notifier).state = false;
    } on HealthValueNotAllowed {
      // Told already; the form stays.
    } catch (e) {
      // Sessizce başarısız olmak yerine kullanıcıyı bilgilendir.
      if (mounted && brainIsCurrent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.brainCycleSaveFailed),
          ),
        );
      }
    } finally {
      if (brainIsCurrent) setState(() => _submitting = false);
    }
  }
}

// ── stepper ──────────────────────────────────────────────────────────────────

class _CycleStepper extends StatelessWidget {
  const _CycleStepper({
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: LifeTokens.space4,
        vertical: LifeTokens.space2,
      ),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgPrimary,
        borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          _StepperButton(
            label: '−',
            onTap: value > min ? () => onChanged(value - 1) : null,
          ),
          Text(
            AppLocalizations.of(context)!.brainCycleStepperDays(value),
            style: LifeType.h2(context),
          ),
          _StepperButton(
            label: '+',
            onTap: value < max ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onTap != null;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: Text(
            label,
            style: LifeType.h2(context).copyWith(
              color: enabled
                  ? LifePalette.of(context).inkPrimary
                  : LifePalette.of(context).inkTertiary,
            ),
          ),
        ),
      ),
    );
  }
}

// ── tarih alanı ──────────────────────────────────────────────────────────────

class _DateField extends StatelessWidget {
  const _DateField({required this.value, required this.onTap});
  final DateTime value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: LifeTokens.space4,
          vertical: LifeTokens.space3,
        ),
        decoration: BoxDecoration(
          color: LifePalette.of(context).bgPrimary,
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          border: Border.all(color: LifePalette.of(context).line),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(_format(value), style: LifeType.body(context)),
            Text(
              AppLocalizations.of(context)!.brainCycleChange,
              style: LifeType.caption(
                context,
              ).copyWith(color: LifePalette.of(context).accent),
            ),
          ],
        ),
      ),
    );
  }

  String _format(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
}

// ─────────────────────────────────────────────────────────────────────────────
// 3) Durum kartı — CycleStatusCard
// ─────────────────────────────────────────────────────────────────────────────

class CycleStatusCard extends ConsumerWidget {
  const CycleStatusCard({super.key, required this.profile});
  final CycleProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(brainSessionProvider);
    final CyclePhase phase = CycleBrainController.phaseOn(
      profile,
      ref.watch(appDayProvider),
    );
    final String label = _phaseLabel(context, phase);
    final String blurb = _phaseBlurb(context, phase);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Text(
              AppLocalizations.of(context)!.brainCycleTodaysPhase,
              style: LifeType.sectionLabel(context),
            ),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                if (session.isCurrent) _edit(context, session);
              },
              child: Text(
                AppLocalizations.of(context)!.brainCycleEdit,
                style: LifeType.caption(
                  context,
                ).copyWith(color: LifePalette.of(context).accent),
              ),
            ),
          ],
        ),
        const SizedBox(height: LifeTokens.space3),

        // Faz başlığı + nokta göstergesi
        Row(
          children: <Widget>[
            _PhaseDot(phase: phase),
            const SizedBox(width: LifeTokens.space3),
            Text(label, style: LifeType.h1(context)),
          ],
        ),
        if (blurb.isNotEmpty) ...<Widget>[
          const SizedBox(height: LifeTokens.space2),
          Text(blurb, style: LifeType.body(context)),
        ],

        const SizedBox(height: LifeTokens.space4),

        // 4-faz şeridi (bugünkü vurgulu) — kimlik enum, etiket l10n.
        _PhaseStrip(active: phase),

        const SizedBox(height: LifeTokens.space4),

        MetricRow(
          label: AppLocalizations.of(context)!.brainCycleLengthRow,
          value: AppLocalizations.of(
            context,
          )!.brainCycleLengthDaysValue(profile.cycleLength),
        ),
        const SizedBox(height: LifeTokens.space2),
        MetricRow(
          label: AppLocalizations.of(context)!.brainCycleRegularityLabel,
          value: _regularityLabel(context, profile.regularity),
        ),
        if (profile.status != null) ...<Widget>[
          const SizedBox(height: LifeTokens.space2),
          MetricRow(
            label: AppLocalizations.of(context)!.brainCycleStatusRow,
            value: _statusLabel(context, profile.status!),
          ),
        ],

        const SizedBox(height: LifeTokens.space4),
        _HealthSyncRow(profile: profile),
      ],
    );
  }

  void _edit(BuildContext context, BrainSession session) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: LifePalette.of(context).bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(LifeTokens.radiusCard),
        ),
      ),
      builder: (_) => Consumer(
        builder: (context, ref, _) {
          ref.watch(brainSessionProvider);
          if (!session.isCurrent) return const SizedBox.shrink();
          return Padding(
            padding: EdgeInsets.only(
              left: LifeTokens.space5,
              right: LifeTokens.space5,
              top: LifeTokens.space5,
              bottom:
                  MediaQuery.of(context).viewInsets.bottom + LifeTokens.space5,
            ),
            child: SingleChildScrollView(
              child: CycleSetupForm(initial: profile),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Sağlık verisinden senkron — HealthKit/Health Connect menstruation-flow
// (K18(a)). Yalnız KULLANICI ONAYLI: dokununca izin iste → son 90 günün
// verisini çek → saf [latestPeriodStart] ile son dönem başlangıcını bul →
// bulunan tarihi dialog'da göster → onaylanırsa profili yeniden tohumla.
// Sessiz yazım YOK — her adım kullanıcıya görünür ve durdurulabilir.
// ─────────────────────────────────────────────────────────────────────────────

class _HealthSyncRow extends ConsumerStatefulWidget {
  const _HealthSyncRow({required this.profile, this.onSynced});

  /// Yeniden tohumlarken korunacak mevcut profil (cycleLength/regularity/
  /// status buradan gelir — yalnız lastPeriodStart değişir). Yalnız
  /// [onSynced] null İKEN (StatusCard yolu) doğrudan submit için kullanılır.
  final CycleProfile profile;

  /// Verilirse (CycleSetupForm düzenleme modu) bu widget SUBMIT ETMEZ —
  /// yalnız bulunan tarihi bu geri çağrıyla forma bildirir; kayıt kullanıcının
  /// "Kaydet" butonuyla, formun GÜNCEL (kullanıcının o an düzenlediği)
  /// alanlarıyla gerçekleşir. Böylece form'daki taze cycleLength/regularity/
  /// status değerleri, burada elde tutulan bayat [profile] anlık görüntüsüyle
  /// sessizce ezilmez (P2-2 fix). null bırakılırsa (CycleStatusCard yolu, form
  /// yok) [profile] zaten güncel kayıtlı profildir → doğrudan submit edilir.
  final ValueChanged<DateTime>? onSynced;

  @override
  ConsumerState<_HealthSyncRow> createState() => _HealthSyncRowState();
}

class _HealthSyncRowState extends ConsumerState<_HealthSyncRow>
    with BrainPrivateState {
  bool _busy = false;

  String _format(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';

  void _showSnack(String message) {
    if (!brainIsCurrent) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _sync() async {
    if (_busy || !brainIsCurrent) return;
    setState(() => _busy = true);
    try {
      final AppLocalizations l10n = AppLocalizations.of(context)!;
      final service = ref.read(healthPlatformServiceProvider);

      final bool granted = await service.requestMenstruationPermission();
      if (!brainIsCurrent) return;
      if (!granted) {
        _showSnack(l10n.brainCycleSyncDenied);
        return;
      }

      final DateTime now = DateTime.now();
      final List<DateTime> days = await service.fetchMenstruationDays(
        now.subtract(const Duration(days: 90)),
        now,
      );
      if (!brainIsCurrent) return;
      final DateTime? found = latestPeriodStart(days);

      if (found == null) {
        _showSnack(l10n.brainCycleSyncNoData);
        return;
      }

      if (!mounted || !brainIsCurrent) return;
      final bool? confirmed = await showDialog<bool>(
        context: context,
        builder: (BuildContext dialogContext) => Consumer(
          builder: (context, ref, _) {
            ref.watch(brainSessionProvider);
            if (!brainIsCurrent) return const SizedBox.shrink();
            return AlertDialog(
              title: Text(l10n.brainCycleSyncDialogTitle),
              content: Text(l10n.brainCycleSyncDialogBody(_format(found))),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(l10n.brainCycleSyncDialogCancel),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: Text(l10n.brainCycleSyncDialogConfirm),
                ),
              ],
            );
          },
        ),
      );
      if (!brainIsCurrent || confirmed != true) return;

      if (widget.onSynced != null) {
        // Düzenleme formu bağlamı: formun CANLI state'i (kullanıcı
        // cycleLength/regularity/status'u değiştirmiş olabilir) burada
        // yoktur — o yüzden burada SUBMIT ETMEYİZ (P2-2). Yalnız bulunan
        // tarihi forma bildiririz; gerçek kayıt kullanıcının "Kaydet"
        // butonuyla, formun güncel alanlarıyla olur.
        widget.onSynced!(found);
      } else {
        // StatusCard (form dışı) yolu: gösterilen profil zaten güncel
        // kayıtlı profildir → doğrudan yeniden tohumlamak doğrudur.
        await ref
            .read(cycleBrainControllerProvider)
            .submit(
              CycleProfile(
                cycleLength: widget.profile.cycleLength,
                lastPeriodStart: found,
                regularity: widget.profile.regularity,
                status: widget.profile.status,
              ),
            );
        if (!brainIsCurrent) return;
        ref.invalidate(cycleProfileProvider);
      }
    } on HealthValueNotAllowed {
      // Told already; the saved cycle stays as it was.
    } finally {
      if (brainIsCurrent) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(brainSessionProvider);
    if (!brainIsCurrent) return const SizedBox.shrink();
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _busy ? null : _sync,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (_busy)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Icon(
                  Icons.sync,
                  size: 16,
                  color: LifePalette.of(context).accent,
                ),
              const SizedBox(width: LifeTokens.space2),
              Text(
                l10n.brainCycleSyncAction,
                style: LifeType.caption(
                  context,
                ).copyWith(color: LifePalette.of(context).accent),
              ),
            ],
          ),
        ),
        const SizedBox(height: LifeTokens.space1),
        Text(
          l10n.brainCycleSyncPrivacyNote,
          style: LifeType.numCaption(
            context,
          ).copyWith(color: LifePalette.of(context).inkTertiary),
        ),
      ],
    );
  }
}

class _PhaseDot extends StatelessWidget {
  const _PhaseDot({required this.phase});
  final CyclePhase phase;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: _phaseColor(context, phase),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _PhaseStrip extends StatelessWidget {
  const _PhaseStrip({required this.active});
  final CyclePhase active;

  // Kimlik enum sırası (görüntü metni [_phaseLabel] ile render anında
  // üretilir) — string-eşleşmeli karşılaştırma YOK (P1-2 fix: eskiden
  // sabit Türkçe string'lerle karşılaştırılıyordu, lokalize edilseydi
  // sessizce bozulurdu).
  static const List<CyclePhase> _order = <CyclePhase>[
    CyclePhase.menstrual,
    CyclePhase.follicular,
    CyclePhase.ovulation,
    CyclePhase.luteal,
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < _order.length; i++) ...<Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: _order[i] == active
                        ? _phaseColor(context, _order[i])
                        : LifePalette.of(context).bgInset,
                    borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
                  ),
                ),
                const SizedBox(height: LifeTokens.space1),
                Text(
                  _phaseLabel(context, _order[i]),
                  style: LifeType.numCaption(context).copyWith(
                    color: _order[i] == active
                        ? LifePalette.of(context).inkPrimary
                        : LifePalette.of(context).inkTertiary,
                  ),
                ),
              ],
            ),
          ),
          if (i < _order.length - 1) const SizedBox(width: LifeTokens.space2),
        ],
      ],
    );
  }
}

/// Faz tonları — paletten türetilir, yeni renk icat edilmez. Kimlik enum
/// üzerinden (string değil) — lokalize etiketle asla eşleştirilmez.
Color _phaseColor(BuildContext context, CyclePhase phase) {
  switch (phase) {
    case CyclePhase.menstrual:
      return LifePalette.of(context).danger; // restrained red
    case CyclePhase.follicular:
      return LifePalette.of(context).success; // sage
    case CyclePhase.ovulation:
      return LifePalette.of(context).accent; // terracotta
    case CyclePhase.luteal:
      return LifePalette.of(context).warning; // amber
  }
}
