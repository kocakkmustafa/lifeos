import 'dart:ui' show Locale;

import 'package:lifeos/core/export/records_pdf_kinds.dart';
import 'package:lifeos/core/export/records_pdf_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// App languages whose script the embedded PDF font cannot draw; their PDF
/// frame is written in English (the person's own text stays as it is and
/// the PDF says when it cannot draw it).
const recordsPdfEnglishFrame = {'ar', 'hi', 'ja', 'ko', 'zh'};

/// L2-049 · The words of the PDF in the app language.
RecordsPdfLabels recordsPdfLabelsOf(Locale locale) {
  final l = lookupAppLocalizations(
    recordsPdfEnglishFrame.contains(locale.languageCode)
        ? const Locale('en')
        : locale,
  );
  return RecordsPdfLabels(
    title: l.recordsPdfTitle,
    intro: l.recordsPdfFileIntro,
    exportedOn: l.recordsPdfCreatedOn,
    contents: l.recordsPdfContents,
    recordCount: l.recordsPdfRecordCount,
    group: (g) => switch (g) {
      RecordsPdfGroup.profile => l.recordsPdfGroupProfile,
      RecordsPdfGroup.today => l.recordsPdfGroupToday,
      RecordsPdfGroup.routines => l.recordsPdfGroupRoutines,
      RecordsPdfGroup.goals => l.recordsPdfGroupGoals,
      RecordsPdfGroup.health => l.recordsPdfGroupHealth,
      RecordsPdfGroup.nutrition => l.recordsPdfGroupNutrition,
      RecordsPdfGroup.education => l.recordsPdfGroupEducation,
      RecordsPdfGroup.finance => l.recordsPdfGroupFinance,
      RecordsPdfGroup.belongings => l.recordsPdfGroupBelongings,
      RecordsPdfGroup.memory => l.recordsPdfGroupMemory,
      RecordsPdfGroup.records => l.recordsPdfGroupRecords,
      RecordsPdfGroup.settings => l.recordsPdfGroupSettings,
      RecordsPdfGroup.history => l.recordsPdfGroupHistory,
      RecordsPdfGroup.unmapped => l.recordsPdfGroupOther,
    },
    noDate: l.recordsPdfNoDate,
    deleted: l.recordsPdfDeleted,
    notInExport: l.recordsPdfNotInFile,
    binary: l.recordsPdfBinary,
    unreadableValue: l.recordsPdfUnreadableValue,
    unmapped: l.recordsPdfUnmapped,
    incomplete: l.recordsPdfIncomplete,
    yes: l.recordsPdfYes,
    no: l.recordsPdfNo,
    scriptNote: l.recordsPdfScriptNote,
  );
}
