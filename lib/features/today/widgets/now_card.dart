import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/brain/presentation/mood_checkin.dart';
import 'package:lifeos/features/brain/routine_brain_sync.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';

/// Brief B — "şimdi kartı": "Şu an ne yapmalıyım?" 3 saniyede okunur.
///
/// Kural seti (spec):
///  1. Hatırlatma saati ≤2 sa içinde olan rutin → rutin kartı
///  2. Saat ≥21 → Z-Raporu kartı (koyu varyant)
///  3. Mood bugün loglanmadıysa + öğle/öğleden sonra → mood check-in
///  4. Bekleyen rutin varsa → rutin kartı ("bugün" etiketiyle)
///  5. Hepsi bitti + akşam değil → "Bugün tamam · sadece nabzı izle"
/// AI koç cümlesi HER ZAMAN kartın alt satırı — ayrı kart değil.
class NowCard extends ConsumerStatefulWidget {
  const NowCard({super.key, required this.coachLine});

  final String coachLine;

  /// Fresh-start etkisi (Dai/Milkman/Riis 2014; v2 L2.3): zamansal dönüm
  /// noktaları — hafta/ay başı — hedef-başlatma davranışını ölçülebilir
  /// artırır. Yalnız Pazartesi veya ayın 1'i "temiz sayfa" günüdür.
  static bool isFreshStartDay(DateTime d) =>
      d.day == 1 || d.weekday == DateTime.monday;

  @override
  ConsumerState<NowCard> createState() => _NowCardState();
}

class _NowCardState extends ConsumerState<NowCard> {
  /// Oturum içi erteleme — "Ertele"/"Yarın" kalıcı state istemez (spec:
  /// dark pattern yok; yarın kart zaten bağlama göre yeniden kurulur).
  final Set<String> _snoozedRoutineIds = {};
  bool _eveningDismissed = false;
  bool _freshStartDismissed = false;
  bool _completing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final routinesAsync = ref.watch(activeRoutinesProvider);
    final moodToday = ref.watch(moodTodayProvider);
    // The evening card is the Z-Report invitation (online AI).
    final aiAvailable = watchAiAvailable(ref);

    final routines = routinesAsync.value ?? const <Routine>[];
    final pending = routines
        .where((r) => !_snoozedRoutineIds.contains(r.id))
        .toList();

    final now = ref.read(clockProvider).now();
    final timed = _dueWithin2h(pending, now);
    final moodLogged = !moodToday.isLoading && moodToday.value != null;

    // ── Kural sırası ──
    if (timed != null) {
      return _routineCard(l10n, timed, timeLabel: _reminderOf(timed));
    }
    if (now.hour >= 21 && !_eveningDismissed && aiAvailable) {
      return _eveningCard(l10n);
    }
    // Fresh-start daveti: yalnız hafta/ay başı SABAHI, acil iş yokken;
    // tek dokunuşla reddedilebilir (nazik öneri, dayatma değil).
    if (NowCard.isFreshStartDay(now) &&
        now.hour < 12 &&
        !_freshStartDismissed) {
      return _freshStartCard(l10n, monthStart: now.day == 1);
    }
    if (!moodLogged && now.hour >= 11) {
      return _moodCard(l10n);
    }
    if (pending.isNotEmpty) {
      return _routineCard(
        l10n,
        pending.first,
        timeLabel: l10n.todayNowTodayTag,
      );
    }
    return _allDoneCard(l10n);
  }

  // ── Veri yardımcıları ───────────────────────────────────────────────

  String? _reminderOf(Routine r) {
    try {
      final meta = jsonDecode(r.metadataJson) as Map<String, dynamic>;
      final t = meta['reminderTime'] as String?;
      if (t != null && RegExp(r'^\d{1,2}:\d{2}$').hasMatch(t)) return t;
    } catch (_) {}
    return null;
  }

  Routine? _dueWithin2h(List<Routine> routines, DateTime now) {
    Routine? best;
    Duration? bestDelta;
    for (final r in routines) {
      final t = _reminderOf(r);
      if (t == null) continue;
      final parts = t.split(':');
      final due = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );
      final delta = due.difference(now);
      // Pencere: 30 dk geçmiş — 2 sa gelecek.
      if (delta.inMinutes < -30 || delta.inMinutes > 120) continue;
      if (bestDelta == null || delta < bestDelta) {
        best = r;
        bestDelta = delta;
      }
    }
    return best;
  }

  Future<void> _complete(Routine r) async {
    if (_completing) return;
    setState(() => _completing = true);
    HapticFeedback.mediumImpact();
    try {
      final brainSync = ref.read(routineBrainSyncProvider);
      final completedAt = ref.read(clockProvider).now();
      await ref
          .read(routineRepositoryProvider)
          .markCompleted(r.id, completedAt);
      await brainSync.ingestCompletion(routineId: r.id, date: completedAt);
      ref.invalidate(activeRoutinesProvider);
    } catch (_) {
      // Rutin listesi bölümünden tekrar denenebilir.
    } finally {
      if (mounted) setState(() => _completing = false);
    }
  }

  // ── Varyantlar ──────────────────────────────────────────────────────

  Widget _shell({
    required String kicker,
    required Widget body,
    bool dark = false,
  }) {
    final palette = LifePalette.of(context);
    final ink = dark && !palette.isDark
        ? palette.bgPrimary
        : palette.inkPrimary;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: dark
            ? (palette.isDark ? palette.accentSoft : palette.inkPrimary)
            : palette.bgElevated,
        borderRadius: BorderRadius.circular(14),
        border: dark ? null : Border.all(color: LifePalette.of(context).line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            kicker,
            style: LifeType.sectionLabel(context).copyWith(
              color: dark
                  ? LifePalette.of(context).bgPrimary.withValues(alpha: 0.7)
                  : LifePalette.of(context).accent,
            ),
          ),
          const SizedBox(height: 10),
          DefaultTextStyle(
            style: LifeType.body(context).copyWith(color: ink),
            child: body,
          ),
          if (widget.coachLine.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.only(left: 10),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: dark
                        ? LifePalette.of(context).accentDark
                        : LifePalette.of(context).accent,
                    width: 2,
                  ),
                ),
              ),
              // AI koç cümlesi — kartın alt satırı, ayrı kart değil (spec).
              child: Text(
                '"${widget.coachLine.trim()}"',
                style: LifeType.aiVoice(context).copyWith(
                  fontSize: 13,
                  color: dark
                      ? LifePalette.of(
                          context,
                        ).bgPrimary.withValues(alpha: 0.85)
                      : LifePalette.of(context).inkSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _ctaRow({
    required String primary,
    required VoidCallback? onPrimary,
    required String secondary,
    required VoidCallback onSecondary,
    bool dark = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      // Wrap: dar ekranda taşmak yerine ikincil aksiyon alta düşer.
      child: Wrap(
        spacing: 12,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            height: 40,
            child: FilledButton(
              onPressed: onPrimary,
              style: FilledButton.styleFrom(
                backgroundColor: dark
                    ? LifePalette.of(context).accentDark
                    : LifePalette.of(context).accent,
                foregroundColor: dark
                    ? LifePalette.of(context).inkPrimary
                    : LifePalette.of(context).bgPrimary,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 22),
                textStyle: LifeType.body(
                  context,
                ).copyWith(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              child: Text(primary),
            ),
          ),
          TextButton(
            onPressed: onSecondary,
            child: Text(
              secondary,
              style: LifeType.body(context).copyWith(
                fontSize: 13,
                color: dark
                    ? LifePalette.of(context).bgPrimary.withValues(alpha: 0.7)
                    : LifePalette.of(context).inkTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _routineCard(AppLocalizations l10n, Routine r, {String? timeLabel}) {
    return _shell(
      kicker: l10n.todayNowKickerRoutine,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            r.name,
            style: LifeType.h2(context).copyWith(fontSize: 19, height: 1.25),
          ),
          if (timeLabel != null) ...[
            const SizedBox(height: 3),
            Text(
              timeLabel,
              style: LifeType.caption(
                context,
              ).copyWith(color: LifePalette.of(context).inkTertiary),
            ),
          ],
          _ctaRow(
            primary: l10n.todayNowComplete,
            onPrimary: _completing ? null : () => _complete(r),
            secondary: l10n.todayNowSnooze,
            onSecondary: () => setState(() => _snoozedRoutineIds.add(r.id)),
          ),
        ],
      ),
    );
  }

  Widget _eveningCard(AppLocalizations l10n) {
    return _shell(
      dark: true,
      kicker: l10n.todayNowKickerEvening,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.todayNowEveningTitle,
            style: LifeType.h2(context).copyWith(
              fontSize: 19,
              height: 1.25,
              color: LifePalette.of(context).bgPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            l10n.todayNowEveningSub,
            style: LifeType.caption(context).copyWith(
              color: LifePalette.of(context).bgPrimary.withValues(alpha: 0.6),
            ),
          ),
          _ctaRow(
            dark: true,
            primary: l10n.todayNowStartZ,
            onPrimary: () => context.push('/brain/z-report'),
            secondary: l10n.todayNowTomorrow,
            onSecondary: () => setState(() => _eveningDismissed = true),
          ),
        ],
      ),
    );
  }

  Widget _moodCard(AppLocalizations l10n) {
    // Mood yazımının tek kaynağı MoodCheckInCard (Brief B: inline check-in);
    // kicker + alt-satır AI cümlesi shell'den gelir.
    return _shell(
      kicker: l10n.todayNowKickerBreak,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.todayNowMoodSub,
            style: LifeType.caption(
              context,
            ).copyWith(color: LifePalette.of(context).inkTertiary),
          ),
          const SizedBox(height: 8),
          const MoodCheckInCard(),
        ],
      ),
    );
  }

  Widget _allDoneCard(AppLocalizations l10n) {
    return _shell(
      kicker: l10n.todayNowKickerBreak,
      body: Text(
        l10n.todayNowAllDone,
        style: LifeType.h2(context).copyWith(fontSize: 16, height: 1.4),
      ),
    );
  }

  /// Fresh-start daveti (v2 L2.3) — hafta/ay başı sabahı, programlara nazik
  /// köprü. Yargısız ton: "iyi bir an" der, "kaçırdın/geride kaldın" demez.
  Widget _freshStartCard(AppLocalizations l10n, {required bool monthStart}) {
    return _shell(
      kicker: l10n.todayFreshStartKicker,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            monthStart ? l10n.todayFreshStartMonth : l10n.todayFreshStartWeek,
            style: LifeType.h2(context).copyWith(fontSize: 16, height: 1.4),
          ),
          _ctaRow(
            primary: l10n.todayFreshStartCta,
            onPrimary: () => context.push('/programs'),
            secondary: l10n.todayFreshStartDismiss,
            onSecondary: () => setState(() => _freshStartDismissed = true),
          ),
        ],
      ),
    );
  }
}
