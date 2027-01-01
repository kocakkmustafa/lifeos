// The wording approved for these entries, and no other, is what the app shows.
// An entry marked `held` is not taken over yet and keeps its earlier wording.
// `place`: the words that say where the AI processes changed afterwards (old,
// new; ai_place_texts_test.dart); every other word is still the approved one.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/features/privacy/consent/consent_copy.dart';
import 'package:lifeos/features/templates/data/template_l10n.dart';
import 'package:lifeos/l10n/app_localizations.dart';

final Map<String, String Function(AppLocalizations)> _arb = {
  'aiGatewayPaused': (l) => l.aiGatewayPaused,
  'aiShareBody': (l) => l
      .aiShareBody('{provider}', '{model}', 9193)
      .replaceAll('9193', '{limit}'),
  'aiShareTemporaryNote': (l) => l.aiShareTemporaryNote,
  'brainSettingsDisclaimerPlain': (l) => l.brainSettingsDisclaimerPlain,
  'brainSetupHealthDesc': (l) => l.brainSetupHealthDesc,
  'chatHealthDeleteNote': (l) => l.chatHealthDeleteNote,
  'chatTemporaryToAi': (l) => l.chatTemporaryToAi,
  'consentAiBody': (l) => l.consentAiBody,
  'consentCardClassFinance': (l) => l.consentCardClassFinance,
  'consentCrashGrant': (l) => l.consentCrashGrant,
  'consentCrashReconsent': (l) => l.consentCrashReconsent,
  'consentCrashTitle': (l) => l.consentCrashTitle,
  'consentCrashWithdraw': (l) => l.consentCrashWithdraw,
  'consentExtractionNeedsBoth': (l) => l.consentExtractionNeedsBoth,
  'consentGrantFinance': (l) => l.consentGrantFinance,
  'consentScopeFinance': (l) => l.consentScopeFinance,
  'consentUsageBody': (l) => l.consentUsageBody,
  'crisisBody': (l) => l.crisisBody,
  'crisisTitle': (l) => l.crisisTitle,
  'dataPlaceCrashService': (l) => l.dataPlaceCrashService,
  'experimentConsent': (l) => l.experimentConsent,
  'fullExportReadme': (l) => l.fullExportReadme,
  'fullExportWarning': (l) => l.fullExportWarning,
  'healthForgetTitle': (l) => l.healthForgetTitle,
  'healthStringsPssSafety': (l) => l.healthStringsPssSafety,
  'mcpAccessLogEmpty': (l) => l.mcpAccessLogEmpty,
  'mcpApproveEnds': (l) => l.mcpApproveEnds('{client}'),
  'mcpApproveIrreversible': (l) => l.mcpApproveIrreversible,
  'mcpApproveWho': (l) => l.mcpApproveWho('{client}', '{host}'),
  'mcpPeriodLabel': (l) => l.mcpPeriodLabel,
  'mcpRevoke': (l) => l.mcpRevoke,
  'mcpRevoked': (l) => l.mcpRevoked,
  'meaningConsentBody': (l) => l.meaningConsentBody('{recipient}', '{country}'),
  'medicalDisclaimerTitle': (l) => l.medicalDisclaimerTitle,
  'onb2Disclaimer': (l) => l.onb2Disclaimer,
  'pairingCompareBody': (l) => l.pairingCompareBody('{code}', '{device}'),
  'privacyConsentCardBody': (l) => l.privacyConsentCardBody,
  'receiptScanRationaleBody': (l) => l.receiptScanRationaleBody,
  'routinesHealthSleepExplainer': (l) => l.routinesHealthSleepExplainer,
  'routinesHealthStepsExplainer': (l) => l.routinesHealthStepsExplainer,
  'routinesHealthSyncDescription': (l) => l.routinesHealthSyncDescription,
  'routinesHealthWorkoutExplainer': (l) => l.routinesHealthWorkoutExplainer,
  'settingsDeleteDialogBulletData': (l) => l.settingsDeleteDialogBulletData,
  'settingsDeleteNotDoneBody': (l) => l.settingsDeleteNotDoneBody,
  'settingsMemoryCategoryUnanswered': (l) => l.settingsMemoryCategoryUnanswered,
  'settingsMemoryResetConfirm': (l) => l.settingsMemoryResetConfirm,
  'syncBackupsIntro': (l) => l.syncBackupsIntro,
  'xferExportIntro': (l) => l.xferExportIntro,
};

Locale _locale(String name) {
  final parts = name.split('_');
  if (parts.length == 1) return Locale(parts[0]);
  return parts[1].length == 4
      ? Locale.fromSubtags(languageCode: parts[0], scriptCode: parts[1])
      : Locale(parts[0], parts[1]);
}

String _shown(Map<String, dynamic> target) {
  switch (target['kind'] as String) {
    case 'arb':
      final l = lookupAppLocalizations(_locale(target['locale'] as String));
      return _arb[target['text_id'] as String]!(l);
    case 'template':
      final key = target['text_id'] as String;
      final dot = key.indexOf('.');
      return TemplateL10n.resolveForLocale(
        _locale(target['locale'] as String),
        key.substring(0, dot),
        key.substring(dot + 1),
        '',
      );
    case 'consentTr':
      return ConsentCopy.provisionalTr()
          .purposes[ConsentPurpose.usageCount]!
          .body;
  }
  throw StateError('unknown kind ${target['kind']}');
}

void main() {
  final entries =
      (jsonDecode(File('test/fixtures/approved_texts.json').readAsStringSync())
              as List)
          .cast<Map<String, dynamic>>();

  test('the list holds all 94 entries, each numbered once', () {
    expect(entries.map((e) => e['n']).toSet(), {
      for (var n = 1; n <= 94; n++) n,
    });
    expect(entries, hasLength(94));
  });

  test('only entry 31 is held', () {
    expect(
      [
        for (final e in entries)
          if (e['held'] == true) e['n'],
      ],
      [31],
    );
  });

  test('only the entries about the AI processing have a changed place', () {
    expect(
      {
        for (final e in entries)
          if (e.containsKey('place')) e['n'],
      },
      {9, 10, 11, 12, 13, 23, 24},
    );
  });

  for (final entry in entries) {
    final held = entry['held'] == true;
    final wording = held ? 'earlier' : 'approved';
    test('entry ${entry['n']} shows the $wording wording', () {
      final targets = (entry['shownBy'] as List).cast<Map<String, dynamic>>();
      expect(targets, isNotEmpty);
      for (final target in targets) {
        var expected = entry[held ? 'old' : 'text'] as String;
        if (entry['place'] case [final String before, final String after]) {
          expect(before.allMatches(expected), hasLength(1));
          expected = expected.replaceFirst(before, after);
        }
        expect(_shown(target), expected, reason: '$target');
      }
    });
  }
}
