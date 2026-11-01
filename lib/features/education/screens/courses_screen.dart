import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/education/widgets/course_row.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/education/courses` — Gerçek kurs/sertifika listesi (v2 L8.2).
/// `DomainContentScreen(items: const [])` placeholder'ının yerini alır;
/// `assets_list_screen.dart` desenini taşır.
///
/// v2 L-045: `/education/books` de BU ekranı kullanır — `typeFilter: 'book'`
/// ile. Ayrı bir "kitap" deposu AÇILMAZ: `Courses.type` zaten `'book'`
/// değerini taşıyor ve `CourseFormScreen` o chip'i zaten çiziyor. İkinci bir
/// depo açmak split-brain üretirdi (aynı veri iki yerde, biri yazar biri
/// okur — L4 tek-yazar disiplini). Kitaplar listesi bir GÖRÜNÜMdür; filtresiz
/// `/education/courses` hepsini gösterdiği için hiçbir kayıt gizlenmez.
class CoursesScreen extends ConsumerWidget {
  const CoursesScreen({super.key, this.typeFilter});

  /// Yalnız bu `Courses.type` değerini gösterir. `null` = filtresiz (hepsi).
  final String? typeFilter;

  bool get _isBooks => typeFilter == 'book';

  String _title(AppLocalizations l10n) =>
      _isBooks ? l10n.educationPillBooks : l10n.coursesTitle;

  String _emptyMessage(AppLocalizations l10n) =>
      _isBooks ? l10n.educationBooksEmpty : l10n.coursesEmpty;

  String _addCta(AppLocalizations l10n) =>
      _isBooks ? l10n.booksAddCta : l10n.coursesEmptyCta;

  IconData get _emptyIcon =>
      _isBooks ? Icons.menu_book_outlined : Icons.school_outlined;

  /// Yeni kayıt formu — kitap görünümünden açıldığında tür ÖN-SEÇİLİ gelir.
  String get _newRoute =>
      _isBooks ? '/education/courses/new?type=book' : '/education/courses/new';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final coursesAsync = ref.watch(coursesListProvider);

    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: _title(l10n),
        sync: SyncStatus.synced,
        trailing: [
          Tooltip(
            message: _addCta(l10n),
            child: InkWell(
              onTap: () => context.push(_newRoute),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Icon(
                  Icons.add,
                  size: 20,
                  color: LifePalette.of(context).inkSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
      child: coursesAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(
            color: LifePalette.of(context).accent,
          ),
        ),
        error: (e, _) => Center(
          child: Text(
            '—',
            style: LifeType.body(
              context,
            ).copyWith(color: LifePalette.of(context).inkTertiary),
          ),
        ),
        data: (courses) {
          final visible = typeFilter == null
              ? courses
              : courses.where((c) => c.type == typeFilter).toList();
          return visible.isEmpty
              ? _emptyView(context)
              : _listView(context, ref, l10n, visible);
        },
      ),
    );
  }

  Widget _emptyView(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        const SizedBox(height: LifeTokens.space5),
        EmptyState(
          message: _emptyMessage(l10n),
          icon: _emptyIcon,
          cta: _addCta(l10n),
          onCta: () => context.push(_newRoute),
        ),
      ],
    );
  }

  Widget _listView(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    List<CourseData> courses,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      itemCount: courses.length,
      itemBuilder: (context, i) =>
          _courseRow(context, ref, l10n, courses[i], showTopBorder: i > 0),
    );
  }

  Widget _courseRow(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    CourseData course, {
    required bool showTopBorder,
  }) {
    return Dismissible(
      key: ValueKey(course.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        color: LifePalette.of(context).danger,
        child: Text(
          l10n.coursesDeleteConfirmConfirm,
          style: LifeType.body(context).copyWith(
            color: LifePalette.of(context).bgPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      // Silme burada, confirmDismiss İÇİNDE olur ve her zaman false döner —
      // Dismissible kendini asla dismiss etmez (async-sil sırasında
      // "dismissed ama hâlâ ağaçta" assertion riski yok). Onaylanan silme
      // sonrası liste `coursesListProvider` invalidate ile yenilenir; satır
      // veriden düşünce zaten görünümden kalkar.
      confirmDismiss: (_) async {
        final ok = await _confirmDelete(context, l10n);
        if (ok) {
          await ref.read(coursesRepositoryProvider).softDeleteCourse(course.id);
          ref.invalidate(coursesListProvider);
        }
        return false;
      },
      child: CourseRow(
        course: course,
        typeFilter: typeFilter,
        showTopBorder: showTopBorder,
      ),
    );
  }

  Future<bool> _confirmDelete(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifePalette.of(context).bgPrimary,
        title: Text(l10n.coursesDeleteConfirmTitle),
        content: Text(l10n.coursesDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.coursesDeleteConfirmCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.coursesDeleteConfirmConfirm),
          ),
        ],
      ),
    );
    return ok ?? false;
  }
}
