import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_egitim_a.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Kurs / kitap satırı (salt okur): ad, tür · kaynak, ilerleme çubuğu ve
/// `%62` yüzdesi. Düzeltme ve silme yolu bu ekranda yok; satır dokununca bir şey
/// açmaz. Yüzde metindir (çubuk rengi tek başına anlam taşımaz).
class CourseRow extends StatelessWidget {
  const CourseRow({
    super.key,
    required this.course,
    required this.showTopBorder,
    this.typeFilter,
  });

  final CourseData course;

  /// Satırlar arasındaki ince çizgi: true ise üstte çizgi çizilir.
  final bool showTopBorder;
  final String? typeFilter;

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final hasPlatform = course.platform != null && course.platform!.isNotEmpty;
    // Tek türe filtrelenmiş görünümde tür etiketi her satırda tekrarlanırdı
    // — filtre varken yalnız kaynak gösterilir.
    final subtitle = typeFilter != null
        ? (hasPlatform ? course.platform! : _typeLabel(s, course.type))
        : (hasPlatform
              ? '${_typeLabel(s, course.type)} · ${course.platform}'
              : _typeLabel(s, course.type));
    final raw = course.progressPct;
    final pct = raw.isFinite ? raw.clamp(0.0, 100.0) : 0.0;
    final done = pct >= 100;
    final hasCertificate =
        course.certificateUrl != null && course.certificateUrl!.isNotEmpty;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: showTopBorder ? Border(top: BorderSide(color: p.line)) : null,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: LifeRow.minHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(course.name, style: LifeType.body(context)),
                    Text(subtitle, style: LifeType.caption(context)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: LifeBar(
                            value: pct / 100.0,
                            semanticLabel: course.name,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          done ? s.eduDoneBadge : lifePercent(pct),
                          style: LifeType.numInline(
                            context,
                          ).copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (done && hasCertificate)
                Semantics(
                  button: true,
                  label: s.eduCertificateOpen,
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: () => _openCertificate(course.certificateUrl!),
                    child: SizedBox(
                      width: kLifeTouchTarget,
                      height: kLifeTouchTarget,
                      child: Icon(
                        Icons.workspace_premium_outlined,
                        size: 22,
                        color: p.accentText,
                      ),
                    ),
                  ),
                ),
            ],
          ),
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

  static String _typeLabel(LifeStrings s, String type) => switch (type) {
    'school' => s.eduTypeSchool,
    'online' => s.eduTypeOnline,
    'book' => s.eduTypeBook,
    'self_study' => s.eduTypeSelfStudy,
    _ => s.eduTypeOnline,
  };
}
