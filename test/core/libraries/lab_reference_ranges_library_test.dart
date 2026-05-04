import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/libraries/lab_reference_ranges_library.dart';

void main() {
  group('LabReferenceRange — basic shape', () {
    test('library has 30 markers across 8 panels', () {
      expect(kLabReferenceRanges.length, 30);
      final panels = kLabReferenceRanges.map((r) => r.panel).toSet();
      expect(panels, {
        'lipid',
        'metabolic',
        'cbc',
        'thyroid',
        'vitamins',
        'inflammation',
        'hormones',
        'insulin',
      });
    });

    test('every marker has at least one band', () {
      for (final m in kLabReferenceRanges) {
        expect(m.bands, isNotEmpty, reason: 'marker ${m.id} has no bands');
      }
    });

    test('every marker has a non-empty source and evidence note', () {
      for (final m in kLabReferenceRanges) {
        expect(m.source.trim(), isNotEmpty, reason: '${m.id} missing source');
        expect(m.evidenceNote.trim(), isNotEmpty,
            reason: '${m.id} missing evidence note');
      }
    });
  });

  group('statusFor — boundary values', () {
    LabReferenceRange byId(String id) =>
        kLabReferenceRanges.firstWhere((r) => r.id == id);

    test('HbA1c — 5.6 normal, 5.7 prediabetes, 6.5 diabetes', () {
      final hba1c = byId('hba1c');
      expect(hba1c.statusFor(value: 5.6), LabStatus.optimal);
      expect(hba1c.statusFor(value: 5.7), LabStatus.borderlineHigh);
      expect(hba1c.statusFor(value: 6.4), LabStatus.borderlineHigh);
      expect(hba1c.statusFor(value: 6.5), LabStatus.high);
    });

    test('Fasting glucose — 70 normal, <70 hypoglycemia', () {
      final g = byId('fasting_glucose');
      expect(g.statusFor(value: 60), LabStatus.criticalLow);
      expect(g.statusFor(value: 70), LabStatus.normal);
      expect(g.statusFor(value: 99), LabStatus.normal);
      expect(g.statusFor(value: 100), LabStatus.borderlineHigh);
      expect(g.statusFor(value: 126), LabStatus.high);
    });

    test('LDL cholesterol — five bands map correctly', () {
      final ldl = byId('ldl_cholesterol');
      expect(ldl.statusFor(value: 99), LabStatus.optimal);
      expect(ldl.statusFor(value: 100), LabStatus.normal);
      expect(ldl.statusFor(value: 130), LabStatus.borderlineHigh);
      expect(ldl.statusFor(value: 160), LabStatus.high);
      expect(ldl.statusFor(value: 200), LabStatus.criticalHigh);
    });

    test('HDL — sex-specific cutoffs', () {
      final hdl = byId('hdl_cholesterol');
      // Male
      expect(hdl.statusFor(value: 39, userSex: 'M'), LabStatus.low);
      expect(hdl.statusFor(value: 40, userSex: 'M'), LabStatus.normal);
      expect(hdl.statusFor(value: 60, userSex: 'M'), LabStatus.optimal);
      // Female
      expect(hdl.statusFor(value: 49, userSex: 'F'), LabStatus.low);
      expect(hdl.statusFor(value: 50, userSex: 'F'), LabStatus.normal);
      expect(hdl.statusFor(value: 60, userSex: 'F'), LabStatus.optimal);
    });

    test('Ferritin — sex-specific upper bound', () {
      final f = byId('ferritin');
      expect(f.statusFor(value: 25), LabStatus.low);
      expect(f.statusFor(value: 50, userSex: 'M'), LabStatus.normal);
      expect(f.statusFor(value: 50, userSex: 'F'), LabStatus.normal);
      expect(f.statusFor(value: 410, userSex: 'M'), LabStatus.high);
      expect(f.statusFor(value: 210, userSex: 'F'), LabStatus.high);
    });

    test('TSH — subclinical band 4.0-10.0', () {
      final tsh = byId('tsh');
      expect(tsh.statusFor(value: 0.05), LabStatus.criticalLow);
      expect(tsh.statusFor(value: 0.3), LabStatus.low);
      expect(tsh.statusFor(value: 1.0), LabStatus.normal);
      expect(tsh.statusFor(value: 5.0), LabStatus.borderlineHigh);
      expect(tsh.statusFor(value: 12), LabStatus.high);
    });

    test('Vitamin D — Endocrine Society four-band', () {
      final d = byId('vitamin_d_25oh');
      expect(d.statusFor(value: 10), LabStatus.criticalLow);
      expect(d.statusFor(value: 18), LabStatus.low);
      expect(d.statusFor(value: 25), LabStatus.borderlineLow);
      expect(d.statusFor(value: 50), LabStatus.optimal);
      expect(d.statusFor(value: 120), LabStatus.criticalHigh);
    });

    test('eGFR — six CKD stages', () {
      final e = byId('egfr');
      expect(e.statusFor(value: 100), LabStatus.optimal);
      expect(e.statusFor(value: 75), LabStatus.normal);
      expect(e.statusFor(value: 50), LabStatus.borderlineLow);
      expect(e.statusFor(value: 35), LabStatus.low);
      expect(e.statusFor(value: 20), LabStatus.criticalLow);
      expect(e.statusFor(value: 10), LabStatus.criticalLow);
    });

    test('ESR — age + sex banded', () {
      final esr = byId('esr');
      expect(esr.statusFor(value: 10, userSex: 'M', userAge: 30),
          LabStatus.normal);
      expect(esr.statusFor(value: 18, userSex: 'M', userAge: 30),
          LabStatus.high);
      expect(esr.statusFor(value: 18, userSex: 'M', userAge: 60),
          LabStatus.normal);
      expect(esr.statusFor(value: 25, userSex: 'F', userAge: 60),
          LabStatus.normal);
      expect(esr.statusFor(value: 35, userSex: 'F', userAge: 60),
          LabStatus.high);
    });

    test('Testosterone — male band matches M, no female band exists', () {
      final t = byId('testosterone_total');
      expect(t.statusFor(value: 500, userSex: 'M'), LabStatus.normal);
      expect(t.statusFor(value: 200, userSex: 'M'), LabStatus.low);
      // Female user has no band defined for testosterone in the library.
      expect(t.statusFor(value: 500, userSex: 'F'), null);
    });

    test('hs-CRP — AHA/CDC cardiovascular bands', () {
      final c = byId('crp_hs');
      expect(c.statusFor(value: 0.5), LabStatus.optimal);
      expect(c.statusFor(value: 2.0), LabStatus.borderlineHigh);
      expect(c.statusFor(value: 5.0), LabStatus.high);
      expect(c.statusFor(value: 15), LabStatus.criticalHigh);
    });
  });
}
