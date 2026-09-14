import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Shared persisted course/book presentation; deletion stays in CoursesScreen.
class CourseRow extends StatelessWidget {
  const CourseRow({
    super.key,
    required this.course,
    required this.showTopBorder,
    this.typeFilter,
  });

  final CourseData course;
  final bool showTopBorder;
  final String? typeFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasPlatform = course.platform != null && course.platform!.isNotEmpty;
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

    return InkWell(
      onTap: () => context.push('/education/courses/${course.id}/edit'),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            top: showTopBorder
                ? BorderSide(color: LifePalette.of(context).line)
                : BorderSide.none,
          ),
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
                        child: Text(
                          course.name,
                          style: LifeType.h2(context).copyWith(fontSize: 16),
                        ),
                      ),
                      if (pct >= 100)
                        Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: hasCertificate
                              ? InkWell(
                                  onTap: () =>
                                      _openCertificate(course.certificateUrl!),
                                  child: Tooltip(
                                    message: l10n.coursesCertificateOpen,
                                    child: Icon(
                                      Icons.workspace_premium,
                                      size: 18,
                                      color: LifePalette.of(context).accent,
                                    ),
                                  ),
                                )
                              : Icon(
                                  Icons.workspace_premium,
                                  size: 18,
                                  color: LifePalette.of(context).accent,
                                ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: LifeType.caption(context).copyWith(fontSize: 12),
                  ),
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
    );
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

  static String _typeLabel(AppLocalizations l10n, String type) =>
      switch (type) {
        'school' => l10n.courseTypeSchool,
        'online' => l10n.courseTypeOnline,
        'book' => l10n.courseTypeBook,
        // AI/Pomodoro yoluyla açılan kurslar bu türle gelir; eskiden
        // tanınmadığı için listede yanlışlıkla "Online kurs" yazıyordu.
        'self_study' => l10n.courseTypeSelfStudy,
        _ => l10n.courseTypeOnline,
      };
}
