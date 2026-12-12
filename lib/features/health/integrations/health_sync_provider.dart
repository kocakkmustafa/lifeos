import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';

// ─── DailyHealthSync ────────────────────────────────────────────────────────

/// Minimal snapshot of a day's health platform data.
/// Populated by [HealthSyncNotifier.syncNow] from the platform service.
class DailyHealthSync {
  final DateTime date;
  final int steps;
  final Map<String, int> sleepStages;
  final List<WorkoutRecord> workouts;
  final List<BiometricReading> biometrics;

  const DailyHealthSync({
    required this.date,
    required this.steps,
    required this.sleepStages,
    required this.workouts,
    required this.biometrics,
  });
}

// ─── HealthSyncState ────────────────────────────────────────────────────────

/// State model for health platform sync operations.
class HealthSyncState {
  final bool connected;
  final DateTime? lastSyncTime;
  final bool syncInProgress;
  final String? error;

  /// LIFE-177d: set only for caught exceptions; the raw cause stays in
  /// `cause` (shown behind "Details"), never in [error].
  final AppFailure? failure;
  final DailyHealthSync? dailyData;

  HealthSyncState({
    required this.connected,
    this.lastSyncTime,
    required this.syncInProgress,
    this.error,
    this.failure,
    this.dailyData,
  });

  HealthSyncState copyWith({
    bool? connected,
    DateTime? lastSyncTime,
    bool? syncInProgress,
    String? error,
    AppFailure? failure,
    DailyHealthSync? dailyData,
  }) {
    return HealthSyncState(
      connected: connected ?? this.connected,
      lastSyncTime: lastSyncTime ?? this.lastSyncTime,
      syncInProgress: syncInProgress ?? this.syncInProgress,
      error: error,
      failure: failure,
      dailyData: dailyData ?? this.dailyData,
    );
  }
}

// ─── HealthSyncNotifier ────────────────────────────────────────────────────

/// Notifier managing health platform sync state and operations.
class HealthSyncNotifier extends StateNotifier<HealthSyncState> {
  final HealthPlatformService _healthService;

  /// R2 (sağlık verisi işleme rızası, LIFE-155) DURUM kapısı: `false` iken bu
  /// bildirici platforma gitmez ve `consentRequiredError` yazar (ekran rıza
  /// satırına yönlendirir). Platform çağrılarının KENDİSİ servis düzeyinde de
  /// kapılıdır (`ConsentGatedHealthPlatformService`, `lib/app/di`): rutin
  /// eşitleme ve döngü takibi gibi bu bildiriciyi kullanmayan yollar da oradan
  /// geçer. Her çağrıda güncel kayıt okunur; geri çekme bir sonraki çağrıyı
  /// durdurur.
  final bool Function() _healthConsented;

  /// [HealthSyncState.error] değeri: izin kapalı. Ekran bunu rıza ekranına
  /// yönlendirir; İngilizce hata metni olarak gösterilmez.
  static const String consentRequiredError = 'consent_required';

  /// LIFE-177e: stable codes instead of English sentences (never shown raw).
  static const String platformUnavailableError = 'platform_unavailable';
  static const String permissionsDeniedError = 'permissions_denied';
  static const String notConnectedError = 'not_connected';
  final _lifetime = PrivateDataLifetime();
  bool get _current => mounted && _lifetime.isCurrent;

  @override
  void dispose() {
    _lifetime.dispose();
    super.dispose();
  }

  /// Hive key persisting whether the user has actually connected the health
  /// platform. We key `connected` on this — NOT on isAvailable() — because on
  /// iOS the availability probe returns true on any device even when the user
  /// has never granted HealthKit access. Using availability would mark the app
  /// "connected" at launch and auto-hide the Connect card, recreating Apple's
  /// 2.5.1 "HealthKit isn't a real/primary feature" rejection.
  static const String _connectedKey = 'health_connected';
  static const _syncTypes = [
    HealthDataType.steps,
    HealthDataType.heartRate,
    HealthDataType.sleepAnalysis,
    HealthDataType.workout,
    HealthDataType.weight,
    HealthDataType.bloodOxygen,
  ];

  HealthSyncNotifier(this._healthService, {required this._healthConsented})
    : super(HealthSyncState(connected: false, syncInProgress: false)) {
    _initialize();
  }

  /// Restore the persisted connection state. A fresh install (no persisted
  /// flag) starts disconnected so the Connect card is visible. On Apple this
  /// flag records completion of the user's connection request, not a READ
  /// permission receipt: HealthKit deliberately does not disclose READ grants.
  Future<void> _initialize() async {
    if (!_current) return;
    try {
      final wasConnected = HiveService.readSecureSetting(_connectedKey) == true;
      // Kayıtlı bağlantı R2 olmadan geçerli sayılmaz (LIFE-155: sağlık verisi
      // için ayrı açık rıza). Kalıcı bayrak silinmez; R2 verilince devam eder.
      if (wasConnected && !_healthConsented()) {
        state = state.copyWith(connected: false, error: consentRequiredError);
        return;
      }
      state = state.copyWith(connected: wasConnected);

      if (wasConnected) {
        // Previously connected — refresh today's data.
        await syncNow();
      }
    } catch (e, st) {
      if (!_current) return;
      state = state.copyWith(
        error: 'health_init_failed',
        failure: appFailureFrom(e, st),
      );
    }
  }

  /// Establish connection to health platform and request permissions.
  Future<bool> connect() async {
    if (!_current) return false;
    if (!_healthConsented()) {
      state = state.copyWith(error: consentRequiredError);
      return false;
    }
    try {
      state = state.copyWith(error: null);

      final available = await _healthService.isAvailable();
      if (!_current) return false;
      if (!available) {
        state = state.copyWith(error: platformUnavailableError);
        return false;
      }

      // Request only the data types consumed by syncNow().
      final permissions = await _healthService.requestPermissions(_syncTypes);
      if (!_current) return false;

      // Android needs a real grant. Apple can only confirm that the requested
      // READ prompt completed; notDetermined is not a claim of readable data.
      final connectedTypes = permissions.values
          .where(
            (p) =>
                p == HealthPermissionStatus.authorized ||
                p == HealthPermissionStatus.notDetermined,
          )
          .length;

      if (connectedTypes == 0) {
        state = state.copyWith(error: permissionsDeniedError);
        return false;
      }

      // Persist so the connection survives relaunch and the Connect card stays
      // hidden for returning users.
      await _lifetime.run(
        () => HiveService.writeSecureSetting(_connectedKey, true),
      );
      if (!_current) return false;
      state = state.copyWith(connected: true);

      // Auto-sync today's data
      await syncNow();

      return _current;
    } catch (e, st) {
      if (!_current) return false;
      state = state.copyWith(
        error: 'connection_failed',
        failure: appFailureFrom(e, st),
      );
      return false;
    }
  }

  /// Disconnect from health platform.
  Future<void> disconnect() async {
    if (!_current) return;
    try {
      await _lifetime.run(
        () => HiveService.writeSecureSetting(_connectedKey, false),
      );
    } on BackupOperationCancelled {
      return;
    }
    if (!_current) return;
    state = HealthSyncState(connected: false, syncInProgress: false);
  }

  /// Trigger a manual sync of today's health data.
  Future<void> syncNow() async {
    if (!_current) return;
    if (!_healthConsented()) {
      state = state.copyWith(error: consentRequiredError);
      return;
    }
    if (!state.connected) {
      state = state.copyWith(error: notConnectedError);
      return;
    }

    state = state.copyWith(syncInProgress: true, error: null);

    try {
      final permissions = await _healthService.checkPermissions(_syncTypes);
      if (!_current) return;
      bool canRead(HealthDataType type) =>
          permissions[type] == HealthPermissionStatus.authorized ||
          // Only Apple reports unknown READ grants. Keep its honest handshake
          // and attempt a read; empty samples must never be treated as denial.
          permissions[type] == HealthPermissionStatus.notDetermined;
      if (!_syncTypes.any(canRead)) {
        await _lifetime.run(
          () => HiveService.writeSecureSetting(_connectedKey, false),
        );
        if (!_current) return;
        state = HealthSyncState(
          connected: false,
          syncInProgress: false,
          error: permissions.values.contains(HealthPermissionStatus.denied)
              ? permissionsDeniedError
              : platformUnavailableError,
        );
        return;
      }
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final steps = canRead(HealthDataType.steps)
          ? await _healthService.fetchSteps(startOfDay, endOfDay)
          : 0;
      if (!_current) return;
      final sleepStages = canRead(HealthDataType.sleepAnalysis)
          ? await _healthService.fetchSleepStages(startOfDay)
          : <String, int>{};
      if (!_current) return;
      final workouts = canRead(HealthDataType.workout)
          ? await _healthService.fetchWorkouts(startOfDay, endOfDay)
          : <WorkoutRecord>[];
      if (!_current) return;
      final biometrics = <BiometricReading>[];
      for (final type in const [
        HealthDataType.heartRate,
        HealthDataType.weight,
        HealthDataType.bloodOxygen,
      ]) {
        if (!canRead(type)) continue;
        biometrics.addAll(
          await _healthService.fetchBiometrics(
            type: type,
            from: startOfDay,
            to: endOfDay,
          ),
        );
        if (!_current) return;
      }

      final dailyData = DailyHealthSync(
        date: startOfDay,
        steps: steps,
        sleepStages: sleepStages,
        workouts: workouts,
        biometrics: biometrics,
      );

      state = state.copyWith(
        syncInProgress: false,
        lastSyncTime: DateTime.now(),
        dailyData: dailyData,
        error: null,
      );
    } catch (e, st) {
      if (!_current) return;
      state = state.copyWith(
        syncInProgress: false,
        error: 'sync_failed',
        failure: appFailureFrom(e, st),
      );
    }
  }

  /// Get last synced data for a specific date.
  /// Currently returns the in-memory snapshot from [state.dailyData] when it
  /// matches the requested day; persistent lookup is not yet implemented.
  Future<DailyHealthSync?> getLastSyncData(DateTime date) async {
    if (!_current) return null;
    final data = state.dailyData;
    if (data == null) return null;
    if (data.date.year == date.year &&
        data.date.month == date.month &&
        data.date.day == date.day) {
      return data;
    }
    return null;
  }
}

// ─── Providers ───────────────────────────────────────────────────────────────

/// Singleton instance of the health platform service.
/// Override this in the composition root to inject the actual implementation.
final healthPlatformServiceProvider = Provider<HealthPlatformService>((ref) {
  throw UnimplementedError(
    'healthPlatformServiceProvider must be overridden with HealthPlatformServiceImpl',
  );
});

/// State notifier for health sync operations.
final healthSyncProvider =
    StateNotifierProvider<HealthSyncNotifier, HealthSyncState>((ref) {
      final service = ref.watch(healthPlatformServiceProvider);
      return HealthSyncNotifier(
        service,
        healthConsented: () => ref
            .read(consentSnapshotProvider)
            .isGranted(
              ConsentPurpose.health,
              accountId: ref.read(consentAccountIdProvider),
            ),
      );
    });

/// Consumer-friendly selectors for common health data
final healthSyncConnectedProvider = Provider<bool>((ref) {
  return ref.watch(healthSyncProvider).connected;
});

final healthSyncLastTimeProvider = Provider<DateTime?>((ref) {
  return ref.watch(healthSyncProvider).lastSyncTime;
});

final healthSyncInProgressProvider = Provider<bool>((ref) {
  return ref.watch(healthSyncProvider).syncInProgress;
});

final healthSyncErrorProvider = Provider<String?>((ref) {
  return ref.watch(healthSyncProvider).error;
});

final healthSyncDailyDataProvider = Provider<DailyHealthSync?>((ref) {
  return ref.watch(healthSyncProvider).dailyData;
});
