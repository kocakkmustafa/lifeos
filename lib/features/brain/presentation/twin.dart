import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Brief D — Twin görselleştirme (handoff 2026-06-11, "Mürekkep-formu").
///
/// İlke: pet değil, SENİN ikizin. Yüz/göz yok (uncanny + çocuksu riski).
/// İhmal ASLA cezalandırmaz — yalnız yumuşak soluklaşma (Habitica
/// anti-pattern'i yasak). Form hassas veri kodlamaz; yalnız soyut
/// "doygunluk" sinyali taşır (widget gizlilik kuralının temeli).
enum TwinState { empty, sparse, rich, dormant }

/// Twin durumu — GERÇEK veriden türetilir (uydurma yok):
///  - son 14 günde kaç FARKLI günde sağlık logu var (Hive, senkron okuma)
///  - 0 gün → empty · 1–4 → sparse · 5+ → rich
///  - son log ≥7 gün önceyse → dormant (soluk, yavaş nefes)
final twinStateProvider = Provider<TwinState>((ref) {
  ref.watch(appDayProvider);
  try {
    final entries = HiveService.readRecentHealthEntries(14);
    final days = <String>{};
    String? lastDay;
    for (final e in entries) {
      final d = e['dateKey'] as String?;
      if (d == null) continue;
      days.add(d);
      if (lastDay == null || d.compareTo(lastDay) > 0) lastDay = d;
    }
    if (days.isEmpty) return TwinState.empty;
    final last = DateTime.tryParse(lastDay!);
    if (last != null && DateTime.now().difference(last).inDays >= 7) {
      return TwinState.dormant;
    }
    return days.length >= 5 ? TwinState.rich : TwinState.sparse;
  } catch (_) {
    return TwinState.empty; // Hive hazır değilse güvenli boş durum.
  }
});

/// Durum mikrocopy'si (D.6) — korelasyon ≠ nedensellik dili korunur.
String twinMicrocopy(AppLocalizations l10n, TwinState s) => switch (s) {
  TwinState.empty => l10n.twinStateEmpty,
  TwinState.sparse => l10n.twinStateSparse,
  TwinState.rich => l10n.twinStateRich,
  TwinState.dormant => l10n.twinStateDormant,
};

/// Tek varlık, 4 ölçek: Today mini (56) · Brain tam (96+) · widget
/// snapshot · onboarding doğum. Durum makinesi paylaşılır.
class Twin extends StatefulWidget {
  const Twin({
    super.key,
    required this.state,
    this.size = 96,
    this.threads = 0,
    this.insightPulse = false,
    this.semanticLabel,
  });

  final TwinState state;
  final double size;

  /// Dokunan domain iplikleri (0–5) — veri gelen domain sayısı.
  final int threads;

  /// Yeni güçlü korelasyon anı (D.3 "Yeni içgörü"): mount'ta TEK seferlik
  /// genişleyen+sönen nabız halkası (1.4s, spring DEĞİL). Reduced-motion'da
  /// tek opacity flash.
  final bool insightPulse;

  final String? semanticLabel;

  @override
  State<Twin> createState() => _TwinState();
}

class _TwinState extends State<Twin> with TickerProviderStateMixin {
  late final AnimationController _breath;

  /// İçgörü nabzı — tek seferlik (forward), spring değil (D.5).
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    // Nefes: temel canlılık. Dormant'ta daha yavaş (D.5).
    _breath = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.state == TwinState.dormant ? 6 : 4),
    )..repeat(reverse: true);
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (widget.insightPulse) _pulse.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant Twin old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) {
      _breath.duration = Duration(
        seconds: widget.state == TwinState.dormant ? 6 : 4,
      );
      _breath.repeat(reverse: true);
    }
    // Yeni içgörü tetiği (false→true) → halkayı bir kez oynat.
    if (widget.insightPulse && !old.insightPulse) _pulse.forward(from: 0);
  }

  @override
  void dispose() {
    _breath.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Reduced-motion (D.5): nefes durur, form statik son-durumda kalır.
    final reduce = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final child = reduce
        ? CustomPaint(
            size: Size.square(widget.size),
            painter: TwinPainter(
              palette: LifePalette.of(context),
              state: widget.state,
              threads: widget.threads,
              breath: 0.5,
              // Reduced-motion: nabız yerine kısa opacity flash.
              pulse: widget.insightPulse ? 0.5 : 0,
            ),
          )
        : AnimatedBuilder(
            animation: Listenable.merge([_breath, _pulse]),
            builder: (_, _) {
              final t = Curves.easeInOut.transform(_breath.value);
              final dormant = widget.state == TwinState.dormant;
              // Dormant: 0.98↔1.01 + opacity 0.7↔0.85 · diğerleri 1.00↔1.04.
              final scale = dormant ? 0.98 + 0.03 * t : 1.0 + 0.04 * t;
              return Opacity(
                opacity: dormant ? 0.7 + 0.15 * t : 1.0,
                child: Transform.scale(
                  scale: scale,
                  child: CustomPaint(
                    size: Size.square(widget.size),
                    painter: TwinPainter(
                      palette: LifePalette.of(context),
                      state: widget.state,
                      threads: widget.threads,
                      breath: t,
                      pulse: _pulse.isAnimating ? _pulse.value : 0,
                    ),
                  ),
                ),
              );
            },
          );
    return Semantics(
      label: widget.semanticLabel,
      child: SizedBox.square(dimension: widget.size, child: child),
    );
  }
}

/// Mürekkep-formu: hafif düzensiz Bézier blob (organik, yüz/göz YOK) +
/// durumla artan doygunluk + domain renkli iplik yayları.
class TwinPainter extends CustomPainter {
  TwinPainter({
    this.palette = LifePalette.light,
    required this.state,
    required this.threads,
    required this.breath,
    this.pulse = 0,
  });

  final LifePalette palette;
  final TwinState state;
  final int threads;
  final double breath;

  /// 0 → halka yok; 0..1 arası içgörü nabzı ilerlemesi (genişler + söner).
  final double pulse;

  List<Color> get _threadColors => [
    palette.domainHealth,
    palette.domainFinance,
    palette.domainEducation,
    palette.domainLife,
    palette.domainVehicle,
  ];

  double get _saturation => switch (state) {
    TwinState.empty => 0.30,
    TwinState.sparse => 0.60,
    TwinState.rich => 1.0,
    TwinState.dormant => 0.45,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final sat = _saturation;

    // Organik blob: 8 kontrol noktalı, deterministik düzensizlik (uncanny
    // yok — sabit tohum, titreme nefesle çok hafif).
    Path blob(double radius, double wobble) {
      final path = Path();
      const n = 8;
      final pts = <Offset>[];
      for (var i = 0; i < n; i++) {
        final a = (i / n) * 2 * math.pi;
        // Deterministik yarıçap varyasyonu (i'ye bağlı) + nefesle mikro oynama.
        final variance =
            1 + wobble * math.sin(i * 2.399) + 0.012 * breath * math.cos(a * 3);
        final rr = radius * variance;
        pts.add(c + Offset(math.cos(a), math.sin(a)) * rr);
      }
      path.moveTo(pts[0].dx, pts[0].dy);
      for (var i = 0; i < n; i++) {
        final p0 = pts[i];
        final p1 = pts[(i + 1) % n];
        final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
        path.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
      }
      path.close();
      return path;
    }

    // Katmanlar: dış hale → orta → çekirdek (mürekkep doygunluğu durumla).
    canvas.drawPath(
      blob(r * 0.98, 0.05),
      Paint()..color = palette.accentSoft.withValues(alpha: 0.55 * sat + 0.2),
    );
    canvas.drawPath(
      blob(r * 0.72, 0.07),
      Paint()..color = palette.accent.withValues(alpha: 0.30 * sat + 0.06),
    );
    canvas.drawPath(
      blob(r * 0.46, 0.09),
      Paint()..color = palette.accent.withValues(alpha: 0.55 * sat + 0.15),
    );

    // Domain iplikleri: blob üstünde ince yaylar — veri gelen domain başına 1.
    final tCount = threads.clamp(0, 5);
    for (var i = 0; i < tCount; i++) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = state == TwinState.dormant ? 1.0 : 1.6
        ..strokeCap = StrokeCap.round
        ..color = _threadColors[i].withValues(
          alpha: (state == TwinState.dormant ? 0.35 : 0.7) * sat + 0.15,
        );
      final start = (i * 1.25) + 0.4;
      final sweep = 1.1 + 0.25 * math.sin(i * 1.7);
      final rect = Rect.fromCircle(
        center: c.translate(3 * math.cos(i * 2.1), 3 * math.sin(i * 1.3)),
        radius: r * (0.58 + 0.09 * i / 5),
      );
      canvas.drawArc(rect, start, sweep, false, paint);
    }

    // İçgörü nabzı (D.3): genişleyen + sönen tek halka. scale 0→1,
    // opacity 0.4→0. Spring değil — düz easeOut.
    if (pulse > 0) {
      final p = Curves.easeOut.transform(pulse);
      final ringR = r * (0.5 + 0.55 * p);
      canvas.drawCircle(
        c,
        ringR,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = palette.accent.withValues(alpha: 0.4 * (1 - p)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant TwinPainter old) =>
      old.state != state ||
      old.threads != threads ||
      old.breath != breath ||
      old.pulse != pulse ||
      old.palette != palette;
}
