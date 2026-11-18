import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/education/widgets/course_row.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_egitim_a.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/education/courses` ve `/education/books` (tuval Egitim2/Egitim3) —
/// salt okur kurs/kitap listesi. Ekleme, düzeltme, silme formu yok.
///
/// `/education/books` aynı depoyu `typeFilter: 'book'` ile gösterir; ikinci
/// bir depo açılmaz. Veri Drift `courses` tablosundan (coursesListProvider)
/// gelir. Sohbet kurs/kitap OLUŞTURAMAZ (yalnız çalışma kaydı yazar) — bu
/// yüzden bağlantı "Sohbette sor"dur ve hiçbir ekleme vaat edilmez.
class CoursesScreen extends ConsumerWidget {
  const CoursesScreen({super.key, this.typeFilter});

  /// Yalnız bu `Courses.type` değerini gösterir. `null` = filtresiz (hepsi).
  final String? typeFilter;

  bool get _isBooks => typeFilter == 'book';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = LifeStrings.of(context);
    final async = ref.watch(coursesListProvider);
    return LifeScreenScaffold(
      title: _isBooks ? s.eduBooksTitle : s.eduCoursesTitle,
      showBack: true,
      child: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            LifeCard(
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.eduLoadError, style: LifeType.caption(context)),
                    const SizedBox(height: 8),
                    LifeChip(
                      label: s.eduRetry,
                      onTap: () => ref.invalidate(coursesListProvider),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        data: (courses) {
          final visible = typeFilter == null
              ? courses
              : courses.where((c) => c.type == typeFilter).toList();
          return _body(context, s, visible);
        },
      ),
    );
  }

  bool _isDone(CourseData c) => c.progressPct.isFinite && c.progressPct >= 100;

  Widget _list(BuildContext context, String title, List<CourseData> items) {
    return LifeCard(
      title: title,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            CourseRow(
              key: ValueKey(items[i].id),
              course: items[i],
              typeFilter: typeFilter,
              showTopBorder: i > 0,
            ),
        ],
      ),
    );
  }

  Widget _body(BuildContext context, LifeStrings s, List<CourseData> visible) {
    final ongoing = visible.where((c) => !_isDone(c)).toList();
    final finished = visible.where(_isDone).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        if (visible.isEmpty)
          LifeCard(
            child: SizedBox(
              width: double.infinity,
              child: Text(
                _isBooks ? s.eduBooksEmpty : s.eduCoursesEmpty,
                style: LifeType.caption(context),
              ),
            ),
          )
        else ...[
          LifeHeroCard(
            label: _isBooks ? s.eduBooksTitle : s.eduCoursesTitle,
            value: '${ongoing.length}',
            caption: _isBooks
                ? s.eduBooksSummary(ongoing.length)
                : s.eduCoursesSummary(ongoing.length),
          ),
          if (ongoing.isNotEmpty) ...[
            const SizedBox(height: LifeTokens.space4),
            _list(context, s.eduOngoing, ongoing),
          ],
          if (finished.isNotEmpty) ...[
            const SizedBox(height: LifeTokens.space4),
            _list(context, s.eduFinished, finished),
          ],
        ],
        const SizedBox(height: LifeTokens.space4),
        LifeChatLink(label: s.chatAsk),
      ],
    );
  }
}
