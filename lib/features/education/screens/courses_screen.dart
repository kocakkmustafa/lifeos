import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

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
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Icon(Icons.add, size: 20, color: LifeTokens.inkSecondary),
              ),
            ),
          ),
        ],
      ),
      child: coursesAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: LifeTokens.accent)),
        error: (e, _) => Center(
          child: Text('—',
              style: LifeType.body(context)
                  .copyWith(color: LifeTokens.inkTertiary)),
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

  Widget _listView(BuildContext context, WidgetRef ref, AppLocalizations l10n,
      List<CourseData> courses) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      itemCount: courses.length,
      itemBuilder: (context, i) => _courseRow(
        context,
        ref,
        l10n,
        courses[i],
        showTopBorder: i > 0,
      ),
    );
  }

  Widget _courseRow(BuildContext context, WidgetRef ref, AppLocalizations l10n,
      CourseData course, {required bool showTopBorder}) {
    final hasPlatform =
        course.platform != null && course.platform!.isNotEmpty;
    // Tek türe filtrelenmiş görünümde tür etiketi her satırda tekrarlanırdı
    // ("Kitap · Yayınevi" × N) — filtre varken yalnız kaynak gösterilir.
    final subtitle = typeFilter != null
        ? (hasPlatform ? course.platform! : _typeLabel(l10n, course.type))
        : (hasPlatform
            ? '${_typeLabel(l10n, course.type)} · ${course.platform}'
            : _typeLabel(l10n, course.type));
    final pct = course.progressPct.clamp(0.0, 100.0);
    final hasCertificate =
        course.certificateUrl != null && course.certificateUrl!.isNotEmpty;

    return Dismissible(
      key: ValueKey(course.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        color: LifeTokens.danger,
        child: Text(l10n.coursesDeleteConfirmConfirm,
            style: LifeType.body(context).copyWith(
              color: LifeTokens.bgPrimary,
              fontWeight: FontWeight.w500,
            )),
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
      child: InkWell(
        onTap: () => context.push('/education/courses/${course.id}/edit'),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            border: Border(
                top: showTopBorder
                    ? const BorderSide(color: LifeTokens.line)
                    : BorderSide.none),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(course.name,
                              style: LifeType.h2(context)
                                  .copyWith(fontSize: 16)),
                        ),
                        if (pct >= 100)
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: hasCertificate
                                ? InkWell(
                                    onTap: () => _openCertificate(
                                        course.certificateUrl!),
                                    child: Tooltip(
                                      message: l10n.coursesCertificateOpen,
                                      child: const Icon(
                                        Icons.workspace_premium,
                                        size: 18,
                                        color: LifeTokens.accent,
                                      ),
                                    ),
                                  )
                                : const Icon(
                                    Icons.workspace_premium,
                                    size: 18,
                                    color: LifeTokens.accent,
                                  ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style:
                            LifeType.caption(context).copyWith(fontSize: 12)),
                    const SizedBox(height: 8),
                    ProgressLine(
                      label: '',
                      progress: pct / 100.0,
                      trailing: l10n.coursesProgressPct(pct.round()),
                      width: 0,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmDelete(
      BuildContext context, AppLocalizations l10n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifeTokens.bgPrimary,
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

  Future<void> _openCertificate(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    if (uri.scheme != 'http' && uri.scheme != 'https') return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // Sertifika linki açılamadı — sessizce yut, akışı bozma.
    }
  }

  static String _typeLabel(AppLocalizations l10n, String type) => switch (type) {
        'school' => l10n.courseTypeSchool,
        'online' => l10n.courseTypeOnline,
        'book' => l10n.courseTypeBook,
        // AI/Pomodoro yoluyla açılan kurslar bu türle gelir; eskiden
        // tanınmadığı için listede yanlışlıkla "Online kurs" yazıyordu.
        'self_study' => l10n.courseTypeSelfStudy,
        _ => l10n.courseTypeOnline,
      };
}
