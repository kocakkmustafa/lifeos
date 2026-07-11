import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';
import 'package:lifeos/shared/widgets/glass_button.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';

// Formerly `_bodySmall` / `.label` / `.manrope(...)` — inlined
// here since the bridge is gone; values unchanged.
const _bodySmall = TextStyle(
  fontSize: 12,
  fontWeight: FontWeight.w400,
  color: LifeTokens.inkTertiary,
  height: 1.4,
);

const _label = TextStyle(
  fontSize: 11,
  fontWeight: FontWeight.w600,
  color: LifeTokens.inkTertiary,
  letterSpacing: 0.5,
  height: 1.3,
);

TextStyle _manrope({
  double? fontSize,
  FontWeight? fontWeight,
  Color? color,
  double? letterSpacing,
  double? height,
}) =>
    GoogleFonts.fraunces(
      fontSize: fontSize,
      fontWeight: fontWeight ?? FontWeight.w500,
      color: color ?? LifeTokens.inkPrimary,
      letterSpacing: letterSpacing,
      height: height,
    );

/// Single blood marker — reference range visualization + education.
class MarkerDetailScreen extends StatelessWidget {
  final String markerId;
  const MarkerDetailScreen({super.key, required this.markerId});

  @override
  Widget build(BuildContext context) {
    final marker = findMarker(markerId);
    if (marker == null) {
      return Scaffold(
        backgroundColor: LifeTokens.bgPrimary,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: Center(
          child: Text(AppLocalizations.of(context)!.healthMarkerNotFound,
              style: const TextStyle(color: LifeTokens.inkPrimary)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: LifeTokens.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: LifeTokens.inkPrimary, size: 20),
          onPressed: () => context.pop(),
        ),
        title: Text(marker.shortName,
            style: _manrope(
                fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            _HeroCard(marker: marker),
            const SizedBox(height: 16),
            _RangeCard(marker: marker),
            const SizedBox(height: 16),
            _ImpactCard(marker: marker),
            const SizedBox(height: 24),
            GlassButton(
              label: AppLocalizations.of(context)!.healthEnterNewValue,
              icon: Icons.add_rounded,
              variant: GlassButtonVariant.primary,
              expand: true,
              onPressed: () {
                HapticFeedback.lightImpact();
                context.push('/health/bloodwork/entry?marker=${marker.id}');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final BloodMarker marker;
  const _HeroCard({required this.marker});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(LifeTokens.radiusSheet),
                  color: LifeTokens.accent.withValues(alpha: 0.12),
                  border: Border.all(
                      color: LifeTokens.accent.withValues(alpha: 0.3)),
                ),
                child: Icon(marker.category.icon,
                    color: LifeTokens.accent, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(marker.name,
                        style: _manrope(
                            fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                        marker.category
                            .labelOf(AppLocalizations.of(context)!),
                        style: _label
                            .copyWith(color: LifeTokens.accent)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(marker.description, style: _bodySmall),
        ],
      ),
    );
  }
}

class _RangeCard extends StatelessWidget {
  final BloodMarker marker;
  const _RangeCard({required this.marker});

  @override
  Widget build(BuildContext context) {
    final oLow = marker.optimalLow ?? marker.refLow;
    final oHigh = marker.optimalHigh ?? marker.refHigh;
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AppLocalizations.of(context)!.healthReferenceRange,
              style: _manrope(
                  fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 14),
          _RangeBar(marker: marker),
          const SizedBox(height: 16),
          _RangeLabels(
              refLow: marker.refLow,
              refHigh: marker.refHigh,
              unit: marker.unit),
          const SizedBox(height: 14),
          Row(
            children: [
              _StatusChip(
                  status: BloodMarkerStatus.low,
                  label: AppLocalizations.of(context)!.healthStatusLow),
              const SizedBox(width: 8),
              _StatusChip(
                  status: BloodMarkerStatus.optimal,
                  label: AppLocalizations.of(context)!.healthStatusOptimal),
              const SizedBox(width: 8),
              _StatusChip(
                  status: BloodMarkerStatus.borderline,
                  label: AppLocalizations.of(context)!.healthStatusBorderlineLong),
              const SizedBox(width: 8),
              _StatusChip(
                  status: BloodMarkerStatus.high,
                  label: AppLocalizations.of(context)!.healthStatusHigh),
            ],
          ),
          if (marker.optimalLow != null || marker.optimalHigh != null) ...[
            const SizedBox(height: 14),
            Text(
              'Optimal: ${oLow.toStringAsFixed(oLow < 10 ? 1 : 0)} – '
              '${oHigh.toStringAsFixed(oHigh < 10 ? 1 : 0)} ${marker.unit}',
              style: _bodySmall
                  .copyWith(color: LifeTokens.accent),
            ),
          ],
        ],
      ),
    );
  }
}

class _RangeBar extends StatelessWidget {
  final BloodMarker marker;
  const _RangeBar({required this.marker});

  @override
  Widget build(BuildContext context) {
    final oLow = marker.optimalLow ?? marker.refLow;
    final oHigh = marker.optimalHigh ?? marker.refHigh;
    final span = marker.refHigh - marker.refLow;
    final optLowPct = span > 0
        ? ((oLow - marker.refLow) / span).clamp(0.0, 1.0)
        : 0.0;
    final optHighPct = span > 0
        ? ((oHigh - marker.refLow) / span).clamp(0.0, 1.0)
        : 1.0;

    return LayoutBuilder(
      builder: (ctx, c) {
        final w = c.maxWidth;
        return SizedBox(
          height: 14,
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF3B82F6), // low — blue
                      Color(0xFFC86B3C), // optimal — lime
                      Color(0xFFC86B3C),
                      Color(0xFFEF4444), // high — red
                    ],
                    stops: [0.0, 0.25, 0.75, 1.0],
                  ),
                ),
              ),
              // Optimal band markers
              Positioned(
                left: (w * optLowPct).clamp(0, w - 2),
                top: -4,
                child: Container(
                    width: 2, height: 22, color: LifeTokens.onAccent),
              ),
              Positioned(
                left: (w * optHighPct).clamp(0, w - 2),
                top: -4,
                child: Container(
                    width: 2, height: 22, color: LifeTokens.onAccent),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RangeLabels extends StatelessWidget {
  final double refLow;
  final double refHigh;
  final String unit;
  const _RangeLabels(
      {required this.refLow, required this.refHigh, required this.unit});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('${refLow.toStringAsFixed(refLow < 10 ? 2 : 0)} $unit',
            style: _bodySmall
                .copyWith(color: LifeTokens.inkSecondary)),
        Text('${refHigh.toStringAsFixed(refHigh < 10 ? 2 : 0)} $unit',
            style: _bodySmall
                .copyWith(color: LifeTokens.inkSecondary)),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final BloodMarkerStatus status;
  final String label;
  const _StatusChip({required this.status, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: status.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: status.color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
                shape: BoxShape.circle, color: status.color),
          ),
          const SizedBox(width: 5),
          Text(label,
              style: TextStyle(
                  color: status.color,
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _ImpactCard extends StatelessWidget {
  final BloodMarker marker;
  const _ImpactCard({required this.marker});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ImpactRow(
            color: const Color(0xFF3B82F6),
            icon: Icons.arrow_downward_rounded,
            title: AppLocalizations.of(context)!.healthWhenLow,
            body: marker.lowImpact,
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: LifeTokens.line),
          const SizedBox(height: 14),
          _ImpactRow(
            color: const Color(0xFFEF4444),
            icon: Icons.arrow_upward_rounded,
            title: AppLocalizations.of(context)!.healthWhenHigh,
            body: marker.highImpact,
          ),
          const SizedBox(height: 16),
          Text(
            AppLocalizations.of(context)!.healthImpactDisclaimer,
            style: _bodySmall.copyWith(
                color: LifeTokens.inkTertiary, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}

class _ImpactRow extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String title;
  final String body;
  const _ImpactRow(
      {required this.color,
      required this.icon,
      required this.title,
      required this.body});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: 0.15),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: _manrope(
                      fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(body, style: _bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
