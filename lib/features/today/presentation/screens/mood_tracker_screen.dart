import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/domain/compute/mood_calendar_window.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/presentation/brain_privacy_boundary.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_screen_scaffold.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/life_kit.dart' show kLifeTouchTarget;
import 'package:lifeos/shared/design/tokens.dart';

class MoodTrackerScreen extends StatefulWidget {
  const MoodTrackerScreen({super.key});

  @override
  State<MoodTrackerScreen> createState() => _MoodTrackerRouteState();
}

// Each attempt holds only the subscriptions it created. Release detaches its
// fields before closing, so a stale completion cannot close a newer attempt.
Object? _closeMoodSubscriptions(
  Iterable<ProviderSubscription<Object?>?> subscriptions,
) {
  Object? firstError;
  for (final subscription in subscriptions) {
    try {
      subscription?.close();
    } catch (error) {
      firstError ??= error;
    }
  }
  return firstError;
}

class _MoodRouteData {
  _MoodRouteData(this.session, this.generation);

  final BrainSession session;
  final int generation;
  ProviderSubscription<AsyncValue<MoodEntry?>>? today;
  ProviderSubscription<AsyncValue<List<MoodEntry>>>? history;
  bool released = false;
  Object? cleanupError;

  void close() {
    released = true;
    final owned = <ProviderSubscription<Object?>?>[today, history];
    today = null;
    history = null;
    final error = _closeMoodSubscriptions(owned);
    cleanupError ??= error;
  }
}

class _MoodRouteOwner {
  _MoodRouteOwner(this.container);

  final ProviderContainer container;
  ProviderSubscription<BrainSession>? session;
  _MoodRouteData? data;
  bool failed = false;
  bool released = false;
  Object? cleanupError;

  Object? closeData() {
    final owned = data;
    data = null;
    owned?.close();
    return owned?.cleanupError;
  }

  void close() {
    released = true;
    final owned = session;
    session = null;
    final error = _closeMoodSubscriptions([owned]);
    cleanupError ??= error;
    final dataError = closeData();
    cleanupError ??= dataError;
  }
}

class _MoodTrackerRouteState extends State<MoodTrackerScreen> {
  _MoodRouteOwner? _owner;
  BrainSession? _sessionValue;
  AsyncValue<MoodEntry?> _todayValue = const AsyncLoading();
  AsyncValue<List<MoodEntry>> _historyValue = const AsyncLoading();
  int _sessionEpoch = 0;
  bool _ready = false;
  bool _routeError = false;

  bool _isOwner(_MoodRouteOwner owner) => mounted && identical(_owner, owner);

  bool _owns(_MoodRouteOwner owner) =>
      _isOwner(owner) && !owner.failed && !owner.released;

  bool _ownsData(_MoodRouteOwner owner, _MoodRouteData data) =>
      _owns(owner) &&
      !data.released &&
      identical(owner.data, data) &&
      _sessionEpoch == data.generation &&
      identical(_sessionValue, data.session) &&
      data.session.isCurrent;

  void _ownedAction(
    _MoodRouteOwner owner,
    VoidCallback action, {
    bool Function()? current,
  }) {
    if (!_isOwner(owner) || (current != null && !current())) return;
    try {
      action();
    } catch (_) {
      if (current == null ? _owns(owner) : current()) _failOwner(owner);
    }
  }

  void _outsideBuild(
    _MoodRouteOwner owner,
    VoidCallback action, {
    bool Function()? current,
  }) {
    void run() => _ownedAction(owner, action, current: current);
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) => run());
    } else {
      scheduleMicrotask(run);
    }
  }

  void _clearValues() {
    _ready = false;
    _todayValue = const AsyncLoading();
    _historyValue = const AsyncLoading();
  }

  void _failOwner(_MoodRouteOwner owner) {
    // Failure from an obsolete drain/listener has no authority over new UI.
    if (!_isOwner(owner) || owner.failed || owner.released) return;
    owner.failed = true;
    _sessionEpoch++;
    _sessionValue = null;
    _clearValues();
    owner.close();
    _routeError = true;
    _outsideBuild(owner, () {
      if (_routeError && owner.failed) setState(() {});
    });
  }

  void _releaseOwner() {
    final owned = _owner;
    _owner = null; // Fence callbacks before cleanup can notify providers.
    _sessionEpoch++;
    _sessionValue = null;
    _clearValues();
    _routeError = false;
    owned?.close();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final container = ProviderScope.containerOf(context);
    if (identical(_owner?.container, container)) return;
    _releaseOwner();
    final owner = _MoodRouteOwner(container);
    _owner = owner;
    _outsideBuild(owner, () => _bindSession(owner));
  }

  void _bindSession(_MoodRouteOwner owner, {bool retry = false}) {
    ProviderSubscription<BrainSession>? subscription;
    var retained = false;
    try {
      if (!_owns(owner)) return;
      final container = owner.container;
      if (retry) {
        // Rebuild a cached failed storage dependency only when it failed.
        // A healthy store keeps its lifetime and persisted data on UI retry.
        try {
          container.read(brainStoreProvider);
        } catch (_) {
          if (!_owns(owner)) return;
          container.invalidate(brainStoreProvider);
        }
        if (!_owns(owner)) return;
        container.invalidate(brainSessionProvider);
      }
      if (!_owns(owner)) return;
      subscription = container.listen(brainSessionProvider, (_, value) {
        if (!_owns(owner)) return;
        try {
          _acceptSession(owner, value);
        } catch (_) {
          if (_owns(owner) && identical(_sessionValue, value)) {
            _failOwner(owner);
          }
        }
      }, onError: (_, _) => _failOwner(owner));
      // An onError may run synchronously before listen returns its handle.
      if (!_owns(owner)) return;
      owner.session = subscription;
      final value = subscription.read();
      if (!_owns(owner)) return;
      _acceptSession(owner, value);
      retained = _owns(owner) && identical(owner.session, subscription);
    } catch (_) {
      _failOwner(owner);
    } finally {
      if (!retained) {
        final error = _closeMoodSubscriptions([subscription]);
        owner.cleanupError ??= error;
        if (error != null) _failOwner(owner);
      }
    }
  }

  void _acceptSession(_MoodRouteOwner owner, BrainSession session) {
    if (!_owns(owner) || identical(_sessionValue, session)) return;
    // Session revocation remains synchronous in BrainStore. The legal next
    // frame detaches the old private child, including while this route is hidden.
    _sessionValue = session;
    final generation = ++_sessionEpoch;
    _clearValues();
    final cleanupError = owner.closeData();
    if (!_owns(owner) ||
        _sessionEpoch != generation ||
        !identical(_sessionValue, session)) {
      return;
    }
    if (cleanupError != null) {
      _failOwner(owner);
      return;
    }
    _outsideBuild(owner, () {
      if (_owns(owner) && _sessionEpoch == generation) setState(() {});
    });
    if (!session.isCurrent) return;
    final data = _MoodRouteData(session, generation);
    owner.data = data;
    _outsideBuild(owner, () {
      if (_ownsData(owner, data)) unawaited(_prepareData(owner, data));
    }, current: () => _ownsData(owner, data));
  }

  Future<void> _prepareData(_MoodRouteOwner owner, _MoodRouteData data) async {
    var retained = false;
    try {
      if (!_ownsData(owner, data)) return;
      data.today = owner.container.listen(
        moodTodayProvider,
        (_, value) {
          _ownedAction(owner, () {
            if (!_ownsData(owner, data)) return;
            _todayValue = value;
            _refreshData(owner, data);
          }, current: () => _ownsData(owner, data));
        },
        onError: (_, _) {
          if (_ownsData(owner, data)) _failOwner(owner);
        },
      );
      if (!_ownsData(owner, data)) return;
      data.history = owner.container.listen(
        moodHistoryProvider,
        (_, value) {
          _ownedAction(owner, () {
            if (!_ownsData(owner, data)) return;
            _historyValue = value;
            _refreshData(owner, data);
          }, current: () => _ownsData(owner, data));
        },
        onError: (_, _) {
          if (_ownsData(owner, data)) _failOwner(owner);
        },
      );
      if (!_ownsData(owner, data)) return;
      final today = data.today!.read();
      if (!_ownsData(owner, data)) return;
      final history = data.history!.read();
      if (!_ownsData(owner, data)) return;
      _todayValue = today;
      _historyValue = history;
      // Public scheduler drain only: future data may still be loading. The
      // private form retains its existing loading/error/retry/save behavior.
      await owner.container.pump();
      if (!_ownsData(owner, data)) return;
      _outsideBuild(owner, () {
        if (!_ownsData(owner, data)) return;
        final today = data.today!.read();
        if (!_ownsData(owner, data)) return;
        final history = data.history!.read();
        if (!_ownsData(owner, data)) return;
        _todayValue = today;
        _historyValue = history;
        _ready = true;
        setState(() {});
      }, current: () => _ownsData(owner, data));
      retained = true;
    } catch (_) {
      // The exact data attempt, not just its container, owns this failure.
      if (_ownsData(owner, data)) _failOwner(owner);
    } finally {
      if (!retained) {
        final wasCurrent = _ownsData(owner, data);
        data.close(); // Only this attempt's handles, even after a rebind.
        if (data.cleanupError != null &&
            wasCurrent &&
            _owns(owner) &&
            identical(owner.data, data) &&
            _sessionEpoch == data.generation) {
          _failOwner(owner);
        }
      }
    }
  }

  void _refreshData(_MoodRouteOwner owner, _MoodRouteData data) {
    _outsideBuild(owner, () {
      if (_ownsData(owner, data)) setState(() {});
    }, current: () => _ownsData(owner, data));
  }

  void _retry(_MoodRouteOwner failed) {
    if (!_isOwner(failed) || !_routeError) return;
    final container = failed.container;
    _releaseOwner();
    final owner = _MoodRouteOwner(container);
    _owner = owner;
    setState(() {});
    _outsideBuild(owner, () => _bindSession(owner, retry: true));
  }

  @override
  void dispose() {
    _releaseOwner();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final owner = _owner;
    if (_routeError && owner != null) {
      final l10n = AppLocalizations.of(context)!;
      return GlassScreenScaffold(
        title: l10n.todayMoodTitle,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: GlassSection(
            key: const ValueKey('mood-route-bind-error'),
            child: Row(
              children: [
                Expanded(
                  child: Text(l10n.error, style: LifeType.body(context)),
                ),
                TextButton(
                  key: const ValueKey('mood-route-bind-retry'),
                  onPressed: () => _retry(owner),
                  child: Text(l10n.brainMoodRetry),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final session = _sessionValue;
    if (!_ready || session == null || !session.isCurrent) {
      return const SizedBox.shrink();
    }
    return KeyedSubtree(
      key: ObjectKey(session),
      child: _MoodTrackerBody(
        todayState: _todayValue,
        historyState: _historyValue,
      ),
    );
  }
}

class _MoodTrackerBody extends ConsumerStatefulWidget {
  const _MoodTrackerBody({
    required this.todayState,
    required this.historyState,
  });

  final AsyncValue<MoodEntry?> todayState;
  final AsyncValue<List<MoodEntry>> historyState;

  @override
  ConsumerState<_MoodTrackerBody> createState() => _MoodTrackerScreenState();
}

enum _MoodFormLoadState { loading, error, ready }

class _MoodTrackerScreenState extends ConsumerState<_MoodTrackerBody>
    with SingleTickerProviderStateMixin, BrainPrivateState {
  int _selectedMood = 3; // 1-5 scale, default Normal
  double _energyLevel = 5.0;
  int? _anxietyLevel;
  final Set<String> _selectedEmotions = {};
  final Set<String> _selectedTriggers = {};
  final _gratitudeController = TextEditingController();
  final _journalController = TextEditingController();
  bool _saved = false;
  bool _saving = false;
  int _editRevision = 0;
  int? _journalEditRevision;
  int? _gratitudeEditRevision;
  int? _anxietyEditRevision;

  // A successful null result is ready too. A loading/error result is never
  // permission to interpret empty controllers as an intentional deletion.
  // The route's session boundary remounts this state on reset/owner revocation.
  bool _initialLoadComplete = false;

  /// The day this form was filled for. A form somebody has begun keeps it over
  /// midnight (and says so); an untouched or saved one moves on with today.
  late DateTime _formDay = ref.read(appDayProvider);

  /// The last edit made while [_formDay] was still today.
  DateTime? _editedOnFormDay;

  /// The edits that are stored; above it there is something not saved yet.
  int _savedRevision = 0;

  void _beginDay(DateTime day) {
    _formDay = day;
    _editedOnFormDay = null;
    _initialLoadComplete = false;
    _saved = false;
    _selectedMood = 3;
    _energyLevel = 5.0;
    _anxietyLevel = null;
    _selectedEmotions.clear();
    _selectedTriggers.clear();
    _journalController.clear();
    _gratitudeController.clear();
    _journalEditRevision = null;
    _gratitudeEditRevision = null;
    _anxietyEditRevision = null;
  }

  /// When the entry was made: now, or for a form begun on an earlier day the
  /// last moment it was edited there.
  DateTime _entryTime() {
    final now = ref.read(dayClockProvider)();
    if (AppDay.dayOf(now) == _formDay) return now;
    return _editedOnFormDay ?? _formDay;
  }

  bool get _canSave =>
      brainIsCurrent && _initialLoadComplete && !_saving && !_saved;

  void _edit(
    VoidCallback change, {
    bool journal = false,
    bool gratitude = false,
    bool anxiety = false,
  }) {
    if (!brainIsCurrent) return;
    setState(() {
      change();
      _editRevision++;
      final now = ref.read(dayClockProvider)();
      if (AppDay.dayOf(now) == _formDay) _editedOnFormDay = now;
      if (journal) _journalEditRevision = _editRevision;
      if (gratitude) _gratitudeEditRevision = _editRevision;
      if (anxiety) _anxietyEditRevision = _editRevision;
      _saved = false;
    });
  }

  late AnimationController _saveAnimController;
  late Animation<double> _saveScaleAnim;

  // Canonical emotion/trigger keys — stored internally and as `factors`;
  // displayed via localized labels (see `_emotionLabel` / `_triggerLabel`).
  static const _emotions = [
    'happy',
    'peaceful',
    'motivated',
    'worried',
    'stressed',
    'tired',
    'sad',
    'angry',
    'focused',
    'joyful',
    'grateful',
    'anxious',
  ];

  static const _triggers = [
    'work',
    'family',
    'health',
    'money',
    'relationship',
    'sleep',
    'other',
  ];

  static const _moodEmojis = ['😞', '😔', '😐', '😊', '😄'];
  List<Color> get _moodColors => [
    LifePalette.of(context).danger,
    LifePalette.of(context).warning,
    LifePalette.of(context).inkTertiary,
    LifePalette.of(context).success,
    LifePalette.of(context).accent,
  ];

  @override
  void initState() {
    super.initState();
    _saveAnimController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _saveScaleAnim = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _saveAnimController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _gratitudeController.dispose();
    _journalController.dispose();
    _saveAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final todayState = widget.todayState;
    final day = ref.watch(appDayProvider);
    // The value given here may still be the day before's in this very frame:
    // the form is filled from the next one on.
    final turned =
        day != _formDay && _editRevision == _savedRevision && !_saving;
    if (turned) _beginDay(day);
    // Riverpod retains previous data during reload. It must not rehydrate
    // the freshly cleared text controllers after a privacy reset.
    if (!turned &&
        !_initialLoadComplete &&
        !todayState.isLoading &&
        !todayState.hasError &&
        todayState.hasValue) {
      _initialLoadComplete = true;
      final today = todayState.value;
      // Hydrate each untouched field independently. A late read or retry must
      // never replace a draft, including an explicitly cleared dirty field.
      if (_journalEditRevision == null) {
        _journalController.text = today?.note ?? '';
      }
      if (_gratitudeEditRevision == null) {
        _gratitudeController.text = today?.gratitude ?? '';
      }
      if (_anxietyEditRevision == null) _anxietyLevel = today?.anxiety;
    }
    final loadState = _initialLoadComplete
        ? _MoodFormLoadState.ready
        : todayState.hasError && !todayState.isLoading
        ? _MoodFormLoadState.error
        : _MoodFormLoadState.loading;
    return GlassScreenScaffold(
      title: AppLocalizations.of(context)!.todayMoodTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          if (day != _formDay) ...[
            Text(
              MaterialLocalizations.of(context).formatFullDate(_formDay),
              key: const ValueKey('mood-form-day'),
              style: LifeType.label(context),
            ),
            const SizedBox(height: 12),
          ],
          if (loadState != _MoodFormLoadState.ready) ...[
            GlassSection(
              key: ValueKey(
                loadState == _MoodFormLoadState.loading
                    ? 'mood-form-loading'
                    : 'mood-form-load-error',
              ),
              child: Row(
                children: [
                  if (loadState == _MoodFormLoadState.loading) ...[
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      loadState == _MoodFormLoadState.loading
                          ? AppLocalizations.of(context)!.loading
                          : AppLocalizations.of(context)!.error,
                      style: LifeType.body(context),
                    ),
                  ),
                  if (loadState == _MoodFormLoadState.error)
                    TextButton(
                      key: const ValueKey('mood-form-retry'),
                      onPressed: () {
                        if (brainIsCurrent) ref.invalidate(moodTodayProvider);
                      },
                      child: Text(AppLocalizations.of(context)!.brainMoodRetry),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
          // 7-day trend mini chart
          _buildTrendChart(context),
          const SizedBox(height: 20),

          // Geçmiş günlük notları (kendi yazdıkların + Daylio'dan getirdiklerin)
          _buildRecentNotes(context),

          // Mood selector
          _buildMoodSelector(context),
          const SizedBox(height: 16),

          // Energy level
          GlassSection(
            child: _buildSlider(
              context: context,
              label: AppLocalizations.of(context)!.todayMoodEnergyLevel,
              value: _energyLevel,
              min: 1,
              max: 10,
              divisions: 9,
              activeColor: LifePalette.of(context).accent,
              onChanged: (v) => _edit(() => _energyLevel = v),
            ),
          ),
          const SizedBox(height: 12),

          // Anxiety level
          GlassSection(
            child: _buildSlider(
              context: context,
              label: AppLocalizations.of(context)!.todayMoodAnxietyLevel,
              sliderKey: const ValueKey('mood-form-anxiety'),
              value: _anxietyLevel?.toDouble() ?? 3.0,
              valueLabel: '${_anxietyLevel ?? '—'}/10',
              min: 1,
              max: 10,
              divisions: 9,
              activeColor: _anxietyLevel == null
                  ? LifePalette.of(context).inkSecondary
                  : _anxietyLevel! > 7
                  ? LifePalette.of(context).danger
                  : _anxietyLevel! > 4
                  ? LifePalette.of(context).warning
                  : LifePalette.of(context).success,
              onChanged: (v) =>
                  _edit(() => _anxietyLevel = v.round(), anxiety: true),
              // A deliberate selection of the placeholder position (3) also
              // counts, even when Slider suppresses an unchanged onChanged.
              onChangeEnd: (v) {
                if (_anxietyEditRevision == null ||
                    _anxietyLevel != v.round()) {
                  _edit(() => _anxietyLevel = v.round(), anxiety: true);
                }
              },
              semanticFormatter: (v) =>
                  _anxietyLevel == null && v == 3 ? '—/10' : '${v.round()}/10',
            ),
          ),
          const SizedBox(height: 16),

          // Emotion tags
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.todayMoodEmotionsHeader,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  // Chips carry a 48 dp hit box around a ~34 dp pill, so the
                  // visible gap between rows already comes from the box.
                  runSpacing: 0,
                  children: _emotions
                      .map(
                        (e) => _buildChip(
                          context: context,
                          label: _emotionLabel(context, e),
                          selected: _selectedEmotions.contains(e),
                          onTap: () => _edit(() {
                            if (_selectedEmotions.contains(e)) {
                              _selectedEmotions.remove(e);
                            } else {
                              _selectedEmotions.add(e);
                            }
                          }),
                          color: _emotionColor(e),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Stress triggers
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.todayMoodStressTriggersHeader,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 0,
                  children: _triggers
                      .map(
                        (t) => _buildChip(
                          context: context,
                          label: _triggerLabel(context, t),
                          selected: _selectedTriggers.contains(t),
                          onTap: () => _edit(() {
                            if (_selectedTriggers.contains(t)) {
                              _selectedTriggers.remove(t);
                            } else {
                              _selectedTriggers.add(t);
                            }
                          }),
                          color: LifePalette.of(context).accent,
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Gratitude note
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.todayMoodGratitudeHeader,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('mood-form-gratitude'),
                  controller: _gratitudeController,
                  onChanged: (_) => _edit(() {}, gratitude: true),
                  maxLines: 2,
                  style: LifeType.body(context),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(
                      context,
                    )!.todayMoodGratitudeHint,
                    hintStyle: LifeType.body(
                      context,
                    ).copyWith(color: LifePalette.of(context).inkTertiary),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Journal note
          GlassSection(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.todayMoodJournalNoteHeader,
                  style: LifeType.sectionLabel(context),
                ),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('mood-form-journal'),
                  controller: _journalController,
                  onChanged: (_) => _edit(() {}, journal: true),
                  maxLines: 4,
                  style: LifeType.body(context),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(
                      context,
                    )!.todayMoodJournalNoteHint,
                    hintStyle: LifeType.body(
                      context,
                    ).copyWith(color: LifePalette.of(context).inkTertiary),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Save button with animation
          ScaleTransition(
            scale: _saveScaleAnim,
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                key: const ValueKey('mood-form-save'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _saved
                      ? LifePalette.of(context).bgInset
                      : LifePalette.of(context).accent,
                  foregroundColor: _saved
                      ? LifePalette.of(context).inkSecondary
                      : LifePalette.of(context).bgPrimary,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: _canSave ? _save : null,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_saving)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else if (_saved)
                      const Icon(Icons.check_circle, size: 20)
                    else
                      const Icon(Icons.save_outlined, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      _saving
                          ? AppLocalizations.of(context)!.loading
                          : _saved
                          ? AppLocalizations.of(context)!.todaySaved
                          : AppLocalizations.of(context)!.todaySaveButton,
                      // LIFE-019b: düğmenin ön plan rengi (gövde yazısının koyu
                      // mürekkebi accent zeminde 1.6:1 idi).
                      style: LifeType.body(context).copyWith(
                        fontWeight: FontWeight.w600,
                        color: _saved
                            ? LifePalette.of(context).inkSecondary
                            : LifePalette.of(context).bgPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildTrendChart(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final days = [
      l10n.todayWeekdayShortMon,
      l10n.todayWeekdayShortTue,
      l10n.todayWeekdayShortWed,
      l10n.todayWeekdayShortThu,
      l10n.todayWeekdayShortFri,
      l10n.todayWeekdayShortSat,
      l10n.todayWeekdayShortSun,
    ];

    // Real mood history (last 30 days). Empty when nothing has been logged.
    final historyAsync = widget.historyState;

    return GlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.todaySectionLast7Days,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 16),
          historyAsync.when(
            loading: () => const SizedBox(
              height: 80,
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
            error: (_, _) => EmptyState(
              message: l10n.todayMoodTrendEmpty,
              icon: Icons.mood_outlined,
            ),
            data: (entries) {
              // Map logged moods to their day (yyyy-mm-dd) for fast lookup.
              final byDay = <String, int>{};
              for (final e in entries) {
                if (e.mood == 0) continue;
                final key = _dayKey(e.date);
                byDay.putIfAbsent(key, () => e.mood.clamp(0, 5));
              }
              if (byDay.isEmpty) {
                return EmptyState(
                  message: l10n.todayMoodTrendEmpty,
                  icon: Icons.mood_outlined,
                );
              }

              // Build the trailing 7-day window ending today.
              final now = ref.watch(appDayProvider);
              final windowDays = <String>[];
              final windowData = <int>[];
              for (final d in moodTrendCalendarWindow(now)) {
                windowDays.add(days[d.weekday - 1]);
                windowData.add(byDay[_dayKey(d)] ?? 0);
              }

              // Natural-height text rows surround a fixed 56px plot area.
              // Seven equal day slots keep bars and labels aligned when text
              // grows or labels wrap; the ListView provides vertical room.
              return Column(
                key: const ValueKey('mood-week-trend'),
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ExcludeSemantics(
                    child: Row(
                      children: List.generate(7, (i) {
                        final val = windowData[i];
                        return Expanded(
                          child: Text(
                            val > 0 ? _moodEmojis[val - 1] : '',
                            key: ValueKey('mood-trend-emoji-$i'),
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 14),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 56,
                    child: Row(
                      key: const ValueKey('mood-trend-bars'),
                      children: List.generate(7, (i) {
                        final val = windowData[i];
                        final isToday = i == 6;
                        final barHeight = val > 0
                            ? (val / 5 * 56).clamp(8.0, 56.0)
                            : 8.0;
                        final color = val > 0
                            ? _moodColors[val - 1]
                            : LifePalette.of(context).line;
                        return Expanded(
                          // Keep one accessible observation per day even
                          // though the visual text occupies separate rows.
                          child: Semantics(
                            key: ValueKey('mood-trend-observation-$i'),
                            container: true,
                            label: windowDays[i],
                            value: val > 0 ? _moodEmojis[val - 1] : null,
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                key: ValueKey('mood-trend-bar-$i'),
                                width: 22,
                                height: barHeight,
                                decoration: BoxDecoration(
                                  color: isToday
                                      ? color
                                      : color.withValues(
                                          alpha: val > 0 ? 0.5 : 1.0,
                                        ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 4),
                  ExcludeSemantics(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: List.generate(7, (i) {
                        final isToday = i == 6;
                        return Expanded(
                          child: Text(
                            windowDays[i],
                            key: ValueKey('mood-trend-label-$i'),
                            textAlign: TextAlign.center,
                            style: LifeType.caption(context).copyWith(
                              color: isToday
                                  ? LifePalette.of(context).inkPrimary
                                  : LifePalette.of(context).inkTertiary,
                              fontSize: 10,
                              fontWeight: isToday
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// v2 L-034/L-039 — günlük metninin GÖRÜNÜR yüzeyi.
  ///
  /// İki kaynak besler: kullanıcının bu ekranda yazdığı günlük/şükran notu ve
  /// Daylio içe aktarımıyla gelen yılların günlüğü ve günlük kaygı ölçümü.
  /// Not veya kaygı ölçümü yoksa bölüm tamamen gizlenir.
  Widget _buildRecentNotes(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final historyAsync = widget.historyState;
    if (historyAsync.isLoading) return const SizedBox.shrink();

    final entries =
        historyAsync.value
            ?.where(
              (e) =>
                  (e.note?.isNotEmpty ?? false) ||
                  (e.gratitude?.isNotEmpty ?? false) ||
                  e.anxiety != null,
            )
            .take(10)
            .toList() ??
        const <MoodEntry>[];
    if (entries.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: GlassSection(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.brainMoodHistoryRecentEntries,
              style: LifeType.sectionLabel(context),
            ),
            const SizedBox(height: 12),
            for (final e in entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (e.mood > 0) ...[
                      Text(
                        _moodEmojis[(e.mood - 1).clamp(0, 4)],
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${e.date.day.toString().padLeft(2, '0')}.${e.date.month.toString().padLeft(2, '0')}.${e.date.year}',
                            style: LifeType.caption(context),
                          ),
                          if (e.anxiety != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              '${l10n.todayMoodAnxietyLevel}: ${e.anxiety}/10',
                              key: ValueKey(
                                'mood-history-anxiety-${_dayKey(e.date)}',
                              ),
                              style: LifeType.body(context),
                            ),
                          ],
                          if (e.note != null) ...[
                            const SizedBox(height: 2),
                            Text(e.note!, style: LifeType.body(context)),
                          ],
                          if (e.gratitude != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              '${l10n.todayMoodGratitudeHeader}: ${e.gratitude}',
                              style: LifeType.caption(context).copyWith(
                                color: LifePalette.of(context).inkSecondary,
                              ),
                            ),
                          ],
                        ],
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

  Widget _buildMoodSelector(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final moodLabels = [
      l10n.todayMoodLabelVeryBad,
      l10n.todayMoodLabelBad,
      l10n.todayMoodLabelNormal,
      l10n.todayMoodLabelGood,
      l10n.todayMoodLabelVeryGood,
    ];
    return GlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.todayMoodSelectorHeader,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceEvenly,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: List.generate(5, (i) {
                final mood = i + 1;
                final isSelected = _selectedMood == mood;
                // LIFE-019b: announced as a button with its selected state;
                // the emoji is decorative, the label names the mood.
                return Semantics(
                  container: true,
                  button: true,
                  selected: isSelected,
                  child: GestureDetector(
                    key: ValueKey('mood-form-mood-$mood'),
                    onTap: () => _edit(() => _selectedMood = mood),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? _moodColors[i].withValues(alpha: 0.15)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        border: isSelected
                            ? Border.all(color: _moodColors[i], width: 2)
                            : Border.all(color: Colors.transparent, width: 2),
                      ),
                      child: Column(
                        children: [
                          ExcludeSemantics(
                            child: Text(
                              _moodEmojis[i],
                              style: TextStyle(fontSize: isSelected ? 36 : 28),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            moodLabels[i],
                            style: LifeType.caption(context).copyWith(
                              // LIFE-019b: same rule as the selected chip; in
                              // the light theme the selected label is darkened
                              // towards ink to reach at least 4.5 contrast.
                              color: isSelected
                                  ? (LifePalette.of(context).isDark
                                        ? _moodColors[i]
                                        : Color.lerp(
                                            _moodColors[i],
                                            LifePalette.of(context).inkPrimary,
                                            0.3,
                                          )!)
                                  : LifePalette.of(context).inkTertiary,
                              fontSize: 10,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlider({
    required BuildContext context,
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required Color activeColor,
    required ValueChanged<double> onChanged,
    Key? sliderKey,
    String? valueLabel,
    ValueChanged<double>? onChangeEnd,
    SemanticFormatterCallback? semanticFormatter,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              Text(
                label,
                style: LifeType.body(
                  context,
                ).copyWith(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: activeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  valueLabel ?? '${value.toInt()}/10',
                  style: LifeType.numCaption(context).copyWith(
                    color: activeColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: activeColor,
            inactiveTrackColor: LifePalette.of(context).line,
            thumbColor: activeColor,
            overlayColor: activeColor.withValues(alpha: 0.15),
            trackHeight: 4,
          ),
          child: Slider(
            key: sliderKey,
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            semanticFormatterCallback: semanticFormatter,
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ),
      ],
    );
  }

  Widget _buildChip({
    required BuildContext context,
    required String label,
    required bool selected,
    required VoidCallback onTap,
    required Color color,
  }) {
    // LIFE-019b: the chip is announced as a toggle button with its selected
    // state, and the tap area is at least kLifeTouchTarget (48x48) while the
    // visible pill keeps its size (centred inside the larger hit box).
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: kLifeTouchTarget,
            minHeight: kLifeTouchTarget,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: selected
                    ? color.withValues(alpha: 0.15)
                    : LifePalette.of(context).bgInset,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: selected ? color : LifePalette.of(context).line,
                  width: 1,
                ),
              ),
              child: Text(
                label,
                style: LifeType.caption(context).copyWith(
                  // LIFE-019b (decision 2026-12-16): in the light
                  // theme the selected text is darkened slightly towards ink
                  // so it reaches at least 4.5 contrast on the tinted pill.
                  color: selected
                      ? (LifePalette.of(context).isDark
                            ? color
                            : Color.lerp(
                                color,
                                LifePalette.of(context).inkPrimary,
                                0.3,
                              )!)
                      : LifePalette.of(context).inkSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _emotionColor(String emotion) {
    switch (emotion) {
      case 'happy':
      case 'joyful':
        return LifePalette.of(context).success;
      case 'peaceful':
      case 'grateful':
        return LifePalette.of(context).accent;
      case 'motivated':
      case 'focused':
        return LifePalette.of(context).accent;
      case 'worried':
      case 'anxious':
        return LifePalette.of(context).warning;
      case 'stressed':
      case 'angry':
        return LifePalette.of(context).danger;
      case 'tired':
      case 'sad':
        return LifePalette.of(context).domainLife;
      default:
        return LifePalette.of(context).inkSecondary;
    }
  }

  String _emotionLabel(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context)!;
    switch (key) {
      case 'happy':
        return l10n.todayMoodEmotionHappy;
      case 'peaceful':
        return l10n.todayMoodEmotionPeaceful;
      case 'motivated':
        return l10n.todayMoodEmotionMotivated;
      case 'worried':
        return l10n.todayMoodEmotionWorried;
      case 'stressed':
        return l10n.todayMoodEmotionStressed;
      case 'tired':
        return l10n.todayMoodEmotionTired;
      case 'sad':
        return l10n.todayMoodEmotionSad;
      case 'angry':
        return l10n.todayMoodEmotionAngry;
      case 'focused':
        return l10n.todayMoodEmotionFocused;
      case 'joyful':
        return l10n.todayMoodEmotionJoyful;
      case 'grateful':
        return l10n.todayMoodEmotionGrateful;
      case 'anxious':
        return l10n.todayMoodEmotionAnxious;
      default:
        return key;
    }
  }

  String _triggerLabel(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context)!;
    switch (key) {
      case 'work':
        return l10n.todayMoodTriggerWork;
      case 'family':
        return l10n.todayMoodTriggerFamily;
      case 'health':
        return l10n.todayMoodTriggerHealth;
      case 'money':
        return l10n.todayMoodTriggerMoney;
      case 'relationship':
        return l10n.todayMoodTriggerRelationship;
      case 'sleep':
        return l10n.todayMoodTriggerSleep;
      case 'other':
        return l10n.todayMoodTriggerOther;
      default:
        return key;
    }
  }

  Future<void> _save() async {
    // This synchronous guard also rejects two taps before the next rebuild.
    if (!_canSave) return;
    // Persist to the brain (mood + energy measurement cells). Emotions and
    // triggers are stored as `factors` so the correlation engine can use them.
    // Energy slider is 1-10; the brain stores a 1-5 scale, so map it.
    final energy1to5 = ((_energyLevel / 2).round()).clamp(1, 5);
    final factors = <String>[..._selectedEmotions, ..._selectedTriggers];
    final revision = _editRevision;
    final journalRevision = _journalEditRevision;
    final gratitudeRevision = _gratitudeEditRevision;
    final anxietyRevision = _anxietyEditRevision;
    final snapshot = MoodEntry(
      mood: _selectedMood.clamp(1, 5),
      energy: energy1to5,
      anxiety: anxietyRevision == null ? null : _anxietyLevel,
      factors: factors,
      date: _entryTime(),
      // null means untouched/preserve. A dirty empty string is a deliberate
      // deletion. Capture text once; editing during IO belongs to the next save.
      note: journalRevision == null ? null : _journalController.text.trim(),
      gratitude: gratitudeRevision == null
          ? null
          : _gratitudeController.text.trim(),
    );
    setState(() => _saving = true);

    try {
      await ref.read(moodBrainControllerProvider).submit(snapshot);
      if (!mounted || !brainIsCurrent) return;
      // Refresh today's entry + the trend chart.
      ref.invalidate(moodTodayProvider);
      ref.invalidate(moodHistoryProvider);
      // NOT: alanlar TEMİZLENMEZ — boş alan artık "sil" demek. Alanlar
      // bugünün kaydını gösterir; kullanıcı silmek isterse kendisi temizler.

      setState(() {
        _saving = false;
        // Clear only the field edit that this snapshot actually committed.
        if (_journalEditRevision == journalRevision)
          _journalEditRevision = null;
        if (_gratitudeEditRevision == gratitudeRevision) {
          _gratitudeEditRevision = null;
        }
        if (_anxietyEditRevision == anxietyRevision)
          _anxietyEditRevision = null;
        _savedRevision = revision;
        _saved = _editRevision == revision;
      });
      // The snapshot was saved, but a newer draft is still pending. Do not
      // label that new draft Saved or change/clear any of its controls.
      if (!_saved) return;
      _saveAnimController.forward().then((_) {
        if (brainIsCurrent) _saveAnimController.reverse();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.todayMoodSavedSnack,
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).bgPrimary),
          ),
          backgroundColor: LifePalette.of(context).success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } catch (_) {
      if (!mounted || !brainIsCurrent) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.todayMoodSaveError,
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).bgPrimary),
          ),
          backgroundColor: LifePalette.of(context).danger,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }
}
