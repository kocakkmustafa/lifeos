import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/app/di/owned_records_provider.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/features/health/data/models/med_management_model.dart';
import 'package:lifeos/features/health/data/models/nutrition_plan_model.dart';
import 'package:lifeos/features/health/data/models/routine_model.dart';
import 'package:lifeos/features/health/data/models/training_program_model.dart';
import 'package:lifeos/features/health/data/repositories/meds_management_repository.dart';
import 'package:lifeos/features/health/data/repositories/nutrition_management_repository.dart';
import 'package:lifeos/features/health/data/repositories/routine_management_repository.dart';
import 'package:lifeos/features/health/data/repositories/training_management_repository.dart';
import 'package:lifeos/features/health/domain/state/meds_management_state.dart';
import 'package:lifeos/features/health/domain/state/nutrition_management_state.dart';
import 'package:lifeos/features/health/domain/state/routine_management_state.dart';
import 'package:lifeos/features/health/domain/state/training_management_state.dart';

// ─── Repositories ─────────────────────────────────────────────────────────────

final routineManagementRepoProvider = Provider<RoutineManagementRepository>((
  ref,
) {
  ref.watch(ownedRecordsProvider);
  return RoutineManagementRepository();
});

final trainingManagementRepoProvider = Provider<TrainingManagementRepository>((
  ref,
) {
  ref.watch(ownedRecordsProvider);
  return TrainingManagementRepository();
});

final nutritionManagementRepoProvider = Provider<NutritionManagementRepository>(
  (ref) {
    ref.watch(ownedRecordsProvider);
    return NutritionManagementRepository();
  },
);

final medsManagementRepoProvider = Provider<MedsManagementRepository>((ref) {
  ref.watch(ownedRecordsProvider);
  return MedsManagementRepository();
});

// ─── Routine Management ──────────────────────────────────────────────────────

final routineManagementProvider =
    StateNotifierProvider<RoutineManagementNotifier, RoutineManagementState>((
      ref,
    ) {
      final repo = ref.watch(routineManagementRepoProvider);
      return RoutineManagementNotifier(repo);
    });

class RoutineManagementNotifier extends StateNotifier<RoutineManagementState> {
  RoutineManagementNotifier(this._repo)
    : super(const RoutineManagementState()) {
    load();
  }

  final RoutineManagementRepository _repo;
  static const _uuid = Uuid();

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final list = _repo.load();
      state = state.copyWith(routines: list, isLoading: false);
    } catch (e, st) {
      state = state.copyWith(error: appFailureFrom(e, st), isLoading: false);
    }
  }

  Future<void> add(RoutineModel item) async {
    final now = DateTime.now();
    final newItem = item.id.isEmpty
        ? item.copyWith(id: _uuid.v4(), createdAt: now, updatedAt: now)
        : item.copyWith(updatedAt: now);
    final list = [..._repo.load(), newItem];
    await _repo.saveAll(list); // yazma önce (meds'teki not)
    state = state.copyWith(routines: list);
  }

  Future<void> update(RoutineModel item) async {
    final list = _repo
        .load()
        .map(
          (e) => e.id == item.id ? item.copyWith(updatedAt: DateTime.now()) : e,
        )
        .toList();
    await _repo.saveAll(list); // yazma önce (meds'teki not)
    state = state.copyWith(routines: list);
  }

  Future<void> delete(String id) async {
    final list = _repo.load().where((e) => e.id != id).toList();
    await _repo.saveAll(list); // yazma önce (meds'teki not)
    state = state.copyWith(routines: list);
  }
}

// ─── Training Management ──────────────────────────────────────────────────────

final trainingManagementProvider =
    StateNotifierProvider<TrainingManagementNotifier, TrainingManagementState>((
      ref,
    ) {
      final repo = ref.watch(trainingManagementRepoProvider);
      return TrainingManagementNotifier(repo);
    });

class TrainingManagementNotifier
    extends StateNotifier<TrainingManagementState> {
  TrainingManagementNotifier(this._repo)
    : super(const TrainingManagementState()) {
    load();
  }

  final TrainingManagementRepository _repo;
  static const _uuid = Uuid();

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final list = _repo.load();
      state = state.copyWith(programs: list, isLoading: false);
    } catch (e, st) {
      state = state.copyWith(error: appFailureFrom(e, st), isLoading: false);
    }
  }

  Future<void> add(TrainingProgramModel item) async {
    final now = DateTime.now();
    final newItem = item.id.isEmpty
        ? item.copyWith(id: _uuid.v4(), createdAt: now, updatedAt: now)
        : item.copyWith(updatedAt: now);
    final list = [..._repo.load(), newItem];
    await _repo.saveAll(list); // yazma önce (meds'teki not)
    state = state.copyWith(programs: list);
  }

  Future<void> update(TrainingProgramModel item) async {
    final list = _repo
        .load()
        .map(
          (e) => e.id == item.id ? item.copyWith(updatedAt: DateTime.now()) : e,
        )
        .toList();
    await _repo.saveAll(list); // yazma önce (meds'teki not)
    state = state.copyWith(programs: list);
  }

  Future<void> delete(String id) async {
    final list = _repo.load().where((e) => e.id != id).toList();
    await _repo.saveAll(list); // yazma önce (meds'teki not)
    state = state.copyWith(programs: list);
  }
}

// ─── Nutrition Management ────────────────────────────────────────────────────

final nutritionManagementProvider =
    StateNotifierProvider<
      NutritionManagementNotifier,
      NutritionManagementState
    >((ref) {
      final repo = ref.watch(nutritionManagementRepoProvider);
      return NutritionManagementNotifier(repo);
    });

class NutritionManagementNotifier
    extends StateNotifier<NutritionManagementState> {
  NutritionManagementNotifier(this._repo)
    : super(const NutritionManagementState()) {
    load();
  }

  final NutritionManagementRepository _repo;
  static const _uuid = Uuid();

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final list = _repo.load();
      state = state.copyWith(plans: list, isLoading: false);
    } catch (e, st) {
      state = state.copyWith(error: appFailureFrom(e, st), isLoading: false);
    }
  }

  Future<void> add(NutritionPlanModel item) async {
    final now = DateTime.now();
    final newItem = item.id.isEmpty
        ? item.copyWith(id: _uuid.v4(), createdAt: now, updatedAt: now)
        : item.copyWith(updatedAt: now);
    final list = [..._repo.load(), newItem];
    await _repo.saveAll(list); // yazma önce (meds'teki not)
    state = state.copyWith(plans: list);
  }

  Future<void> update(NutritionPlanModel item) async {
    final list = _repo
        .load()
        .map(
          (e) => e.id == item.id ? item.copyWith(updatedAt: DateTime.now()) : e,
        )
        .toList();
    await _repo.saveAll(list); // yazma önce (meds'teki not)
    state = state.copyWith(plans: list);
  }

  Future<void> delete(String id) async {
    final list = _repo.load().where((e) => e.id != id).toList();
    await _repo.saveAll(list); // yazma önce (meds'teki not)
    state = state.copyWith(plans: list);
  }
}

// ─── Meds Management ──────────────────────────────────────────────────────────

final medsManagementProvider =
    StateNotifierProvider<MedsManagementNotifier, MedsManagementState>((ref) {
      final repo = ref.watch(medsManagementRepoProvider);
      return MedsManagementNotifier(repo);
    });

class MedsManagementNotifier extends StateNotifier<MedsManagementState> {
  MedsManagementNotifier(this._repo) : super(const MedsManagementState()) {
    load();
  }

  final MedsManagementRepository _repo;
  static const _uuid = Uuid();

  Future<void> load() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final list = _repo.load();
      state = state.copyWith(items: list, isLoading: false);
    } catch (e, st) {
      state = state.copyWith(error: appFailureFrom(e, st), isLoading: false);
    }
  }

  Future<void> add(MedManagementModel item) async {
    final now = DateTime.now();
    final newItem = item.id.isEmpty
        ? item.copyWith(id: _uuid.v4(), createdAt: now, updatedAt: now)
        : item.copyWith(updatedAt: now);
    final list = [..._repo.load(), newItem];
    // v2 B-P0 (denetim 2026-07-29): eskiden state ÖNCE güncellenip sonra
    // yazılıyordu — diske yazma patlarsa bellek "kaydedildi" sanıyor, liste
    // hiç kaydedilmemiş ögeyi gösteriyordu (bellek/disk split-brain).
    // Yazma ÖNCE; istisna çağırana taşınır, state yalnız başarıda değişir.
    await _repo.saveAll(list);
    state = state.copyWith(items: list);
  }

  Future<void> update(MedManagementModel item) async {
    final list = _repo
        .load()
        .map(
          (e) => e.id == item.id ? item.copyWith(updatedAt: DateTime.now()) : e,
        )
        .toList();
    await _repo.saveAll(list); // yazma önce (yukarıdaki not)
    state = state.copyWith(items: list);
  }

  Future<void> delete(String id) async {
    final list = _repo.load().where((e) => e.id != id).toList();
    await _repo.saveAll(list); // yazma önce (yukarıdaki not)
    state = state.copyWith(items: list);
  }
}
