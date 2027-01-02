// v2 L6 WP3 — import UI akışı (tek ekran, aşamalı state).
//
// Aşamalar: A (dosya seç) → [B (generic CSV kolon eşleme) yalnız generic
// tespit edildiğinde] → C (önizleme + hedef seçimi) → D (uygula + sonuç).
// Her aşama geri dönülebilir (kullanıcı "Ayarlar"a geri gidip yeniden
// başlayabilir); WP1/WP2 sözleşmesi (parser'lar + ImportApplyService) burada
// yalnız TÜKETİLİR, değiştirilmez.
//
// Test edilebilirlik için önizleme bölümü [ImportPreviewSection] ve Drivvo
// dürüst-red kartı [ImportDrivvoUnsupportedCard] provider'sız SAF widget'lar
// olarak dışa açılır — widget testleri dosya-seçici tetiklemeden sahte
// [ImportParseReport]/[ImportPlan] ile bu ikisini doğrudan render edebilir.
library;

import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/features/chat/chat_story_refresh.dart';
import 'package:lifeos/application/sources/dayone_adapter.dart'
    show kDayOneSourceId;
import 'package:lifeos/application/sources/source_file_import.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/storage/app_temp_files.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/compute/import_parsers/import_parsers.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/import/domain/import_apply_service.dart';
import 'package:lifeos/features/import/domain/import_file_guard.dart';
import 'package:lifeos/features/import/domain/import_file_types.dart';
import 'package:lifeos/features/import/domain/import_providers.dart';
import 'package:lifeos/features/import/domain/pdf_statement_candidates.dart';
import 'package:lifeos/features/import/domain/pdf_text_extraction.dart';
import 'package:lifeos/features/import/presentation/source_import_flow.dart';
import 'package:lifeos/features/today/widgets/day_summary_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

enum _ImportStage {
  pickFile,
  genericMapping,
  daylioMoodMapping,
  drivvoUnsupported,
  preview,
  result,
}

/// `/settings/import` — Fuelio / Daylio / Loop Habit Tracker / genel CSV'den
/// veri getirme akışı.
class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  _ImportStage _stage = _ImportStage.pickFile;
  bool _loading = false;
  String? _error;
  AppFailure? _failure;

  // Aşama B — generic CSV kolon eşleme.
  String? _genericContent;
  List<CsvRow> _genericPreviewRows = const [];
  int _genericColumnCount = 0;
  bool _hasHeader = true;
  int? _dateCol;
  int? _amountCol;
  int? _typeCol;
  int? _categoryCol;
  int? _noteCol;
  String _decimalSeparator = 'auto';

  // Aşama B' — Daylio bilinmeyen mood eşleme (mühür P1-2).
  String? _daylioContent;
  List<String> _daylioUnresolvedLabels = const [];
  final Map<String, int> _daylioMoodSelections = {};

  // Aşama C — önizleme + hedefler.
  ImportParseReport? _report;
  ImportPlan? _plan;
  bool _planLoading = false;
  String? _targetAssetId;
  final Map<String, String> _routineIdByHabit = {};
  // Satır bazlı "yine de ekle": plan.items indeksleri (varsayılan boş).
  final Set<int> _includedDuplicates = {};
  List<Routine> _routines = const [];

  // Aşama D — uygula.
  bool _saving = false;
  ImportApplyResult? _result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LifeScreenScaffold(
      title: l10n.importTitle,
      showBack: true,
      child: _loading
          ? Center(
              child: CircularProgressIndicator(
                color: LifePalette.of(context).accent,
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                if (_error != null || _failure != null) ...[
                  _errorBanner(context, _error ?? '', failure: _failure),
                  const SizedBox(height: LifeTokens.space4),
                ],
                ..._stageContent(context, l10n),
              ],
            ),
    );
  }

  List<Widget> _stageContent(BuildContext context, AppLocalizations l10n) {
    switch (_stage) {
      case _ImportStage.pickFile:
        return _pickFileStage(context, l10n);
      case _ImportStage.genericMapping:
        return _genericMappingStage(context, l10n);
      case _ImportStage.daylioMoodMapping:
        return [
          ImportDaylioMoodMappingSection(
            unresolvedLabels: _daylioUnresolvedLabels,
            selections: _daylioMoodSelections,
            onSelectionChanged: (label, level) {
              setState(() {
                if (level == null) {
                  _daylioMoodSelections.remove(label);
                } else {
                  _daylioMoodSelections[label] = level;
                }
              });
            },
            onContinue: _applyDaylioMoodMapping,
          ),
        ];
      case _ImportStage.drivvoUnsupported:
        return [
          ImportDrivvoUnsupportedCard(message: l10n.importDrivvoUnsupported),
        ];
      case _ImportStage.preview:
        return _previewStage(context, l10n);
      case _ImportStage.result:
        return _resultStage(context, l10n);
    }
  }

  Widget _errorBanner(
    BuildContext context,
    String message, {
    AppFailure? failure,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: LifePalette.of(context).danger.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).danger),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: LifePalette.of(context).danger,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: failure != null
                ? FailureDetailBlock(
                    failure: failure,
                    message: message.isEmpty ? null : message,
                    style: LifeType.caption(
                      context,
                    ).copyWith(color: LifePalette.of(context).danger),
                  )
                : Text(
                    message,
                    style: LifeType.caption(
                      context,
                    ).copyWith(color: LifePalette.of(context).danger),
                  ),
          ),
        ],
      ),
    );
  }

  // ── Aşama A — dosya seç ──────────────────────────────────────────────

  List<Widget> _pickFileStage(BuildContext context, AppLocalizations l10n) {
    return [
      Text(
        l10n.importIntro,
        style: LifeType.body(context).copyWith(fontSize: 15),
      ),
      const SizedBox(height: LifeTokens.space3),
      Text(
        l10n.importSupportedFormats,
        style: LifeType.caption(context).copyWith(fontSize: 13),
      ),
      const SizedBox(height: LifeTokens.space5),
      LifeButton.accent(
        label: l10n.importPickFile,
        icon: Icons.upload_file_outlined,
        onPressed: _pickFile,
      ),
      const SizedBox(height: LifeTokens.space3),
      Text(
        l10n.importPdfFormatNote,
        style: LifeType.caption(context).copyWith(fontSize: 13),
      ),
    ];
  }

  Future<void> _pickFile() async {
    setState(() {
      _error = null;
      _failure = null;
    });
    final typeGroup = importTypeGroup(
      withJournal:
          SourceFileImports.current?.offered.contains(kDayOneSourceId) ?? false,
    );
    XFile? picked;
    try {
      picked = await ref.read(importFilePickerProvider)(typeGroup);
    } catch (e, st) {
      // L2-156: nothing was picked, so nothing can have been lost.
      if (mounted) {
        setState(() {
          _error = AppLocalizations.of(context)!.importPickerFailed;
          _failure = appFailureFrom(e, st);
        });
      }
      return;
    }
    if (picked == null) return;
    if (!mounted) return AppTempFiles.deleteAfterUse(picked.path);
    var file = _Picked.file(picked);

    try {
      setState(() => _loading = true);
      // L2-156: with the file sources of the strip on, a file of another
      // app goes the one way in (preview, yes, one undo); the rest stays.
      final importer = SourceFileImports.current;
      if (importer != null && importer.available) {
        final rest = await _offerSourceFlow(importer, picked);
        if (rest == null) return;
        file = rest;
      }
      // The size first, from the file's LENGTH: read before the check, a
      // 2 GB file closed the app (R2 finding F6, 2026-08-19). Then the first
      // bytes say what it is. The
      // name is only a second hint: an Android app that does not know a
      // file's type hands `Loop.zip` over as `Loop.bin`.
      ImportFileGuard.checkFileSize(await file.length());
      final head = await file.readAsBytes();
      final name = file.name.toLowerCase();
      if (startsAsZip(head) || name.endsWith('.zip')) {
        await _onReport(
          parseLoop(ImportFileGuard.readArchiveTextEntries(head)),
        );
      } else if (startsAsPdf(head) || name.endsWith('.pdf')) {
        await _onPdfPicked(file);
      } else {
        final content = readableText(head);
        if (content == null) {
          if (mounted) {
            setState(
              () => _error = AppLocalizations.of(context)!.srcImportFileError,
            );
          }
          return;
        }
        final format = detectFormat(content, fileName: file.name);
        switch (format) {
          case 'fuelio':
            await _onReport(parseFuelio(content));
          case 'daylio':
            await _onDaylioParsed(content);
          case 'loopHabits':
            await _onReport(parseLoop({'Checkmarks.csv': content}));
          case 'drivvo':
            await _onDrivvoParsed(content);
          default:
            _startGenericMapping(content);
        }
      }
    } on PdfTextExtractionFailure catch (e) {
      if (mounted) {
        setState(() => _error = _pdfFailureMessage(e.reason));
      }
    } on ImportFileRejected catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        setState(
          () => _error = e.tooLarge
              ? l10n.srcImportTooLarge
              : l10n.srcImportFileError,
        );
      }
    } catch (e, st) {
      // mühür P2-2 / LIFE-177c — ham istisna ana iletide GÖSTERİLMEZ; eşleyici
      // iletisi görünür, ham metin yalnız katlanır "Ayrıntı" alanındadır.
      if (mounted) {
        setState(() {
          _error = null;
          _failure = appFailureFrom(e, st);
        });
      }
    } finally {
      // İçerik bellekte; seçicinin kopyası artık gerekmez.
      await AppTempFiles.deleteAfterUse(file.path);
      if (mounted) setState(() => _loading = false);
    }
  }

  /// L2-156 — hands a file of Daylio, Loop, Day One, Streaks or Monarch and
  /// a bank or card statement to [SourceImportFlow]. The bytes are read once
  /// and the picker's copy is removed at once. Null when the flow took the
  /// file; else the file (from memory) for this screen's own path (Fuelio,
  /// Drivvo, a table, "none of these", or a PDF while no statement source is
  /// on).
  Future<_Picked?> _offerSourceFlow(
    SourceFileImport importer,
    XFile picked,
  ) async {
    ImportFileGuard.checkFileSize(await picked.length());
    final bytes = await picked.readAsBytes();
    await AppTempFiles.deleteAfterUse(picked.path);
    final rest = _Picked.memory(picked.name, bytes);
    final guess = recogniseSourceFile(
      picked.name,
      bytes,
      offered: importer.offered,
    );
    if (guess.guess == FileGuess.legacy) return rest;
    if (!mounted) return null;
    setState(() => _loading = false);
    final handled = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => SourceImportFlow(
          importer: importer,
          fileName: picked.name,
          bytes: bytes,
          guess: guess,
          routines: () async => [
            for (final r
                in await ref.read(routineRepositoryProvider).listActive())
              (id: r.id, name: r.name),
          ],
        ),
      ),
    );
    // What the flow saved or took back shows at once: today's movements and
    // the lists of every area it writes to.
    if (mounted) {
      ref.invalidate(todayTransactionsProvider);
      refreshStoryAreas(
        ref.invalidate,
        () => ref.read(appRefreshProvider.notifier).bump(),
      );
    }
    if (handled ?? true) return null;
    if (mounted) setState(() => _loading = true);
    return rest;
  }

  /// LIFE-P1-01e — PDF: metin cihaz içinde çıkarılır (OCR yok), "tarih ...
  /// tutar" satırları CSV adayına çevrilir ve MEVCUT genel CSV eşleme/önizleme
  /// hattına girer (mükerrer/"yine de ekle" akışı aynen geçerli).
  Future<void> _onPdfPicked(_Picked file) async {
    ImportFileGuard.checkFileSize(await file.length());
    final bytes = await file.readAsBytes();
    final result = await ref
        .read(pdfTextExtractionServiceProvider)
        .extract(bytes);
    final candidates = PdfStatementCandidates.fromText(result.text);
    if (!mounted) return;
    if (candidates.candidateCount == 0) {
      setState(() => _error = AppLocalizations.of(context)!.importPdfNoRows);
      return;
    }
    _startGenericMapping(candidates.csv);
  }

  String _pdfFailureMessage(PdfExtractFailure reason) {
    final l10n = AppLocalizations.of(context)!;
    return switch (reason) {
      PdfExtractFailure.noText => l10n.importPdfNoText,
      PdfExtractFailure.encrypted => l10n.importPdfEncrypted,
      PdfExtractFailure.tooManyPages => l10n.importPdfTooManyPages(
        PdfTextExtractionService.maxPages,
      ),
      PdfExtractFailure.malformed ||
      PdfExtractFailure.timedOut => l10n.importPdfUnreadable,
    };
  }

  // ── Aşama B' — Daylio bilinmeyen mood eşleme (mühür P1-2) ────────────

  /// İlk parse'ı dener; bilinmeyen mood etiketi varsa kullanıcıya eşleme
  /// aşaması gösterilir (aşağıda), yoksa doğrudan önizlemeye geçilir.
  Future<void> _onDaylioParsed(String content) async {
    _daylioContent = content;
    final report = parseDaylio(content);
    final unresolved = _uniqueUnknownMoodLabels(report);
    if (unresolved.isEmpty) {
      await _onReport(report);
      return;
    }
    setState(() {
      _daylioUnresolvedLabels = unresolved;
      _daylioMoodSelections.clear();
      _stage = _ImportStage.daylioMoodMapping;
    });
  }

  /// `unknownMood` hatalarındaki ham etiketleri (küçük-harf anahtarla)
  /// benzersizleştirir — parser'ın moodOverrides anahtarları da küçük-harf
  /// olduğundan bu liste doğrudan eşleşir.
  List<String> _uniqueUnknownMoodLabels(ImportParseReport report) {
    final seen = <String>{};
    final labels = <String>[];
    for (final e in report.errors) {
      if (e.reason != 'unknownMood' || e.detail == null) continue;
      final key = e.detail!.trim().toLowerCase();
      if (seen.add(key)) labels.add(key);
    }
    return labels;
  }

  /// 'Devam' — kullanıcının seçtiği eşlemeyle Daylio içeriğini YENİDEN
  /// parse eder (Atla seçilenler override'a girmez, hata olarak kalıp
  /// önizlemede görünmeye devam eder — sessizce yutulmaz).
  void _applyDaylioMoodMapping() {
    final report = parseDaylio(
      _daylioContent!,
      moodOverrides: Map.of(_daylioMoodSelections),
    );
    _onReport(report);
  }

  // ── Drivvo (2026-07-24: format doğrulandı, bkz. drivvo_parser.dart) ──

  /// [parseDrivvo] rows boş DÖNDÜRÜP 'drivvoUnverifiedVariant' uyarısı
  /// verirse (yapısal olarak tutarsız/tanınmayan bir varyant) mevcut dürüst
  /// "desteklenmiyor" kartı gösterilir; aksi halde normal önizleme akışına
  /// geçilir (diğer formatlarla aynı yol).
  Future<void> _onDrivvoParsed(String content) async {
    final report = parseDrivvo(content);
    if (report.rows.isEmpty &&
        report.warnings.contains('drivvoUnverifiedVariant')) {
      setState(() => _stage = _ImportStage.drivvoUnsupported);
      return;
    }
    await _onReport(report);
  }

  // ── Aşama B — generic CSV kolon eşleme ──────────────────────────────

  void _startGenericMapping(String content) {
    final preview = readCsvRows(content).take(5).toList();
    setState(() {
      _genericContent = content;
      _genericPreviewRows = preview;
      _genericColumnCount = preview.isEmpty ? 0 : preview.first.cells.length;
      _hasHeader = true;
      _dateCol = null;
      _amountCol = null;
      _typeCol = null;
      _categoryCol = null;
      _noteCol = null;
      _stage = _ImportStage.genericMapping;
    });
  }

  String _columnLabel(
    AppLocalizations l10n,
    int index,
    List<String> headerRow,
  ) {
    if (_hasHeader &&
        index < headerRow.length &&
        headerRow[index].trim().isNotEmpty) {
      return headerRow[index].trim();
    }
    return l10n.importColumnGeneric(index + 1);
  }

  Widget _genericPreviewTable(BuildContext context, AppLocalizations l10n) {
    if (_genericPreviewRows.isEmpty) return const SizedBox.shrink();
    final headerRow = _genericPreviewRows.first.cells;
    final dataRows =
        (_hasHeader ? _genericPreviewRows.skip(1) : _genericPreviewRows)
            .toList();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < _genericColumnCount; i++)
                Container(
                  width: 120,
                  padding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 8,
                  ),
                  child: Text(
                    _columnLabel(l10n, i, headerRow),
                    style: LifeType.caption(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
          Divider(height: 1, color: LifePalette.of(context).line),
          for (final row in dataRows)
            Row(
              children: [
                for (var i = 0; i < _genericColumnCount; i++)
                  Container(
                    width: 120,
                    padding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 8,
                    ),
                    child: Text(
                      i < row.cells.length ? row.cells[i] : '',
                      style: LifeType.caption(context).copyWith(fontSize: 12),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _columnDropdown(
    BuildContext context,
    AppLocalizations l10n, {
    required String label,
    required int? value,
    required bool required,
    required List<String> headerRow,
    required ValueChanged<int?> onChanged,
  }) {
    return DropdownButtonFormField<int?>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        if (!required)
          DropdownMenuItem(value: null, child: Text(l10n.importColumnNone)),
        for (var i = 0; i < _genericColumnCount; i++)
          DropdownMenuItem(
            value: i,
            child: Text(_columnLabel(l10n, i, headerRow)),
          ),
      ],
      onChanged: onChanged,
    );
  }

  List<Widget> _genericMappingStage(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final headerRow = _genericPreviewRows.isNotEmpty
        ? _genericPreviewRows.first.cells
        : const <String>[];
    return [
      Text(
        l10n.importGenericPreviewTitle,
        style: LifeType.sectionLabel(context),
      ),
      const SizedBox(height: LifeTokens.space2),
      _genericPreviewTable(context, l10n),
      const SizedBox(height: LifeTokens.space4),
      // Its own Material: the ink would lie hidden behind the page's colour.
      Material(
        type: MaterialType.transparency,
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            l10n.importHasHeader,
            style: LifeType.body(context).copyWith(fontSize: 14),
          ),
          value: _hasHeader,
          activeThumbColor: LifePalette.of(context).accent,
          onChanged: (v) => setState(() => _hasHeader = v),
        ),
      ),
      const SizedBox(height: LifeTokens.space3),
      _columnDropdown(
        context,
        l10n,
        label: l10n.importColumnDate,
        value: _dateCol,
        required: true,
        headerRow: headerRow,
        onChanged: (v) => setState(() => _dateCol = v),
      ),
      const SizedBox(height: LifeTokens.space3),
      _columnDropdown(
        context,
        l10n,
        label: l10n.importColumnAmount,
        value: _amountCol,
        required: true,
        headerRow: headerRow,
        onChanged: (v) => setState(() => _amountCol = v),
      ),
      const SizedBox(height: LifeTokens.space3),
      // mühür P1-3 — ondalık ayracı: "auto" iken tek-ayraçlı+3-hane
      // belirsiz sayılar ambiguousNumber olarak reddedilir; kullanıcı burada
      // dosyanın gerçek biçimini seçip belirsizliği baştan giderebilir.
      Text(
        l10n.importDecimalSep,
        style: LifeType.caption(context).copyWith(fontSize: 13),
      ),
      const SizedBox(height: LifeTokens.space2),
      Wrap(
        spacing: 8,
        children: [
          for (final (val, label) in [
            ('auto', l10n.importDecimalSepAuto),
            ('dot', l10n.importDecimalSepDot),
            ('comma', l10n.importDecimalSepComma),
          ])
            ChoiceChip(
              label: Text(label),
              selected: _decimalSeparator == val,
              onSelected: (_) => setState(() => _decimalSeparator = val),
            ),
        ],
      ),
      const SizedBox(height: LifeTokens.space3),
      _columnDropdown(
        context,
        l10n,
        label: l10n.importColumnType,
        value: _typeCol,
        required: false,
        headerRow: headerRow,
        onChanged: (v) => setState(() => _typeCol = v),
      ),
      const SizedBox(height: LifeTokens.space3),
      _columnDropdown(
        context,
        l10n,
        label: l10n.importColumnCategory,
        value: _categoryCol,
        required: false,
        headerRow: headerRow,
        onChanged: (v) => setState(() => _categoryCol = v),
      ),
      const SizedBox(height: LifeTokens.space3),
      _columnDropdown(
        context,
        l10n,
        label: l10n.importColumnNote,
        value: _noteCol,
        required: false,
        headerRow: headerRow,
        onChanged: (v) => setState(() => _noteCol = v),
      ),
      const SizedBox(height: LifeTokens.space5),
      LifeButton.accent(
        label: l10n.importPreviewButton,
        onPressed: (_dateCol != null && _amountCol != null)
            ? _applyGenericMapping
            : null,
      ),
    ];
  }

  void _applyGenericMapping() {
    final mapping = GenericFinanceMapping(
      dateCol: _dateCol!,
      amountCol: _amountCol!,
      hasHeader: _hasHeader,
      typeCol: _typeCol,
      categoryCol: _categoryCol,
      noteCol: _noteCol,
      decimalSeparator: _decimalSeparator,
    );
    _onReport(parseGenericFinance(_genericContent!, mapping));
  }

  // ── Aşama C — önizleme + hedefler ────────────────────────────────────

  Future<void> _onReport(ImportParseReport report) async {
    setState(() {
      _report = report;
      _stage = _ImportStage.preview;
      _targetAssetId = null;
      _routineIdByHabit.clear();
      _includedDuplicates.clear();
      _result = null;
      _plan = null;
    });
    final needsRoutines = report.rows.any(
      (r) => r.kind == ImportRowKind.habitCheck,
    );
    if (needsRoutines) {
      final routines = await ref.read(routineRepositoryProvider).listActive();
      if (!mounted) return;
      setState(() => _routines = routines);
    }
    await _recomputePlan();
  }

  Future<void> _recomputePlan() async {
    final report = _report;
    if (report == null) return;
    setState(() => _planLoading = true);
    final plan = await ref
        .read(importApplyServiceProvider)
        .planImport(
          report.rows,
          targetAssetId: _targetAssetId,
          routineIdByHabit: Map.of(_routineIdByHabit),
        );
    if (!mounted) return;
    setState(() {
      _plan = plan;
      _planLoading = false;
    });
  }

  List<Widget> _previewStage(BuildContext context, AppLocalizations l10n) {
    final report = _report!;
    final vehicles =
        (ref.watch(assetsListProvider).value ?? const <PhysicalAssetData>[])
            .where((a) => a.kind == 'vehicle')
            .toList();
    final needsVehicle = report.rows.any(
      (r) =>
          r.kind == ImportRowKind.fuelRecord ||
          r.kind == ImportRowKind.costRecord,
    );
    final habitNames = <String>[];
    for (final r in report.rows) {
      if (r.kind == ImportRowKind.habitCheck &&
          r.habitName != null &&
          !habitNames.contains(r.habitName)) {
        habitNames.add(r.habitName!);
      }
    }

    return [
      ImportPreviewSection(
        report: report,
        plan: _plan,
        needsVehicleTarget: needsVehicle,
        vehicles: vehicles,
        targetAssetId: _targetAssetId,
        onTargetAssetChanged: (id) {
          // Seçim bu hedef bağlamında yapılmadı: plan değişince sıfırlanır.
          setState(() {
            _targetAssetId = id;
            _includedDuplicates.clear();
          });
          _recomputePlan();
        },
        onGoToAssets: () => context.push('/assets'),
        habitNames: habitNames,
        routines: _routines,
        routineIdByHabit: _routineIdByHabit,
        onHabitRoutineChanged: (habit, routineId) {
          setState(() {
            if (routineId == null) {
              _routineIdByHabit.remove(habit);
            } else {
              _routineIdByHabit[habit] = routineId;
            }
            _includedDuplicates.clear();
          });
          _recomputePlan();
        },
        includedDuplicates: _includedDuplicates,
        onDuplicateToggled: (index, v) => setState(() {
          if (v) {
            _includedDuplicates.add(index);
          } else {
            _includedDuplicates.remove(index);
          }
        }),
        onIncludeAllDuplicatesChanged: (v) => setState(() {
          _includedDuplicates.clear();
          if (v) {
            final items = _plan?.items ?? const <ImportPlanItem>[];
            for (var i = 0; i < items.length; i++) {
              if (items[i].decision == ImportRowDecision.duplicate) {
                _includedDuplicates.add(i);
              }
            }
          }
        }),
        saving: _saving || _planLoading,
        onApply: _apply,
      ),
    ];
  }

  Future<void> _apply() async {
    final plan = _plan;
    if (plan == null || _saving) return;
    setState(() {
      _saving = true;
      // The words of an earlier try must not stand above this one's result.
      _error = null;
      _failure = null;
    });
    try {
      final result = await ref
          .read(importApplyServiceProvider)
          .apply(plan, includeDuplicateIndexes: Set.of(_includedDuplicates));
      if (!mounted) return;
      // v2 L5 asset_detail_screen invalidate deseni — aşağı akış görünümleri
      // yeni yazılan varlık kayıtlarını hemen görsün.
      ref.invalidate(assetsListProvider);
      ref.invalidate(assetDueItemsProvider);
      // v2 L-036 — mood sağlayıcıları autoDispose DEĞİL: import'tan sonra
      // tazelenmezse Today mood kartı ve geçmiş listesi BAYAT kalıyordu
      // (uygulamanın kendi mood ekranları bunu zaten yapıyor). Rutin tarafı
      // repo'nun onMutated kancasıyla widget'ı günceller ama gün-özeti
      // sayacı ayrı bir sağlayıcıdır; import geçmiş günlere de yazdığı için
      // ailenin tamamı geçersizleştirilir.
      ref.invalidate(moodTodayProvider);
      ref.invalidate(moodHistoryProvider);
      ref.invalidate(daySummaryRoutinesProvider);
      // Yeni ölçümler korelasyon taramasına anında yansısın (sohbet yazımı emsali).
      ref.invalidate(brainCrossMetricInsightsProvider);
      // v2 kapı-3: addFinance ile yazılan satırlar finans hub'ın "bugün"
      // listesine anında yansısın (denetim 2026-07-29).
      ref.invalidate(todayTransactionsProvider);
      setState(() {
        _result = result;
        _stage = _ImportStage.result;
      });
    } catch (e, st) {
      if (mounted) {
        setState(() {
          _error = null;
          _failure = appFailureFrom(e, st);
        });
      }
      // mühür P1-1 — apply yarıda kalırsa plan bayatlar; tazelemeden retry
      // sessiz ikizleme üretir (önceden yazılmış önek satırlar plan'da hâlâ
      // "apply" görünür ve kullanıcı tekrar dener → aynı satırlar İKİNCİ kez
      // yazılır). Planı ZORLA yeniden hesapla — dedup artık kısmi-yazılmış
      // satırları görür, önek `duplicate`'e döner, yalnız kuyruk `apply` kalır.
      // Kısmi yazılan satırlar artık `duplicate`: eski seçim onları ÇİFT
      // yazdırırdı → satır seçimi sıfırlanır.
      if (mounted) setState(_includedDuplicates.clear);
      await _recomputePlan();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // ── Aşama D — sonuç ──────────────────────────────────────────────────

  List<Widget> _resultStage(BuildContext context, AppLocalizations l10n) {
    final result = _result!;
    final parts = <String>[];
    for (final kind in ImportRowKind.values) {
      final count = result.byKind[kind] ?? 0;
      if (count == 0) continue;
      parts.add('$count ${_kindNoun(l10n, kind)}');
    }

    return [
      Text(l10n.importResultTitle, style: LifeType.h2(context)),
      const SizedBox(height: LifeTokens.space3),
      Text(
        l10n.importResultSummary(
          result.written,
          result.skippedDuplicates,
          result.skippedNoTarget,
        ),
        style: LifeType.body(context).copyWith(fontSize: 14),
      ),
      if (_report case final report?) ImportUnreadReasons(report: report),
      ImportNotTaken(items: result.notTaken),
      if (parts.isNotEmpty) ...[
        const SizedBox(height: LifeTokens.space2),
        Text(
          l10n.importResultByKind(parts.join(' · ')),
          style: LifeType.caption(context).copyWith(fontSize: 13),
        ),
      ],
      const SizedBox(height: LifeTokens.space5),
      Row(
        children: [
          Expanded(
            child: LifeButton.ghost(
              label: l10n.importRestartCta,
              onPressed: _restart,
            ),
          ),
          const SizedBox(width: LifeTokens.space3),
          Expanded(
            child: LifeButton.accent(
              label: l10n.importDoneCta,
              onPressed: () => context.pop(),
            ),
          ),
        ],
      ),
    ];
  }

  void _restart() {
    setState(() {
      _stage = _ImportStage.pickFile;
      _error = null;
      _failure = null;
      _report = null;
      _plan = null;
      _result = null;
      _genericContent = null;
      _genericPreviewRows = const [];
      _decimalSeparator = 'auto';
      _daylioContent = null;
      _daylioUnresolvedLabels = const [];
      _daylioMoodSelections.clear();
      _targetAssetId = null;
      _routineIdByHabit.clear();
      _includedDuplicates.clear();
    });
  }
}

// ── Drivvo dürüst-red kartı ────────────────────────────────────────────
//
// [parseDrivvo] 2026-07-24'te eklendi (bkz. drivvo_parser.dart) ama her
// Drivvo varyantını garanti edemez — yapısal olarak tutarsız/tanınmayan bir
// dosyada rows boş + 'drivvoUnverifiedVariant' uyarısı döner ve bu kart
// gösterilir (bkz. [_ImportScreenState._onDrivvoParsed]). Provider'sız SAF
// widget'tır — widget testinde dosya-seçici tetiklemeden doğrudan render
// edilir.
class ImportDrivvoUnsupportedCard extends StatelessWidget {
  final String message;
  const ImportDrivvoUnsupportedCard({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifePalette.of(context).line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            color: LifePalette.of(context).inkTertiary,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: LifeType.body(context).copyWith(fontSize: 14, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Daylio bilinmeyen mood eşleme (mühür P1-2) ──────────────────────────
//
// Provider'sız SAF widget: [unresolvedLabels]/[selections] dışarıdan
// (ImportScreen) beslenir — widget testinde sahte etiket listesiyle
// doğrudan (dosya-seçici/gerçek parse gerekmeden) render edilebilir.
class ImportDaylioMoodMappingSection extends StatelessWidget {
  const ImportDaylioMoodMappingSection({
    super.key,
    required this.unresolvedLabels,
    required this.selections,
    required this.onSelectionChanged,
    required this.onContinue,
  });

  /// Küçük-harf, benzersiz ham mood etiketleri (parser'ın `detail` alanından).
  final List<String> unresolvedLabels;

  /// label (küçük-harf) → seçilen seviye (1-5). Atla seçilenler haritada YOK.
  final Map<String, int> selections;
  final void Function(String label, int? level) onSelectionChanged;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.importMoodMapTitle, style: LifeType.h2(context)),
        const SizedBox(height: LifeTokens.space2),
        Text(
          l10n.importMoodMapSub,
          style: LifeType.caption(context).copyWith(fontSize: 13),
        ),
        const SizedBox(height: LifeTokens.space4),
        for (final label in unresolvedLabels) ...[
          DropdownButtonFormField<int?>(
            initialValue: selections[label],
            decoration: InputDecoration(labelText: label),
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(l10n.importMoodMapSkip),
              ),
              DropdownMenuItem(value: 1, child: Text(l10n.importMoodLevel1)),
              DropdownMenuItem(value: 2, child: Text(l10n.importMoodLevel2)),
              DropdownMenuItem(value: 3, child: Text(l10n.importMoodLevel3)),
              DropdownMenuItem(value: 4, child: Text(l10n.importMoodLevel4)),
              DropdownMenuItem(value: 5, child: Text(l10n.importMoodLevel5)),
            ],
            onChanged: (v) => onSelectionChanged(label, v),
          ),
          const SizedBox(height: LifeTokens.space3),
        ],
        const SizedBox(height: LifeTokens.space2),
        LifeButton.accent(
          label: l10n.importMoodMapContinue,
          onPressed: onContinue,
        ),
      ],
    );
  }
}

// ── Önizleme + hedef seçimi + uygula ────────────────────────────────────
//
// Provider'sız SAF widget: [report]/[plan] dışarıdan (ImportScreen) beslenir
// — widget testinde sahte bir [ImportParseReport]/[ImportPlan] ile doğrudan
// render edilebilir (gerçek DB veya dosya-seçici gerekmez).
class ImportPreviewSection extends StatelessWidget {
  const ImportPreviewSection({
    super.key,
    required this.report,
    required this.plan,
    required this.needsVehicleTarget,
    required this.vehicles,
    required this.targetAssetId,
    required this.onTargetAssetChanged,
    required this.onGoToAssets,
    required this.habitNames,
    required this.routines,
    required this.routineIdByHabit,
    required this.onHabitRoutineChanged,
    required this.includedDuplicates,
    required this.onDuplicateToggled,
    required this.onIncludeAllDuplicatesChanged,
    required this.saving,
    required this.onApply,
  });

  final ImportParseReport report;
  final ImportPlan? plan;
  final bool needsVehicleTarget;
  final List<PhysicalAssetData> vehicles;
  final String? targetAssetId;
  final ValueChanged<String?> onTargetAssetChanged;
  final VoidCallback onGoToAssets;
  final List<String> habitNames;
  final List<Routine> routines;
  final Map<String, String> routineIdByHabit;
  final void Function(String habitName, String? routineId)
  onHabitRoutineChanged;

  /// Yine de eklenecek mükerrer satırların `plan.items` indeksleri.
  final Set<int> includedDuplicates;
  final void Function(int index, bool include) onDuplicateToggled;

  /// "Tümünü seç / temizle" kısayolu.
  final ValueChanged<bool> onIncludeAllDuplicatesChanged;
  final bool saving;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentPlan = plan;
    final selectedDuplicates = currentPlan == null
        ? 0
        : [
            for (var i = 0; i < currentPlan.items.length; i++)
              if (currentPlan.items[i].decision ==
                      ImportRowDecision.duplicate &&
                  includedDuplicates.contains(i))
                i,
          ].length;
    final applyCount =
        (currentPlan == null
            ? 0
            : currentPlan.items
                  .where((i) => i.decision == ImportRowDecision.apply)
                  .length) +
        selectedDuplicates;
    final duplicateCount = currentPlan == null
        ? 0
        : currentPlan.items
              .where((i) => i.decision == ImportRowDecision.duplicate)
              .length;
    final noTargetCount = currentPlan == null
        ? 0
        : currentPlan.items
              .where((i) => i.decision == ImportRowDecision.noTarget)
              .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.importFormatDetected(_formatLabel(l10n, report.format)),
          style: LifeType.sectionLabel(context),
        ),
        const SizedBox(height: LifeTokens.space2),
        Text(
          l10n.importPreviewCounts(report.rows.length, report.errors.length),
          style: LifeType.body(context).copyWith(fontSize: 14),
        ),
        if (report.warnings.contains('multiVehicleFirstOnly')) ...[
          const SizedBox(height: LifeTokens.space2),
          Text(
            l10n.importWarnMultiVehicle,
            style: LifeType.caption(
              context,
            ).copyWith(color: LifePalette.of(context).warning),
          ),
        ],
        if (report.warnings.contains('multiMoodDayCollapsed')) ...[
          const SizedBox(height: LifeTokens.space2),
          Text(
            l10n.importWarnMultiMood,
            style: LifeType.caption(
              context,
            ).copyWith(color: LifePalette.of(context).warning),
          ),
        ],
        if (report.errors.isNotEmpty) ...[
          const SizedBox(height: LifeTokens.space3),
          for (final e in report.errors.take(10))
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                l10n.importErrorLine(e.line, _reasonLabel(l10n, e.reason)),
                style: LifeType.caption(
                  context,
                ).copyWith(fontSize: 12, color: LifePalette.of(context).danger),
              ),
            ),
        ],
        const SizedBox(height: LifeTokens.space5),
        if (needsVehicleTarget) ...[
          Text(
            l10n.importTargetVehicleLabel,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space2),
          if (vehicles.isEmpty)
            EmptyState(
              message: l10n.importTargetVehicleMissing,
              cta: l10n.importTargetVehicleMissingCta,
              onCta: onGoToAssets,
            )
          else
            DropdownButtonFormField<String?>(
              initialValue: targetAssetId,
              decoration: InputDecoration(
                labelText: l10n.importTargetVehicleLabel,
              ),
              items: [
                for (final v in vehicles)
                  DropdownMenuItem(value: v.id, child: Text(v.name)),
              ],
              onChanged: onTargetAssetChanged,
            ),
          const SizedBox(height: LifeTokens.space5),
        ],
        if (habitNames.isNotEmpty) ...[
          Text(
            l10n.importTargetHabitsTitle,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space2),
          for (final habit in habitNames) ...[
            DropdownButtonFormField<String?>(
              initialValue: routineIdByHabit[habit],
              decoration: InputDecoration(labelText: habit),
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text(l10n.importSkipHabit),
                ),
                for (final r in routines)
                  DropdownMenuItem(value: r.id, child: Text(r.name)),
              ],
              onChanged: (v) => onHabitRoutineChanged(habit, v),
            ),
            const SizedBox(height: LifeTokens.space3),
          ],
        ],
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            l10n.importIncludeDuplicates,
            style: LifeType.body(context).copyWith(fontSize: 14),
          ),
          value: duplicateCount > 0 && selectedDuplicates == duplicateCount,
          activeThumbColor: LifePalette.of(context).accent,
          onChanged: duplicateCount == 0 ? null : onIncludeAllDuplicatesChanged,
        ),
        if (selectedDuplicates > 0)
          Text(
            l10n.importIncludeDuplicatesWarn,
            style: LifeType.caption(
              context,
            ).copyWith(fontSize: 12, color: LifePalette.of(context).warning),
          ),
        const SizedBox(height: LifeTokens.space4),
        Text(
          l10n.importPlanSummary(applyCount, duplicateCount, noTargetCount),
          style: LifeType.body(
            context,
          ).copyWith(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: LifeTokens.space3),
        if (currentPlan != null)
          for (var i = 0; i < currentPlan.items.length && i < 30; i++)
            _rowTile(context, l10n, currentPlan.items[i], i),
        const SizedBox(height: LifeTokens.space5),
        LifeButton.accent(
          label: l10n.importApplyCta,
          onPressed:
              (currentPlan == null ||
                  saving ||
                  (applyCount == 0 &&
                      !currentPlan.items.any(
                        (i) => i.decision == ImportRowDecision.notTaken,
                      )))
              ? null
              : onApply,
        ),
      ],
    );
  }

  Widget _rowTile(
    BuildContext context,
    AppLocalizations l10n,
    ImportPlanItem item,
    int index,
  ) {
    final row = item.row;
    final badgeLabel = switch (item.decision) {
      ImportRowDecision.apply => l10n.importDecisionApply,
      ImportRowDecision.duplicate => l10n.importDecisionDuplicate,
      ImportRowDecision.noTarget => l10n.importDecisionNoTarget,
      // The reason (`item.reason`) has no words of its own yet.
      ImportRowDecision.notTaken => l10n.nehirStatusSkipped,
    };
    final badgeColor = switch (item.decision) {
      ImportRowDecision.apply => LifePalette.of(context).success,
      ImportRowDecision.duplicate => LifePalette.of(context).warning,
      ImportRowDecision.noTarget => LifePalette.of(context).inkTertiary,
      ImportRowDecision.notTaken => LifePalette.of(context).warning,
    };
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: LifePalette.of(context).line)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 88,
            child: Text(
              _fmtDate(row.date),
              style: LifeType.numCaption(context),
            ),
          ),
          Expanded(
            child: Text(
              _kindNoun(l10n, row.kind),
              style: LifeType.body(context).copyWith(fontSize: 13),
            ),
          ),
          Text(
            _rowValue(row),
            style: LifeType.numInline(context).copyWith(fontSize: 13),
          ),
          const SizedBox(width: 8),
          Text(
            badgeLabel,
            style: LifeType.caption(context).copyWith(
              fontSize: LifeType.minSize,
              color: badgeColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          // Satır bazlı "yine de ekle": yalnız mükerrer satırlarda.
          // Dokunma alanı ≥44dp (48x48) + ekran okuyucu için satırı
          // tanımlayan etiket (tarih · tür · değer — ekranda görünen metin).
          SizedBox(
            width: 48,
            height: item.decision == ImportRowDecision.duplicate ? 48 : null,
            child: item.decision == ImportRowDecision.duplicate
                ? MergeSemantics(
                    child: Semantics(
                      label:
                          '${_fmtDate(row.date)}, ${_kindNoun(l10n, row.kind)}, '
                          '${_rowValue(row)}, $badgeLabel',
                      checked: includedDuplicates.contains(index),
                      child: Checkbox(
                        key: ValueKey('importDupInclude$index'),
                        value: includedDuplicates.contains(index),
                        onChanged: (v) => onDuplicateToggled(index, v ?? false),
                      ),
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

/// L2-229 — the rows of a finished import the app cannot show; they are kept
/// in the old store. The words name no reason yet.
class ImportNotTaken extends StatelessWidget {
  const ImportNotTaken({super.key, required this.items});
  final List<ImportPlanItem> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(top: LifeTokens.space2),
            child: Text(
              [
                _fmtDate(item.row.date),
                _kindNoun(l10n, item.row.kind),
                _rowValue(item.row),
                l10n.nehirStatusSkipped,
              ].where((t) => t.isNotEmpty).join(' · '),
              style: LifeType.caption(
                context,
              ).copyWith(fontSize: 13, color: LifePalette.of(context).warning),
            ),
          ),
      ],
    );
  }
}

/// L2-156 — the rows of a file that could not be read, so were not saved:
/// each reason with its count, on the result as in the preview.
class ImportUnreadReasons extends StatelessWidget {
  const ImportUnreadReasons({super.key, required this.report});
  final ImportParseReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final byReason = <String, int>{};
    for (final e in report.errors) {
      byReason[e.reason] = (byReason[e.reason] ?? 0) + 1;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final MapEntry(key: reason, value: n) in byReason.entries)
          Padding(
            padding: const EdgeInsets.only(top: LifeTokens.space2),
            child: Text(
              '$n · ${_reasonLabel(l10n, reason)}',
              style: LifeType.caption(context).copyWith(fontSize: 13),
            ),
          ),
      ],
    );
  }
}

// ── Paylaşılan yardımcılar ───────────────────────────────────────────────

String _reasonLabel(AppLocalizations l10n, String reason) => switch (reason) {
  'badDate' => l10n.importReasonBadDate,
  'badNumber' => l10n.importReasonBadNumber,
  'missingField' => l10n.importReasonMissingField,
  'unknownMood' => l10n.importReasonUnknownMood,
  'emptyRow' => l10n.importReasonEmptyRow,
  'tooFewColumns' => l10n.importReasonTooFewColumns,
  'ambiguousNumber' => l10n.importReasonAmbiguousNumber,
  _ => reason,
};

String _formatLabel(AppLocalizations l10n, String format) => switch (format) {
  'fuelio' => l10n.importFormatFuelio,
  'daylio' => l10n.importFormatDaylio,
  'loopHabits' => l10n.importFormatLoopHabits,
  'genericFinance' => l10n.importFormatGenericFinance,
  'drivvo' => l10n.importFormatDrivvo,
  _ => format,
};

String _kindNoun(AppLocalizations l10n, ImportRowKind kind) => switch (kind) {
  ImportRowKind.financeExpense => l10n.importKindFinanceExpense,
  ImportRowKind.financeIncome => l10n.importKindFinanceIncome,
  ImportRowKind.mood => l10n.importKindMood,
  ImportRowKind.fuelRecord => l10n.importKindFuelRecord,
  ImportRowKind.costRecord => l10n.importKindCostRecord,
  ImportRowKind.habitCheck => l10n.importKindHabitCheck,
};

String _fmtDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

String _rowValue(ImportRow row) {
  if (row.amount != null) return row.amount!.toStringAsFixed(2);
  // v2 L-037 — eskiden hardcoded İngilizce 'mood N' basılıyordu (10 dilde
  // aynı). Satırın türü zaten yandaki sütunda lokalize yazıyor; değer
  // sütununda dilden bağımsız ölçek gösterimi yeter.
  if (row.mood != null) return '${row.mood}/5';
  if (row.habitDone != null) return row.habitDone! ? '✓' : '×';
  return '—';
}

/// The picked file as this screen reads it: the picker's copy, or its bytes
/// already in memory (the sources' way in read them and removed the copy).
class _Picked {
  _Picked.file(XFile f)
    : name = f.name,
      path = f.path,
      _file = f,
      _bytes = null;
  _Picked.memory(this.name, Uint8List bytes)
    : path = null,
      _file = null,
      _bytes = bytes;

  final String name;

  /// The picker's copy on disk; null once only the bytes are left.
  final String? path;
  final XFile? _file;
  final Uint8List? _bytes;

  Future<int> length() async => _bytes?.length ?? await _file!.length();

  Future<Uint8List> readAsBytes() async => _bytes ?? await _file!.readAsBytes();
}
