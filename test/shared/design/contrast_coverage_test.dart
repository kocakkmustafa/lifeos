// L2-194 point 4: contrast of the theme colours, measured, light and dark, with
// and without high contrast. contrast_olcum_test.dart measures the main pairs;
// this file (a) measures the text colours it did not (accentText, copperText),
// and (b) makes the list COMPLETE: every colour of LifePalette is either
// measured or named here with the reason it is not a text/icon colour, so a new
// colour turns this red until someone decides.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/shared/design/semantic_colors.dart';

double _ratio(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + .05 : y + .05) / (x > y ? y + .05 : x + .05);
}

/// Colours measured here or in contrast_olcum_test.dart.
const _measured = {
  'inkPrimary',
  'inkSecondary',
  'inkTertiary',
  'accent',
  'accentSoft',
  'onAccent',
  'accentText',
  'copperText',
  'success',
  'warning',
  'danger',
  'domainHealth',
  'domainFinance',
  'domainEducation',
  'domainLife',
  'domainVehicle',
  'outline',
  'bgPrimary',
  'bgElevated',
  'bgInset',
};

/// Not a text or icon colour: why it needs no ratio.
const _notText = {
  'line':
      'hairline between rows; the border that identifies a control is outline',
  'separator': 'alias of line / outline',
  'glassHighlight': 'highlight sheen on glass, decoration',
  'glassShadow': 'shadow, decoration',
  'auroraBlue': 'background glow, decoration',
  'auroraLilac': 'background glow, decoration',
  'auroraCopper': 'background glow, decoration',
  'glassCard': 'surface fill; text on it is measured on bgElevated/bgInset',
  'glassFill': 'surface fill',
  'glassChat': 'surface fill',
  'barTrack': 'empty part of a progress bar; the value is also written as text',
  'copper': 'decoration colour; copperText is the text form',
  'accentDark': 'dark-mode variant used as fill under onAccent text',
};

void main() {
  final palettes = <String, LifePalette>{
    'light': LifePalette.light,
    'dark': LifePalette.dark,
    'light-hc': LifePalette.light.copyWith(highContrast: true),
    'dark-hc': LifePalette.dark.copyWith(highContrast: true),
  };

  test('every colour of LifePalette is measured or named as not text', () {
    final src = File(
      'lib/shared/design/semantic_colors.dart',
    ).readAsStringSync();
    final names = RegExp(
      r'Color get (\w+)',
    ).allMatches(src).map((m) => m.group(1)!).toSet();
    expect(names.length, greaterThan(25));
    final unknown = names.difference({..._measured, ..._notText.keys});
    expect(unknown, isEmpty, reason: 'decide for: $unknown');
    final stale = {..._measured, ..._notText.keys}.difference(names);
    expect(stale, isEmpty, reason: 'no longer a colour: $stale');
  });

  test('accentText and copperText read at 4.5:1 on every surface', () {
    final low = <String>[];
    palettes.forEach((name, p) {
      final surfaces = {
        'bgPrimary': p.bgPrimary,
        'bgElevated': Color.alphaBlend(p.bgElevated, p.bgPrimary),
        'bgInset': Color.alphaBlend(p.bgInset, p.bgPrimary),
      };
      surfaces.forEach((s, bg) {
        for (final e in {
          'accentText': p.accentText,
          'copperText': p.copperText,
        }.entries) {
          final r = _ratio(e.value, bg);
          if (r < 4.5) low.add('$name/${e.key}/$s ${r.toStringAsFixed(2)}');
        }
      });
    });
    expect(low, isEmpty, reason: 'below 4.5: $low');
  });

  test('status colours also pass as TEXT (4.5:1) on the plain surface', () {
    // success / warning / danger are written as words ("over budget", error
    // lines) as well as used as icon colours; contrast_olcum_test measures
    // them as icons (3:1). As text they need 4.5:1 on bgPrimary.
    final low = <String>[];
    palettes.forEach((name, p) {
      for (final e in {
        'success': p.success,
        'warning': p.warning,
        'danger': p.danger,
      }.entries) {
        final r = _ratio(e.value, p.bgPrimary);
        if (r < 4.5) low.add('$name/${e.key} ${r.toStringAsFixed(2)}');
      }
    });
    expect(low, isEmpty, reason: 'below 4.5 as text: $low');
  });
}
