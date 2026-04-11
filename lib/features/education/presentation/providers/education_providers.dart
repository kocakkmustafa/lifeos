import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../data/datasources/education_dao.dart';

final educationDaoProvider = Provider<EducationDao>((ref) {
  return EducationDao(ref.watch(databaseProvider));
});

final booksListProvider = FutureProvider.autoDispose<List<Book>>((ref) async {
  final dao = ref.watch(educationDaoProvider);
  return dao.getBooks(1);
});

final coursesListProvider = FutureProvider.autoDispose<List<Course>>((ref) async {
  final dao = ref.watch(educationDaoProvider);
  return dao.getCourses(1);
});

final flashcardsListProvider = FutureProvider.autoDispose<List<Flashcard>>((ref) async {
  final dao = ref.watch(educationDaoProvider);
  return dao.getFlashcards(1);
});

final studySessionsProvider = FutureProvider.autoDispose<List<StudySession>>((ref) async {
  final dao = ref.watch(educationDaoProvider);
  final now = DateTime.now().toUtc();
  final start = now.subtract(const Duration(days: 7));
  return dao.getStudySessions(1, start, now);
});
