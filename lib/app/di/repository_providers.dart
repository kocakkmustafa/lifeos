import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/repositories/write/core_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/health_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/education_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/finance_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/life_write_repository_impl.dart';
import 'package:lifeos/data/repositories/write/cross_module_write_repository_impl.dart';
import 'package:lifeos/data/repositories/read/cross_module_read_repository_impl.dart';
import 'package:lifeos/data/repositories/read/health_read_repository_impl.dart';
import 'package:lifeos/data/repositories/read/finance_read_repository_impl.dart';
import 'package:lifeos/data/repositories/read/education_read_repository_impl.dart';
import 'package:lifeos/data/repositories/read/life_read_repository_impl.dart';
import 'package:lifeos/domain/repositories/write/core_write_repository.dart';
import 'package:lifeos/domain/repositories/write/health_write_repository.dart';
import 'package:lifeos/domain/repositories/write/education_write_repository.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart';
import 'package:lifeos/domain/repositories/write/life_write_repository.dart';
import 'package:lifeos/domain/repositories/write/cross_module_write_repository.dart';
import 'package:lifeos/domain/repositories/read/cross_module_read_repository.dart';
import 'package:lifeos/domain/repositories/read/health_read_repository.dart';
import 'package:lifeos/domain/repositories/read/finance_read_repository.dart';
import 'package:lifeos/domain/repositories/read/education_read_repository.dart';
import 'package:lifeos/domain/repositories/read/life_read_repository.dart';
import 'package:lifeos/domain/alignment/repositories/alignment_repository.dart';
import 'package:lifeos/data/alignment/alignment_repository_impl.dart';

/// Composition root: write repositories (domain interfaces) wired to impls.
final coreWriteRepositoryProvider = Provider<CoreWriteRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return CoreWriteRepositoryImpl(db);
});

final healthWriteRepositoryProvider = Provider<HealthWriteRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return HealthWriteRepositoryImpl(db);
});

final educationWriteRepositoryProvider = Provider<EducationWriteRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return EducationWriteRepositoryImpl(db);
});

final financeWriteRepositoryProvider = Provider<FinanceWriteRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return FinanceWriteRepositoryImpl(db);
});

final lifeWriteRepositoryProvider = Provider<LifeWriteRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return LifeWriteRepositoryImpl(db);
});

final crossModuleWriteRepositoryProvider = Provider<CrossModuleWriteRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return CrossModuleWriteRepositoryImpl(db);
});

/// Composition root: read repositories for dashboard / cross-module queries.
final crossModuleReadRepositoryProvider = Provider<CrossModuleReadRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return CrossModuleReadRepositoryImpl(db);
});

final healthReadRepositoryProvider = Provider<HealthReadRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return HealthReadRepositoryImpl(db);
});

final financeReadRepositoryProvider = Provider<FinanceReadRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return FinanceReadRepositoryImpl(db);
});

final educationReadRepositoryProvider = Provider<EducationReadRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return EducationReadRepositoryImpl(db);
});

final lifeReadRepositoryProvider = Provider<LifeReadRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return LifeReadRepositoryImpl(db);
});

final alignmentRepositoryProvider = Provider<AlignmentRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return AlignmentRepositoryImpl(db);
});
