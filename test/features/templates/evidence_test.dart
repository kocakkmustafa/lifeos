import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/templates/data/template_registry.dart';
import 'package:lifeos/features/templates/models/preset_template.dart';

/// Slice 1 — science-backed evidence layer.
///
/// These tests guard the *integrity* of the curated knowledge library:
/// every seeded template must carry real citations, safety-critical
/// practices must surface a warning, and the honest evidence-grading
/// calibration (e.g. breathing protocols graded "preliminary", the
/// Ward-2017 overclaim corrected) must hold. No widget binding needed —
/// the library is pure in-memory Dart.
void main() {
  group('EvidenceCard model', () {
    test(
      'EvidenceLevel exposes 6 levels with non-empty label + description',
      () {
        expect(EvidenceLevel.values.length, 6);
        for (final level in EvidenceLevel.values) {
          expect(level.label.trim(), isNotEmpty);
          expect(level.description.trim(), isNotEmpty);
        }
      },
    );

    test('Citation & EvidenceCard are const-constructible', () {
      const card = EvidenceCard(
        level: EvidenceLevel.metaAnalysis,
        citations: [
          Citation(
            source: 'Doe J (2020) — Journal',
            level: EvidenceLevel.rct,
            url: 'https://example.org',
            finding: 'finding',
          ),
        ],
        caveat: 'caveat',
        safety: 'safety',
      );
      expect(card.level, EvidenceLevel.metaAnalysis);
      expect(card.citations.single.source, 'Doe J (2020) — Journal');
      expect(card.safety, 'safety');
    });
  });

  group('Seeded template evidence (data integrity)', () {
    final seeded = TemplateRegistry.all
        .where((t) => t.evidence != null)
        .toList();

    test('at least 20 templates carry structured evidence', () {
      expect(seeded.length, greaterThanOrEqualTo(20));
    });

    test('every evidence card has >=1 citation with a non-empty source', () {
      for (final t in seeded) {
        expect(
          t.evidence!.citations,
          isNotEmpty,
          reason: '${t.id} has evidence but no citations',
        );
        for (final c in t.evidence!.citations) {
          expect(
            c.source.trim(),
            isNotEmpty,
            reason: '${t.id} has a citation with an empty source',
          );
        }
      }
    });

    test('all citation URLs (when present) are valid http(s) links', () {
      for (final t in seeded) {
        for (final c in t.evidence!.citations) {
          final url = c.url;
          if (url != null) {
            expect(url, startsWith('http'), reason: '${t.id}: $url');
            expect(Uri.tryParse(url), isNotNull, reason: '${t.id}: $url');
          }
        }
      }
    });

    test('safety-critical templates expose a non-empty safety warning', () {
      for (final id in const ['wim_hof', '75_hard']) {
        final t = TemplateRegistry.byId(id);
        expect(t, isNotNull, reason: 'template "$id" not found');
        expect(
          t!.evidence?.safety,
          isNotNull,
          reason: '"$id" must carry a safety warning',
        );
        expect(t.evidence!.safety!.trim(), isNotEmpty);
      }
    });

    test('honest calibration: box & 4-7-8 breathing graded "preliminary"', () {
      for (final id in const ['box_breathing', '4_7_8_breathing']) {
        final t = TemplateRegistry.byId(id)!;
        expect(
          t.evidence!.level,
          EvidenceLevel.preliminary,
          reason: '"$id" lacks a direct RCT and must be graded preliminary',
        );
      }
    });

    test('digital_detox caveat corrects the reversed Ward-2017 claim', () {
      final t = TemplateRegistry.byId('digital_detox')!;
      expect(t.evidence!.caveat, isNotNull);
      expect(
        t.evidence!.caveat!.toLowerCase(),
        contains('ward'),
        reason: 'the overclaim correction must reference Ward (2017)',
      );
    });
  });
}
