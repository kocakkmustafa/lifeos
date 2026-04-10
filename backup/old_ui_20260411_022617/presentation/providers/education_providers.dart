import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../shared/database/app_database.dart';
import '../../../today/presentation/providers/today_providers.dart';
import '../../data/datasources/education_dao.dart';

final educationDaoProvider = Provider<EducationDao>((ref) {
  return EducationDao(ref.watch(databaseProvider));
});

final booksListProvider = FutureProvider<List<Book>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return [];
  return ref.watch(educationDaoProvider).getBooks(userId);
});

final coursesListProvider = FutureProvider<List<Course>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return [];
  return ref.watch(educationDaoProvider).getCourses(userId);
});

final flashcardsListProvider = FutureProvider<List<Flashcard>>((ref) async {
  final userId = await ref.watch(currentUserIdProvider.future);
  if (userId < 0) return [];
  return ref.watch(educationDaoProvider).getFlashcards(userId);
});
