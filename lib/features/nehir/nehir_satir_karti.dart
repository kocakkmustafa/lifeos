// LIFE-UX-04 — Nehir satırı kartı. Yüzey: blur YOK (04-design §6); durum
// renkle değil biçimle ayrılır (kesik çizgi, simge, metin etiketi).
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/tokens.dart';

extension NehirDurumEtiketi on NehirStrings {
  /// §6 tek tablo: durum → etiket metni.
  String durumEtiketi(NehirDurum d) => switch (d) {
    NehirDurum.planlanan => statusPlanned,
    NehirDurum.algilandi => statusDetected,
    NehirDurum.onayli => statusConfirmed,
    NehirDurum.gerceklesen => statusDone,
    NehirDurum.cihazdan => statusDevice,
    NehirDurum.atlandi => statusSkipped,
  };

  String kaynakEtiketi(CaptureSource s) => switch (s) {
    CaptureSource.userManual => sourceManual,
    CaptureSource.importCsv => sourceImport,
    CaptureSource.healthkit => sourceHealth,
    CaptureSource.calendar => sourceCalendar,
    CaptureSource.photoOcr => sourcePhoto,
    CaptureSource.parsedAi => sourceAi,
  };
}

IconData nehirDurumSimgesi(NehirDurum d) => switch (d) {
  NehirDurum.planlanan => Icons.schedule,
  NehirDurum.algilandi => Icons.front_hand_outlined,
  NehirDurum.onayli => Icons.verified_outlined,
  NehirDurum.gerceklesen => Icons.check_circle_outline,
  NehirDurum.cihazdan => Icons.watch_outlined,
  NehirDurum.atlandi => Icons.skip_next_outlined,
};

class NehirSatirKarti extends StatelessWidget {
  const NehirSatirKarti({
    super.key,
    required this.satir,
    required this.strings,
    this.onTamamla,
    this.onAtla,
    this.onTap,
  });

  final NehirSatir satir;
  final NehirStrings strings;

  /// null → düğme PASİF (seçili gün bugün değil).
  final VoidCallback? onTamamla;
  final VoidCallback? onAtla;

  /// Aday satırı: ayrıntı sayfası.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final solid = AuroraSettings.solid(context);
    final yuksekKontrast = MediaQuery.highContrastOf(context);
    final algilandi = satir.durum == NehirDurum.algilandi;
    final etiket = strings.durumEtiketi(satir.durum);
    final fill = algilandi && !solid
        ? p.accentSoft.withValues(alpha: .4)
        : p.bgElevated;
    final width = yuksekKontrast ? 2.0 : 1.0;
    final borderColor = switch (satir.durum) {
      NehirDurum.planlanan => p.accent,
      NehirDurum.algilandi => p.inkSecondary,
      _ => p.line,
    };
    final radius = BorderRadius.circular(LifeTokens.radiusSm);
    final altMetin = [
      if (satir.rutinMi) strings.routineSource,
      if (satir.kaynak != null)
        '${strings.sourcePrefix}: ${strings.kaynakEtiketi(satir.kaynak!)}',
      if (satir.ayrinti != null) satir.ayrinti!,
    ].join(' · ');

    final govde = Padding(
      padding: const EdgeInsets.all(LifeTokens.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(satir.baslik, style: LifeType.body(context)),
          if (altMetin.isNotEmpty)
            Text(
              altMetin,
              style: LifeType.caption(context).copyWith(color: p.inkSecondary),
            ),
          const SizedBox(height: LifeTokens.space1),
          Semantics(
            label: '${strings.statusPrefix}: $etiket',
            container: true,
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    nehirDurumSimgesi(satir.durum),
                    size: 16,
                    color: p.inkSecondary,
                  ),
                  const SizedBox(width: LifeTokens.space1),
                  Text(
                    etiket,
                    style: LifeType.caption(context).copyWith(
                      color: p.inkPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (satir.rutinMi && satir.durum == NehirDurum.planlanan)
            Row(
              children: [
                _Dugme(
                  key: ValueKey('nehir-tamamla-${satir.rutinId}'),
                  etiket: strings.complete,
                  onPressed: onTamamla,
                ),
                const SizedBox(width: LifeTokens.space2),
                _Dugme(
                  key: ValueKey('nehir-atla-${satir.rutinId}'),
                  etiket: strings.skip,
                  onPressed: onAtla,
                ),
              ],
            ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: LifeTokens.space2),
      child: SizedBox(
        width: double.infinity,
        child: CustomPaint(
          foregroundPainter: algilandi
              ? _KesikKenar(color: borderColor, width: width, radius: radius)
              : null,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: radius,
              border: algilandi
                  ? null
                  : Border.all(color: borderColor, width: width),
            ),
            child: onTap == null
                ? govde
                : InkWell(
                    key: ValueKey('nehir-satir-${satir.id}'),
                    borderRadius: radius,
                    onTap: onTap,
                    child: govde,
                  ),
          ),
        ),
      ),
    );
  }
}

class _Dugme extends StatelessWidget {
  const _Dugme({super.key, required this.etiket, required this.onPressed});
  final String etiket;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
    child: TextButton(onPressed: onPressed, child: Text(etiket)),
  );
}

class _KesikKenar extends CustomPainter {
  _KesikKenar({required this.color, required this.width, required this.radius});
  final Color color;
  final double width;
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(radius.toRRect(Offset.zero & size).deflate(width / 2));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;
    for (final PathMetric m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 5), paint);
        d += 9;
      }
    }
  }

  @override
  bool shouldRepaint(_KesikKenar old) =>
      old.color != color || old.width != width || old.radius != radius;
}

/// Algılandı çerçevesi (§6): kesik çizgi + camsı dolgu; camı azalt/yüksek
/// kontrastta opak dolgu ve 2 dp kenar. Blur YOK.
class NehirAlgilandiCerceve extends StatelessWidget {
  const NehirAlgilandiCerceve({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final solid = AuroraSettings.solid(context);
    final radius = BorderRadius.circular(LifeTokens.radiusSm);
    return Padding(
      padding: const EdgeInsets.only(bottom: LifeTokens.space2),
      child: SizedBox(
        width: double.infinity,
        child: CustomPaint(
          foregroundPainter: _KesikKenar(
            color: p.inkSecondary,
            width: MediaQuery.highContrastOf(context) ? 2.0 : 1.0,
            radius: radius,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: solid ? p.bgElevated : p.accentSoft.withValues(alpha: .4),
              borderRadius: radius,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
