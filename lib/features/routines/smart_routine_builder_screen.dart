import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'dart:convert';

import 'package:lifeos/core/services/ai_routine_suggester.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/features/routines/routines_list_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/features/routines/domain/routine_frequency_label.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/notifications/active_hour_estimator.dart';

/// `/routines/new` — Smart Routine Builder.
///
/// Single-screen flow for creating a custom routine without a template.
/// Sequence (top → bottom, one scroll):
///   1. Name (text)
///   2. Module (chip row — health / life / education / finance)
///   3. Frequency type (segmented — daily | weekly_specific_days)
///   4. Specific days (weekday chips — only when "weekly_specific_days")
///   5. Frequency description (free text, auto-suggested from type)
///   6. Critical toggle (gün boyu must-do)
///   7. Streak type (Gentler / Strict)
///   8. Save → [RoutineRepository.createCustom] → pop back
///
/// Follows the Daylio-fast / Habitify-rich pattern from the competitor
/// research: every decision is on one screen, no multi-step wizard.
class SmartRoutineBuilderScreen extends ConsumerStatefulWidget {
  /// When non-null the screen runs in edit mode: prefill from the routine
  /// matching this id, save via `RoutineRepository.update`.
  final String? editingRoutineId;

  const SmartRoutineBuilderScreen({super.key, this.editingRoutineId});

  @override
  ConsumerState<SmartRoutineBuilderScreen> createState() =>
      _SmartRoutineBuilderScreenState();
}

class _SmartRoutineBuilderScreenState
    extends ConsumerState<SmartRoutineBuilderScreen> {
  final _nameController = TextEditingController();
  final _identityController = TextEditingController();
  // v2 L-031(b) — eskiden TÜRKÇE ön-dolu ('Her gün') idi ve bu değer
  // DB'ye yazılıyordu: kullanıcı hangi dilde olursa olsun veriye Türkçe
  // sızıyordu. Artık kanonik anahtar tutulur, etiket çeviriden gelir.
  final _frequencyController = TextEditingController(
    text: RoutineFrequency.daily,
  );
  String _moduleType = 'life';
  String _frequencyType = 'daily';
  final Set<int> _specificDays = <int>{}; // Mon=1 .. Sun=7
  bool _critical = false;
  bool _kindStreak = true; // flexible by default
  bool _saving = false;
  bool _loading = false; // true while edit-mode prefill is in flight
  String? _healthSource; // null = no health auto-completion
  TimeOfDay? _reminderTime; // null = no reminder

  /// v2 bağlamsal hatırlatma: kullanıcının kendi kayıt saatlerinden
  /// türetilen `HH:mm` önerisi. Yetersiz/dağınık veride null → çip çizilmez.
  String? _suggestedReminder;

  // RoutineType discriminator + per-type fields (faz 1.2.1 + 1.2.2)
  String _routineKind =
      'checkbox'; // checkbox | quantity | duration | targetByDate | avoid
  final _targetUnitController = TextEditingController();
  final _targetValueController = TextEditingController();
  DateTime? _targetDeadline; // for targetByDate
  static const _kindOptions = [
    ('checkbox', 'Tik', Icons.check_box_outlined),
    ('quantity', 'Sayı', Icons.numbers),
    ('duration', 'Süre (dk)', Icons.timer_outlined),
    ('targetByDate', 'Tarihli', Icons.event),
    ('avoid', 'Bırakma', Icons.do_not_disturb_on_outlined),
  ];

  /// Optional: auto-complete this routine from a platform health signal.
  /// Tapping the already-selected chip clears the selection.
  static const _healthSourceOptions = [
    ('steps', 'Adım', Icons.directions_walk_outlined),
    ('sleep', 'Uyku', Icons.bedtime_outlined),
    ('workout', 'Antrenman', Icons.fitness_center_outlined),
  ];

  bool get _isEdit => widget.editingRoutineId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _loading = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _prefill());
    }
    _computeReminderSuggestion();
  }

  /// v2 bağlamsal hatırlatma: kullanıcının GERÇEK kayıt saatlerinden öneri.
  /// Tamamen cihaz-içi; okuma başarısız olursa çip hiç çizilmez (sessiz
  /// yutma değil — burada yutulan kullanıcı YAZIMI değil, yardımcı bir
  /// okuma girdisi; öneri yoksa ekran zaten önerisiz çalışır).
  void _computeReminderSuggestion() {
    try {
      final stamps = <DateTime>[];
      for (final e in HiveService.readTrackerEntries()) {
        final ms = e['occurredAtEpochMs'] ?? e['createdAtEpochMs'];
        if (ms is int) {
          stamps.add(DateTime.fromMillisecondsSinceEpoch(ms));
        }
      }
      final suggestion = ActiveHourEstimator.suggestReminderTime(stamps);
      if (suggestion != null && mounted) {
        setState(() => _suggestedReminder = suggestion);
      }
    } catch (_) {
      // Öneri üretilemedi — çip çizilmez, akış değişmez.
    }
  }

  Future<void> _prefill() async {
    final repo = ref.read(routineRepositoryProvider);
    final r = await repo.byId(widget.editingRoutineId!);
    if (r == null) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            AppLocalizations.of(context)!.routinesBuilderNotFoundSnack,
          ),
        ),
      );
      return;
    }
    final meta = await repo.metadataFor(widget.editingRoutineId!);
    final reminderRaw = meta['reminderTime'] as String?;
    final typeMeta = meta['type'];
    if (!mounted) return;
    setState(() {
      _nameController.text = r.name;
      _identityController.text = (meta['identityStatement'] as String?) ?? '';
      _healthSource = meta['healthSource'] as String?;
      _frequencyController.text = r.frequency;
      _moduleType = r.moduleType;
      _frequencyType = r.frequencyType;
      _critical = r.critical;
      _kindStreak = r.streakType == 'flexible';
      _specificDays
        ..clear()
        ..addAll(_decodeDays(r.specificDays));
      _reminderTime = reminderRaw == null ? null : _parseTime(reminderRaw);
      // RoutineType prefill
      if (typeMeta is Map<String, dynamic>) {
        final kind = typeMeta['kind'] as String?;
        if (kind == 'avoid') {
          _routineKind = 'avoid';
        } else if (kind == 'quantity' ||
            kind == 'duration' ||
            kind == 'targetByDate') {
          _routineKind = kind!;
          _targetValueController.text = (typeMeta['target'] ?? '').toString();
          _targetUnitController.text = (typeMeta['unit'] as String?) ?? '';
          final deadlineRaw = typeMeta['deadline'] as String?;
          if (kind == 'targetByDate' && deadlineRaw != null) {
            _targetDeadline = DateTime.tryParse(deadlineRaw);
          }
        }
      }
      _loading = false;
    });
  }

  TimeOfDay? _parseTime(String raw) {
    final parts = raw.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    if (h < 0 || h > 23 || m < 0 || m > 59) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  String _formatTime(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  /// Pack the per-type fields into a metadata.type payload.
  /// Returns null when kind == 'checkbox' (default — no payload needed).
  Map<String, dynamic>? _buildTypePayload() {
    if (_routineKind == 'checkbox') return null;
    // Avoidance ("Bırakma") needs no target — each completion = "stayed clean".
    if (_routineKind == 'avoid') return {'kind': 'avoid'};
    final raw = _targetValueController.text.trim();
    if (raw.isEmpty) return null;
    final target = num.tryParse(raw.replaceAll(',', '.'));
    if (target == null) return null;
    if (_routineKind == 'quantity') {
      final unit = _targetUnitController.text.trim();
      return {
        'kind': 'quantity',
        'target': target,
        if (unit.isNotEmpty) 'unit': unit,
      };
    }
    if (_routineKind == 'duration') {
      return {'kind': 'duration', 'target': target, 'unit': 'dk'};
    }
    if (_routineKind == 'targetByDate') {
      if (_targetDeadline == null) return null;
      final unit = _targetUnitController.text.trim();
      final deadlineStr =
          '${_targetDeadline!.year}-${_targetDeadline!.month.toString().padLeft(2, '0')}-${_targetDeadline!.day.toString().padLeft(2, '0')}';
      return {
        'kind': 'targetByDate',
        'target': target,
        if (unit.isNotEmpty) 'unit': unit,
        'deadline': deadlineStr,
      };
    }
    return null;
  }

  Iterable<int> _decodeDays(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<num>().map((n) => n.toInt());
      }
    } catch (_) {}
    return const Iterable.empty();
  }

  // Etiket `_moduleChipLabel()`ten gelir; tuple yalnız KARARLI anahtarı ve
  // ikonu taşır. Buradaki eski Türkçe ikinci alan hiç okunmuyordu (`.$2`
  // kullanımı yoktu) ama duran sabit Türkçe metin, ileride "hazır etiket"
  // sanılıp kullanılmaya açık bir tuzaktı — kaldırıldı.
  static const _modules = [
    ('life', Icons.spa_outlined),
    ('health', Icons.favorite_outline),
    ('education', Icons.menu_book_outlined),
    ('finance', Icons.savings_outlined),
  ];

  /// v2 L-031(d) — yalnız gün İNDEKSLERİ; etiket çeviriden gelir.
  static const _weekdayIndexes = [1, 2, 3, 4, 5, 6, 7];

  // ── Localized label resolvers for the const option lists above. The const
  // tuples keep the stable logic key in `$1`; the display label comes from
  // AppLocalizations at render time (const lists can't hold l10n calls).
  String _kindLabel(AppLocalizations l10n, String key) {
    switch (key) {
      case 'quantity':
        return l10n.routinesKindQuantity;
      case 'duration':
        return l10n.routinesKindDuration;
      case 'targetByDate':
        return l10n.routinesKindTargetByDate;
      case 'avoid':
        return l10n.routinesKindAvoid;
      case 'checkbox':
      default:
        return l10n.routinesKindCheckbox;
    }
  }

  String _healthSourceLabel(AppLocalizations l10n, String key) {
    switch (key) {
      case 'sleep':
        return l10n.routinesHealthSourceSleep;
      case 'workout':
        return l10n.routinesHealthSourceWorkout;
      case 'steps':
      default:
        return l10n.routinesHealthSourceSteps;
    }
  }

  String _moduleChipLabel(AppLocalizations l10n, String key) {
    switch (key) {
      case 'health':
        return l10n.routinesModuleHealth;
      case 'education':
        return l10n.routinesModuleEducation;
      case 'finance':
        return l10n.routinesModuleFinance;
      case 'life':
      default:
        return l10n.routinesModuleLifeChip;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _identityController.dispose();
    _frequencyController.dispose();
    _targetUnitController.dispose();
    _targetValueController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(l10n.routinesBuilderNameRequiredSnack),
        ),
      );
      return;
    }
    if (_frequencyType == 'weekly_specific_days' && _specificDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(l10n.routinesBuilderPickDaySnack),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    final repo = ref.read(routineRepositoryProvider);
    final frequency = _frequencyController.text.trim().isEmpty
        ? RoutineFrequency.canonicalFor(_frequencyType)
        : _frequencyController.text.trim();
    final streakType = _kindStreak ? 'flexible' : 'strict';
    final sortedDays = _specificDays.toList()..sort();

    // Pack metadata: reminderTime + type (sealed RoutineType, faz 1.2.1).
    // Future fazes layer on `trackerLinkIds[]`.
    final identity = _identityController.text.trim();
    Map<String, dynamic>? metadata;
    final typePayload = _buildTypePayload();
    if (_reminderTime != null ||
        typePayload != null ||
        identity.isNotEmpty ||
        _healthSource != null) {
      metadata = {};
      if (_reminderTime != null) {
        metadata['reminderTime'] = _formatTime(_reminderTime!);
      }
      if (typePayload != null) {
        metadata['type'] = typePayload;
      }
      if (identity.isNotEmpty) {
        metadata['identityStatement'] = identity;
      }
      if (_healthSource != null) {
        metadata['healthSource'] = _healthSource;
      }
    }

    try {
      if (_isEdit) {
        // Read-modify-write the metadata so we don't clobber keys other
        // fazes will eventually own.
        final existingMeta = await repo.metadataFor(widget.editingRoutineId!);
        if (_reminderTime != null) {
          existingMeta['reminderTime'] = _formatTime(_reminderTime!);
        } else {
          existingMeta.remove('reminderTime');
        }
        if (typePayload != null) {
          existingMeta['type'] = typePayload;
        } else {
          existingMeta.remove('type');
        }
        if (identity.isNotEmpty) {
          existingMeta['identityStatement'] = identity;
        } else {
          existingMeta.remove('identityStatement');
        }
        if (_healthSource != null) {
          existingMeta['healthSource'] = _healthSource;
        } else {
          existingMeta.remove('healthSource');
        }
        await repo.update(
          widget.editingRoutineId!,
          name: name,
          moduleType: _moduleType,
          frequency: frequency,
          frequencyType: _frequencyType,
          specificDays: sortedDays,
          critical: _critical,
          streakType: streakType,
          metadata: existingMeta,
        );
      } else {
        await repo.createCustom(
          name: name,
          moduleType: _moduleType,
          frequency: frequency,
          frequencyType: _frequencyType,
          specificDays: sortedDays,
          critical: _critical,
          streakType: streakType,
          metadata: metadata,
        );
      }

      // (Re)schedule the OS reminder via AwesomeRoutineNotificationService
      // (awesome_notifications, faz 1.1.2) — this fires a real OS
      // notification when the routine has a reminderTime set.
      final notifSvc = ref.read(routineNotificationServiceProvider);
      if (_isEdit) {
        final updated = await repo.byId(widget.editingRoutineId!);
        if (updated != null) {
          await notifSvc.cancel(updated.id);
          await notifSvc.schedule(updated);
        }
      } else {
        // For create we don't have the new id yet without an extra read;
        // a rehydrate covers it — it re-schedules every active routine
        // that has a reminderTime set.
        await notifSvc.rehydrateAll();
      }

      // Invalidate caches so list / detail / today section all refresh.
      // ignore: unused_result
      ref.refresh(activeRoutinesProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            _isEdit
                ? l10n.routinesUpdatedSnack(name)
                : l10n.routinesCreatedSnack(name),
          ),
        ),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: LifePalette.of(context).danger,
          content: Text(l10n.routinesBuilderSaveFailedSnack('$e')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_loading) {
      return LifePageScaffold(
        topBar: LifeTopBar(leftLabel: l10n.routinesBuilderEditTopBar),
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: _isEdit
            ? l10n.routinesBuilderEditTopBar
            : l10n.routinesBuilderNewTopBar,
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
        children: [
          Text(
            _isEdit
                ? l10n.routinesBuilderEditHeading
                : l10n.routinesBuilderNewHeading,
            style: LifeType.h1(context).copyWith(fontSize: 26),
          ),
          const SizedBox(height: 6),
          Text(
            _isEdit
                ? l10n.routinesBuilderEditSubtitle
                : l10n.routinesBuilderNewSubtitle,
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space5),

          // 1. Name
          _SectionLabel(l10n.routinesBuilderNameLabel),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration(context, l10n.routinesBuilderNameHint),
            style: LifeType.body(context),
            autofocus: true,
            onChanged: (_) => setState(() {}), // refresh AI suggestion
          ),
          const SizedBox(height: LifeTokens.space5),

          // 1b. Identity (Atoms-inspired) — optional "why / who" framing
          _SectionLabel(l10n.routinesBuilderIdentityLabel),
          const SizedBox(height: 4),
          Text(
            l10n.routinesBuilderIdentityHelp,
            style: LifeType.caption(context),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _identityController,
            textInputAction: TextInputAction.next,
            decoration: _inputDecoration(
              context,
              l10n.routinesBuilderIdentityHint,
            ),
            style: LifeType.body(context),
            minLines: 1,
            maxLines: 2,
          ),
          const SizedBox(height: LifeTokens.space5),

          // AI mentor suggestion (live, rule-based — Gemini swap in faz 1.4.1)
          Builder(
            builder: (ctx) {
              final suggestion = ref
                  .read(aiRoutineSuggesterProvider)
                  .suggest(
                    name: _nameController.text,
                    moduleType: _moduleType,
                    frequencyType: _frequencyType,
                  );
              if (suggestion == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: _SuggestionCard(suggestion: suggestion),
              );
            },
          ),
          const SizedBox(height: LifeTokens.space5),

          // 2. Routine type (Checkbox / Quantity / Duration)
          _SectionLabel(l10n.routinesBuilderTrackTypeLabel),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _kindOptions.map((opt) {
              final selected = opt.$1 == _routineKind;
              return _Chip(
                label: _kindLabel(l10n, opt.$1),
                icon: opt.$3,
                selected: selected,
                onTap: () => setState(() => _routineKind = opt.$1),
              );
            }).toList(),
          ),
          // Avoidance explainer — inverted framing (count "clean" days)
          if (_routineKind == 'avoid') ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: LifePalette.of(context).bgInset,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: LifePalette.of(context).line),
              ),
              child: Text(
                l10n.routinesAvoidExplainer,
                style: LifeType.caption(context).copyWith(height: 1.4),
              ),
            ),
          ],
          // Conditional sub-fields for non-checkbox types
          if (_routineKind == 'quantity') ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _targetValueController,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration(
                      context,
                      l10n.routinesTargetHint3,
                    ),
                    style: LifeType.body(context),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _targetUnitController,
                    decoration: _inputDecoration(
                      context,
                      l10n.routinesUnitHintGlass,
                    ),
                    style: LifeType.body(context),
                  ),
                ),
              ],
            ),
          ] else if (_routineKind == 'duration') ...[
            const SizedBox(height: 10),
            TextField(
              controller: _targetValueController,
              keyboardType: TextInputType.number,
              decoration: _inputDecoration(
                context,
                l10n.routinesDurationHint20,
              ),
              style: LifeType.body(context),
            ),
          ] else if (_routineKind == 'targetByDate') ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _targetValueController,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration(
                      context,
                      l10n.routinesTargetHint5,
                    ),
                    style: LifeType.body(context),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _targetUnitController,
                    decoration: _inputDecoration(
                      context,
                      l10n.routinesUnitHintKg,
                    ),
                    style: LifeType.body(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () async {
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: context,
                  initialDate:
                      _targetDeadline ?? now.add(const Duration(days: 30)),
                  firstDate: now,
                  lastDate: now.add(const Duration(days: 365 * 5)),
                );
                if (picked != null) setState(() => _targetDeadline = picked);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: LifePalette.of(
                    context,
                  ).accentSoft.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.event,
                      size: 18,
                      color: _targetDeadline == null
                          ? LifePalette.of(context).inkSecondary
                          : LifePalette.of(context).accent,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _targetDeadline == null
                            ? l10n.routinesPickEndDate
                            : l10n.routinesEndDate(
                                _targetDeadline!.day,
                                _targetDeadline!.month,
                                _targetDeadline!.year,
                              ),
                        style: LifeType.body(context).copyWith(
                          color: _targetDeadline == null
                              ? LifePalette.of(context).inkSecondary
                              : LifePalette.of(context).inkPrimary,
                        ),
                      ),
                    ),
                    if (_targetDeadline != null)
                      GestureDetector(
                        onTap: () => setState(() => _targetDeadline = null),
                        child: Icon(
                          Icons.close,
                          size: 16,
                          color: LifePalette.of(context).inkSecondary,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: LifeTokens.space5),

          // 2b. Optional: auto-complete from Apple Health / Health Connect.
          _SectionLabel(l10n.routinesHealthAutoLabel),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _healthSourceOptions.map((opt) {
              return _Chip(
                label: _healthSourceLabel(l10n, opt.$1),
                icon: opt.$3,
                selected: opt.$1 == _healthSource,
                onTap: () => setState(
                  () => _healthSource = opt.$1 == _healthSource ? null : opt.$1,
                ),
              );
            }).toList(),
          ),
          if (_healthSource != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: LifePalette.of(context).bgInset,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: LifePalette.of(context).line),
              ),
              child: Text(switch (_healthSource!) {
                'steps' => l10n.routinesHealthStepsExplainer,
                'sleep' => l10n.routinesHealthSleepExplainer,
                'workout' => l10n.routinesHealthWorkoutExplainer,
                _ => '',
              }, style: LifeType.caption(context).copyWith(height: 1.4)),
            ),
          ],
          const SizedBox(height: LifeTokens.space5),

          // 3. Module
          _SectionLabel(l10n.routinesAreaLabel),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _modules.map((m) {
              final selected = m.$1 == _moduleType;
              return _Chip(
                label: _moduleChipLabel(l10n, m.$1),
                icon: m.$2,
                selected: selected,
                onTap: () => setState(() => _moduleType = m.$1),
              );
            }).toList(),
          ),
          const SizedBox(height: LifeTokens.space5),

          // 3. Frequency type
          _SectionLabel(l10n.routinesFrequencyLabel),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _SegmentBtn(
                  label: l10n.routinesFreqDailySegment,
                  selected: _frequencyType == 'daily',
                  onTap: () {
                    setState(() {
                      _frequencyType = 'daily';
                      _specificDays.clear();
                      if (_frequencyController.text.trim() ==
                          RoutineFrequency.specificDays) {
                        _frequencyController.text = RoutineFrequency.daily;
                      }
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SegmentBtn(
                  label: l10n.routinesFreqSpecificDaysSegment,
                  selected: _frequencyType == 'weekly_specific_days',
                  onTap: () {
                    setState(() {
                      _frequencyType = 'weekly_specific_days';
                      if (_frequencyController.text.trim() ==
                          RoutineFrequency.daily) {
                        _frequencyController.text =
                            RoutineFrequency.specificDays;
                      }
                    });
                  },
                ),
              ),
            ],
          ),
          if (_frequencyType == 'weekly_specific_days') ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _weekdayIndexes.map((d) {
                final selected = _specificDays.contains(d);
                return _DayChip(
                  label: WeekdayLabels.short(l10n, d),
                  selected: selected,
                  onTap: () => setState(() {
                    if (selected) {
                      _specificDays.remove(d);
                    } else {
                      _specificDays.add(d);
                    }
                  }),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: LifeTokens.space5),

          // 4. Frequency description (free text)
          _SectionLabel(l10n.routinesDescriptionLabel),
          const SizedBox(height: 8),
          TextField(
            controller: _frequencyController,
            decoration: _inputDecoration(context, l10n.routinesDescriptionHint),
            style: LifeType.body(context),
          ),
          const SizedBox(height: LifeTokens.space5),

          // 5. Reminder time (optional)
          _SectionLabel(l10n.routinesReminderLabel),
          const SizedBox(height: 8),
          // v2 bağlamsal hatırlatma (araştırma turu 2026-07-29):
          // Araştırmanın bildirim bulgusu — sabit-saat hatırlatmalar
          // bildirim yorgunluğu yaratıp kapatılıyor, uygunsuz saatteki
          // hatırlatma suçluluk üretiyor. Burada kullanıcının KENDİ kayıt
          // saatlerinden türetilmiş bir ÖNERİ sunulur (cihazda hesaplanır,
          // hiçbir yere gönderilmez). Dayatma değil: saati uygulama
          // kendiliğinden değiştirmez, tek dokunuşluk kısayoldur.
          // Veri yetersiz ya da dağınıksa çip HİÇ görünmez — üç kayıttan
          // "senin saatin şu" demek uydurma içgörü olurdu.
          if (_suggestedReminder != null &&
              _formatTime(
                    _reminderTime ?? const TimeOfDay(hour: -1, minute: 0),
                  ) !=
                  _suggestedReminder) ...[
            GestureDetector(
              onTap: () {
                final parsed = _parseTime(_suggestedReminder!);
                if (parsed != null) {
                  setState(() => _reminderTime = parsed);
                }
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: LifePalette.of(context).bgInset,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: LifePalette.of(context).line),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.schedule,
                      size: 15,
                      color: LifePalette.of(context).inkTertiary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.routinesReminderSuggestion(_suggestedReminder!),
                        style: LifeType.caption(context).copyWith(fontSize: 12),
                      ),
                    ),
                    Text(
                      l10n.routinesReminderUseSuggestion,
                      style: LifeType.caption(context).copyWith(
                        fontSize: 12,
                        color: LifePalette.of(context).accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          GestureDetector(
            onTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime:
                    _reminderTime ?? const TimeOfDay(hour: 9, minute: 0),
              );
              if (picked != null) {
                setState(() => _reminderTime = picked);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: LifePalette.of(
                  context,
                ).accentSoft.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.alarm,
                    size: 18,
                    color: _reminderTime == null
                        ? LifePalette.of(context).inkSecondary
                        : LifePalette.of(context).accent,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _reminderTime == null
                          ? l10n.routinesReminderNone
                          : l10n.routinesEveryDayAt(
                              _formatTime(_reminderTime!),
                            ),
                      style: LifeType.body(context).copyWith(
                        color: _reminderTime == null
                            ? LifePalette.of(context).inkSecondary
                            : LifePalette.of(context).inkPrimary,
                      ),
                    ),
                  ),
                  if (_reminderTime != null)
                    GestureDetector(
                      onTap: () => setState(() => _reminderTime = null),
                      child: Icon(
                        Icons.close,
                        size: 16,
                        color: LifePalette.of(context).inkSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.routinesReminderComingSoon,
            style: LifeType.caption(context).copyWith(
              fontSize: 11,
              color: LifePalette.of(
                context,
              ).inkSecondary.withValues(alpha: 0.8),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: LifeTokens.space5),

          // 6. Critical toggle
          _SwitchRow(
            label: l10n.routinesCriticalLabel,
            sub: l10n.routinesCriticalSub,
            value: _critical,
            onChanged: (v) => setState(() => _critical = v),
          ),

          // 6. Streak type
          _SwitchRow(
            label: l10n.routinesGentleStreakLabel,
            sub: l10n.routinesGentleStreakSub,
            value: _kindStreak,
            onChanged: (v) => setState(() => _kindStreak = v),
          ),

          const SizedBox(height: LifeTokens.space5),

          // 7. Save
          ElevatedButton(
            onPressed: _saving ? null : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: LifePalette.of(context).accent,
              foregroundColor: LifePalette.of(context).bgPrimary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: _saving
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(
                        LifePalette.of(context).onAccent,
                      ),
                    ),
                  )
                : Text(
                    _isEdit
                        ? l10n.routinesSaveChangesButton
                        : l10n.routinesSaveRoutineButton,
                    style: LifeType.body(context).copyWith(
                      color: LifePalette.of(context).bgPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.routinesNotifTrackerComingSoon,
            style: LifeType.caption(context).copyWith(
              color: LifePalette.of(context).inkSecondary,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(BuildContext ctx, String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: LifeType.body(
        ctx,
      ).copyWith(color: LifePalette.of(ctx).inkSecondary),
      filled: true,
      fillColor: LifePalette.of(ctx).accentSoft.withValues(alpha: 0.35),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}

// ─── Local widgets ────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: LifeType.caption(
        context,
      ).copyWith(letterSpacing: 1.2, fontWeight: FontWeight.w600, fontSize: 11),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _Chip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? LifePalette.of(context).accent
              : LifePalette.of(context).accentSoft.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected
                  ? LifePalette.of(context).bgPrimary
                  : LifePalette.of(context).inkPrimary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: selected
                    ? LifePalette.of(context).bgPrimary
                    : LifePalette.of(context).inkPrimary,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentBtn extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _SegmentBtn({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected
              ? LifePalette.of(context).accent
              : LifePalette.of(context).accentSoft.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(8),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: LifeType.body(context).copyWith(
            color: selected
                ? LifePalette.of(context).bgPrimary
                : LifePalette.of(context).inkPrimary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _DayChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _DayChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: selected
              ? LifePalette.of(context).accent
              : LifePalette.of(context).accentSoft.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(22),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: LifeType.caption(context).copyWith(
            color: selected
                ? LifePalette.of(context).bgPrimary
                : LifePalette.of(context).inkPrimary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  final RoutineSuggestion suggestion;
  const _SuggestionCard({required this.suggestion});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final headline = switch (suggestion.kind) {
      RoutineSuggestionKind.mind => l10n.routinesSuggestMindHeadline,
      RoutineSuggestionKind.sleep => l10n.routinesSuggestSleepHeadline,
      RoutineSuggestionKind.movement => l10n.routinesSuggestMovementHeadline,
      RoutineSuggestionKind.nutrition => l10n.routinesSuggestNutritionHeadline,
      RoutineSuggestionKind.focus => l10n.routinesSuggestFocusHeadline,
      RoutineSuggestionKind.financeWeekly =>
        l10n.routinesSuggestFinanceWeeklyHeadline,
      RoutineSuggestionKind.healthFallback =>
        l10n.routinesSuggestHealthFallbackHeadline,
      RoutineSuggestionKind.financeFallback =>
        l10n.routinesSuggestFinanceFallbackHeadline,
      RoutineSuggestionKind.educationFallback =>
        l10n.routinesSuggestEducationFallbackHeadline,
      null => suggestion.headline,
    };
    final rationale = switch (suggestion.kind) {
      RoutineSuggestionKind.mind => l10n.routinesSuggestMindRationale,
      RoutineSuggestionKind.sleep => l10n.routinesSuggestSleepRationale,
      RoutineSuggestionKind.movement => l10n.routinesSuggestMovementRationale,
      RoutineSuggestionKind.nutrition => l10n.routinesSuggestNutritionRationale,
      RoutineSuggestionKind.focus => l10n.routinesSuggestFocusRationale,
      RoutineSuggestionKind.financeWeekly =>
        l10n.routinesSuggestFinanceWeeklyRationale,
      RoutineSuggestionKind.healthFallback =>
        l10n.routinesSuggestHealthFallbackRationale,
      RoutineSuggestionKind.financeFallback =>
        l10n.routinesSuggestFinanceFallbackRationale,
      RoutineSuggestionKind.educationFallback =>
        l10n.routinesSuggestEducationFallbackRationale,
      null => suggestion.rationale,
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: LifePalette.of(context).accent.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: LifePalette.of(context).accent.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.auto_awesome,
            color: LifePalette.of(context).accent.withValues(alpha: 0.9),
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headline,
                  style: LifeType.body(context).copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: LifePalette.of(context).accent,
                  ),
                ),
                if (rationale != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    rationale,
                    style: LifeType.caption(context).copyWith(fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final String label;
  final String sub;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SwitchRow({
    required this.label,
    required this.sub,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: LifeType.body(
                    context,
                  ).copyWith(fontWeight: FontWeight.w500, fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(
                  sub,
                  style: LifeType.caption(
                    context,
                  ).copyWith(color: LifePalette.of(context).inkSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: LifePalette.of(context).accent,
          ),
        ],
      ),
    );
  }
}
