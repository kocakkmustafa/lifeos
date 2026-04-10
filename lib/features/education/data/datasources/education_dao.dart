import 'package:drift/drift.dart';

import '../../../../shared/database/app_database.dart';
import '../../../../shared/database/tables.dart';

part 'education_dao.g.dart';

@DriftAccessor(tables: [StudySessions, Books, Courses, Flashcards, FlashcardReviews])
class EducationDao extends DatabaseAccessor<AppDatabase>
    with _$EducationDaoMixin {
  EducationDao(super.db);

  // ── Study Sessions ──────────────────────────────────────────────

  Future<List<StudySession>> getStudySessions(
          int userId, DateTime start, DateTime end) =>
      (select(studySessions)
            ..where((t) =>
                t.userId.equals(userId) &
                t.startedAt.isBiggerOrEqualValue(start) &
                t.startedAt.isSmallerOrEqualValue(end))
            ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
          .get();

  Future<int> insertStudySession(StudySessionsCompanion session) =>
      into(studySessions).insert(session);

  Future<bool> updateStudySession(StudySessionsCompanion session) =>
      update(studySessions).replace(session);

  Future<int> deleteStudySession(int id) =>
      (delete(studySessions)..where((t) => t.id.equals(id))).go();

  // ── Books ───────────────────────────────────────────────────────

  Future<List<Book>> getBooks(int userId) =>
      (select(books)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<List<Book>> getBooksByStatus(int userId, String status) =>
      (select(books)
            ..where(
                (t) => t.userId.equals(userId) & t.status.equals(status))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<int> insertBook(BooksCompanion book) => into(books).insert(book);

  Future<bool> updateBook(BooksCompanion book) =>
      update(books).replace(book);

  Future<int> deleteBook(int id) =>
      (delete(books)..where((t) => t.id.equals(id))).go();

  // ── Courses ─────────────────────────────────────────────────────

  Future<List<Course>> getCourses(int userId) =>
      (select(courses)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<int> insertCourse(CoursesCompanion course) =>
      into(courses).insert(course);

  Future<bool> updateCourse(CoursesCompanion course) =>
      update(courses).replace(course);

  Future<int> deleteCourse(int id) =>
      (delete(courses)..where((t) => t.id.equals(id))).go();

  // ── Flashcards ──────────────────────────────────────────────────

  Future<List<Flashcard>> getFlashcards(int userId) =>
      (select(flashcards)
            ..where((t) => t.userId.equals(userId))
            ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
          .get();

  Future<List<Flashcard>> getDueFlashcards(int userId, DateTime now) =>
      (select(flashcards)
            ..where((t) =>
                t.userId.equals(userId) &
                t.nextReviewAt.isSmallerOrEqualValue(now))
            ..orderBy([(t) => OrderingTerm.asc(t.nextReviewAt)]))
          .get();

  Future<int> insertFlashcard(FlashcardsCompanion card) =>
      into(flashcards).insert(card);

  Future<bool> updateFlashcard(FlashcardsCompanion card) =>
      update(flashcards).replace(card);

  Future<int> deleteFlashcard(int id) =>
      (delete(flashcards)..where((t) => t.id.equals(id))).go();

  // ── Flashcard Reviews ───────────────────────────────────────────

  Future<List<FlashcardReview>> getReviewsForCard(int cardId) =>
      (select(flashcardReviews)
            ..where((t) => t.flashcardId.equals(cardId))
            ..orderBy([(t) => OrderingTerm.desc(t.reviewedAt)]))
          .get();

  Future<int> insertReview(FlashcardReviewsCompanion review) =>
      into(flashcardReviews).insert(review);
}
