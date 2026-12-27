import 'package:meta/meta.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/storage/hive_service.dart';

enum ExportFormat { csv, json }

enum ExportRangePreset { days7, days30, custom }

class ExportFilters {
  final ExportFormat format;
  final ExportRangePreset rangePreset;
  final DateTime startDate;
  final DateTime endDate;
  final String? categoryId;
  final bool includeArchived;

  const ExportFilters({
    required this.format,
    required this.rangePreset,
    required this.startDate,
    required this.endDate,
    required this.categoryId,
    required this.includeArchived,
  });

  ExportFilters copyWith({
    ExportFormat? format,
    ExportRangePreset? rangePreset,
    DateTime? startDate,
    DateTime? endDate,
    String? categoryId,
    bool? includeArchived,
  }) {
    return ExportFilters(
      format: format ?? this.format,
      rangePreset: rangePreset ?? this.rangePreset,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      categoryId: categoryId ?? this.categoryId,
      includeArchived: includeArchived ?? this.includeArchived,
    );
  }
}

class ExportPreview {
  final int exportedCount;
  final int skippedInvalid;
  final DateTime start;
  final DateTime end;
  final String categoryLabel;
  final bool includeArchived;

  const ExportPreview({
    required this.exportedCount,
    required this.skippedInvalid,
    required this.start,
    required this.end,
    required this.categoryLabel,
    required this.includeArchived,
  });
}

class ExportRow {
  final String id;
  final String dateKey;
  final String categoryId;
  final String categoryTitle;
  final Object? value;
  final String? note;
  final String createdAtIso;
  final String updatedAtIso;
  final int createdAtEpochMs;
  final int updatedAtEpochMs;

  const ExportRow({
    required this.id,
    required this.dateKey,
    required this.categoryId,
    required this.categoryTitle,
    required this.value,
    required this.note,
    required this.createdAtIso,
    required this.updatedAtIso,
    required this.createdAtEpochMs,
    required this.updatedAtEpochMs,
  });
}

class ExportFilterResult {
  final List<ExportRow> rows;
  final int skippedInvalid;
  final DateTime start;
  final DateTime end;
  final String categoryLabel;

  const ExportFilterResult({
    required this.rows,
    required this.skippedInvalid,
    required this.start,
    required this.end,
    required this.categoryLabel,
  });
}

final exportFiltersProvider =
    NotifierProvider<ExportFiltersNotifier, ExportFilters>(
      ExportFiltersNotifier.new,
    );

class ExportFiltersNotifier extends Notifier<ExportFilters> {
  @override
  ExportFilters build() {
    // "The last 7 (30) days" go along with today; a chosen range stays.
    ref.listen(appDayProvider, (_, _) {
      if (state.rangePreset != ExportRangePreset.custom) {
        setRangePreset(state.rangePreset);
      }
    });
    final now = ref.read(appDayProvider);
    final end = DateTime(now.year, now.month, now.day);
    final start = end.subtract(const Duration(days: 6));
    return ExportFilters(
      format: ExportFormat.csv,
      rangePreset: ExportRangePreset.days7,
      startDate: start,
      endDate: end,
      categoryId: null,
      includeArchived: true,
    );
  }

  void setFormat(ExportFormat format) {
    state = state.copyWith(format: format);
  }

  void setCategoryId(String? id) {
    state = state.copyWith(categoryId: id);
  }

  void setIncludeArchived(bool value) {
    state = state.copyWith(includeArchived: value);
  }

  void setRangePreset(ExportRangePreset preset) {
    final now = ref.read(appDayProvider);
    final end = DateTime(now.year, now.month, now.day);
    DateTime start = state.startDate;
    if (preset == ExportRangePreset.days7) {
      start = end.subtract(const Duration(days: 6));
    } else if (preset == ExportRangePreset.days30) {
      start = end.subtract(const Duration(days: 29));
    }
    state = state.copyWith(rangePreset: preset, startDate: start, endDate: end);
  }

  void setCustomRange(DateTime start, DateTime end) {
    state = state.copyWith(
      rangePreset: ExportRangePreset.custom,
      startDate: DateTime(start.year, start.month, start.day),
      endDate: DateTime(end.year, end.month, end.day),
    );
  }
}

final exportPreviewProvider = Provider<ExportPreview>((ref) {
  ref.watch(appRefreshProvider);
  final filters = ref.watch(exportFiltersProvider);
  final categories = ref.watch(allTrackersProvider);
  final entries = ref.watch(categoryEntriesProvider);
  final result = _buildExportRows(entries, categories, filters);
  return ExportPreview(
    exportedCount: result.rows.length,
    skippedInvalid: result.skippedInvalid,
    start: result.start,
    end: result.end,
    categoryLabel: result.categoryLabel,
    includeArchived: filters.includeArchived,
  );
});

class ExportState {
  final bool isBusy;
  final String? lastPath;
  final AppFailure? error;

  const ExportState({
    required this.isBusy,
    required this.lastPath,
    required this.error,
  });

  ExportState copyWith({bool? isBusy, String? lastPath, AppFailure? error}) {
    return ExportState(
      isBusy: isBusy ?? this.isBusy,
      lastPath: lastPath ?? this.lastPath,
      error: error,
    );
  }
}

final exportControllerProvider =
    NotifierProvider<ExportController, ExportState>(ExportController.new);

class ExportController extends Notifier<ExportState> {
  @override
  ExportState build() {
    return const ExportState(isBusy: false, lastPath: null, error: null);
  }

  /// v2 L-087 (+L-025 ikinci yarısı): dönüş dışa aktarmanın sonucudur —
  /// yok sayan çağıran başarısız dışa aktarmayı 'paylaşıldı' gösterir.
  @useResult
  Future<bool> exportToFile() async {
    // Zaten koşuyorsa yeni tetikleme yok — bu bir HATA değil, çift-dokunuş koruması.
    if (state.isBusy) return false;
    state = state.copyWith(isBusy: true, error: null);
    try {
      final filters = ref.read(exportFiltersProvider);
      final categories = ref.read(allTrackersProvider);
      final entries = ref.read(categoryEntriesProvider);
      final result = _buildExportRows(entries, categories, filters);
      final data = filters.format == ExportFormat.csv
          ? _buildCsv(result.rows)
          : _buildJson(
              rows: result.rows,
              start: result.start,
              end: result.end,
              filters: filters,
              categoryLabel: result.categoryLabel,
              skippedInvalid: result.skippedInvalid,
            );
      final path = _exportPath(
        extension: filters.format == ExportFormat.csv ? 'csv' : 'json',
        categoryLabel: result.categoryLabel,
        start: result.start,
        end: result.end,
      );
      // DEFTER L-025 (P0): burada eskiden `throw StateError('Export not
      // supported')` vardı. `_exportPath` yalnız macOS'ta yol ürettiği için
      // iOS ve ANDROID'de — yani uygulamanın gerçekten yayınlandığı iki
      // platformda — Pro'ya PARA ÖDENEN dışa aktarma her denemede hata
      // veriyordu; üstelik "kilitlenme yok, verini dışa aktar" anlatısı
      // CTA'yı bu ekrana veriyordu.
      //
      // Mobilde doğru yol, kullanıcı-görünür bir dizine yazmak değil,
      // dosyayı SİSTEM PAYLAŞIM SAYFASIYLA sunmaktır (Dosyalar'a kaydet,
      // mail, AirDrop…). `printing` paketi bunu cihazdan hiçbir şey
      // çıkarmadan yapar — doktor raporu PDF'inde zaten kullanılan,
      // gizlilik açısından onaylanmış desen.
      if (path == null) {
        await Printing.sharePdf(
          bytes: Uint8List.fromList(utf8.encode(data)),
          filename: _exportFileName(
            extension: filters.format == ExportFormat.csv ? 'csv' : 'json',
            categoryLabel: result.categoryLabel,
            start: result.start,
            end: result.end,
          ),
        );
      } else {
        final file = File(path);
        await file.writeAsString(data);
      }
      await HiveService.appendLog({
        'level': 'info',
        'tag': 'export',
        'message': 'export_completed',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {
          'path': path,
          'format': filters.format.name,
          'category': result.categoryLabel,
          'start': _dateKey(result.start),
          'end': _dateKey(result.end),
          'exported': result.rows.length,
          'skipped': result.skippedInvalid,
        },
      });
      // Dönüş = BAŞARI, yol DEĞİL. Mobilde kullanıcı-görünür dosya yolu
      // yoktur (paylaşım sayfasıyla sunulur) ve `path` null olur; eskiden
      // çağıran bunu başarısızlık sayıp "dışa aktarma başarısız" gösteriyordu
      // (DEFTER L-025 düzeltmesinin ikinci yarısı). `lastPath` yalnız
      // masaüstünde dolar ve "şuraya kaydedildi" kartını besler.
      state = state.copyWith(isBusy: false, lastPath: path);
      return true;
    } catch (error, stackTrace) {
      await HiveService.appendLog({
        'level': 'error',
        'tag': 'export',
        'message': 'export_failed',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {'error': error.toString()},
      });
      debugPrint('Export failed: $error');
      debugPrint(stackTrace.toString());
      state = state.copyWith(
        isBusy: false,
        error: appFailureFrom(error, stackTrace),
      );
      return false;
    }
  }
}

ExportFilterResult _buildExportRows(
  List<TrackerEntry> entries,
  List<Tracker> categories,
  ExportFilters filters,
) {
  final start = DateTime(
    filters.startDate.year,
    filters.startDate.month,
    filters.startDate.day,
  );
  final end = DateTime(
    filters.endDate.year,
    filters.endDate.month,
    filters.endDate.day,
  );
  final categoryMap = <String, Tracker>{for (final c in categories) c.id: c};
  final selectedCategory = filters.categoryId == null
      ? null
      : categoryMap[filters.categoryId!];
  final categoryLabel = selectedCategory == null
      ? 'All categories'
      : selectedCategory.title;

  final rows = <ExportRow>[];
  int skipped = 0;
  for (final entry in entries) {
    if (entry.dateEpochMs == 0) {
      skipped++;
      continue;
    }
    final date = entry.entryDate;
    if (date.isBefore(start) || date.isAfter(end)) continue;
    final category = categoryMap[entry.trackerId];
    if (category == null) {
      skipped++;
      continue;
    }
    if (!filters.includeArchived && category.isArchived) {
      continue;
    }
    if (filters.categoryId != null && entry.trackerId != filters.categoryId) {
      continue;
    }
    final value =
        entry.valueNum ??
        (entry.valueBool ??
            (entry.valueText?.trim().isEmpty ?? true ? null : entry.valueText));
    final createdAtIso = entry.createdAtEpochMs == 0
        ? ''
        : DateTime.fromMillisecondsSinceEpoch(
            entry.createdAtEpochMs,
          ).toIso8601String();
    final updatedAtIso = entry.updatedAtEpochMs == 0
        ? ''
        : DateTime.fromMillisecondsSinceEpoch(
            entry.updatedAtEpochMs,
          ).toIso8601String();
    rows.add(
      ExportRow(
        id: entry.id,
        dateKey: entry.dateKey,
        categoryId: entry.trackerId,
        categoryTitle: category.title,
        value: value,
        note: entry.note,
        createdAtIso: createdAtIso,
        updatedAtIso: updatedAtIso,
        createdAtEpochMs: entry.createdAtEpochMs,
        updatedAtEpochMs: entry.updatedAtEpochMs,
      ),
    );
  }
  rows.sort((a, b) {
    final cmp = a.dateKey.compareTo(b.dateKey);
    if (cmp != 0) return cmp;
    final c1 = a.createdAtEpochMs.compareTo(b.createdAtEpochMs);
    if (c1 != 0) return c1;
    return a.updatedAtEpochMs.compareTo(b.updatedAtEpochMs);
  });

  return ExportFilterResult(
    rows: rows,
    skippedInvalid: skipped,
    start: start,
    end: end,
    categoryLabel: categoryLabel,
  );
}

@visibleForTesting
String debugBuildExportCsv(List<ExportRow> rows) => _buildCsv(rows);

String _buildCsv(List<ExportRow> rows) {
  final buffer = StringBuffer();
  buffer.writeln(
    'date,categoryId,categoryTitle,value,note,createdAt,updatedAt',
  );
  for (final row in rows) {
    buffer.writeln(
      _csvRow([
        row.dateKey,
        row.categoryId,
        row.categoryTitle,
        row.value,
        row.note ?? '',
        row.createdAtIso,
        row.updatedAtIso,
      ]),
    );
  }
  return buffer.toString();
}

String _buildJson({
  required List<ExportRow> rows,
  required DateTime start,
  required DateTime end,
  required ExportFilters filters,
  required String categoryLabel,
  required int skippedInvalid,
}) {
  final meta = HiveService.readAppMeta() ?? {};
  final schemaVersion = HiveService.readSchemaVersion();
  final data = {
    'meta': {
      'exportedAt': DateTime.now().toIso8601String(),
      'range': {'start': _dateKey(start), 'end': _dateKey(end)},
      'category': filters.categoryId == null
          ? {'all': true}
          : {'id': filters.categoryId, 'title': categoryLabel},
      'includeArchived': filters.includeArchived,
      'schemaVersion': schemaVersion,
      if (meta['appVersion'] != null) 'appVersion': meta['appVersion'],
    },
    'entries': rows
        .map(
          (r) => {
            'id': r.id,
            'date': r.dateKey,
            'categoryId': r.categoryId,
            'categoryTitle': r.categoryTitle,
            'value': r.value,
            'note': r.note,
            'createdAt': r.createdAtIso,
            'updatedAt': r.updatedAtIso,
          },
        )
        .toList(),
    'summary': {'exported': rows.length, 'skippedInvalid': skippedInvalid},
  };
  return jsonEncode(data);
}

String _csvRow(List<Object?> values) {
  return values.map(_escapeCsv).join(',');
}

final _csvFormulaPrefix = RegExp(r'^[\s\u0000-\u001f\u007f\ufeff]*[=+\-@＝＋－＠]');
final _csvLeadingControl = RegExp(r'^[\u0000-\u001f\u007f]');

String _escapeCsv(Object? rawValue) {
  var value = _valueToString(rawValue);
  // Preserve actual numbers (including negatives), not numeric-looking text.
  // CSV quoting alone does not prevent a spreadsheet from evaluating formulas.
  final isFiniteNumber = rawValue is num && rawValue.isFinite;
  final markAsText =
      !isFiniteNumber &&
      (_csvFormulaPrefix.hasMatch(value) || _csvLeadingControl.hasMatch(value));
  if (markAsText) value = "'$value";
  final needsQuotes =
      markAsText ||
      value.contains(',') ||
      value.contains('"') ||
      value.contains('\n') ||
      value.contains('\r');
  if (!needsQuotes) return value;
  final escaped = value.replaceAll('"', '""');
  return '"$escaped"';
}

String _valueToString(Object? value) {
  if (value == null) return '';
  if (value is bool) return value ? 'true' : 'false';
  return value.toString();
}

String? _exportPath({
  required String extension,
  required String categoryLabel,
  required DateTime start,
  required DateTime end,
}) {
  // MASAÜSTÜ yolu: kullanıcının görebileceği ~/Documents/Exports'a yaz.
  // iOS/Android'de böyle bir kullanıcı-görünür dizin YOK — orada dosya
  // paylaşım sayfasıyla sunulur (bkz. çağıran taraf). Bu fonksiyon o
  // platformlarda null döner ve bu artık HATA DEĞİLDİR.
  if (!Platform.isMacOS) return null;
  final home = Platform.environment['HOME'];
  if (home == null || home.isEmpty) return null;
  final docs = Directory('$home/Documents');
  final downloads = Directory('$home/Downloads');
  Directory target;
  if (docs.existsSync()) {
    target = docs;
  } else if (downloads.existsSync()) {
    target = downloads;
  } else {
    target = Directory(home);
  }
  final exportDir = Directory('${target.path}/Exports');
  if (!exportDir.existsSync()) {
    exportDir.createSync(recursive: true);
  }
  return '${exportDir.path}/${_exportFileName(extension: extension, categoryLabel: categoryLabel, start: start, end: end)}';
}

/// Dosya adı — masaüstünde diske yazarken de mobilde paylaşım sayfasına
/// verirken de AYNI ad kullanılır (tek kaynak).
String _exportFileName({
  required String extension,
  required String categoryLabel,
  required DateTime start,
  required DateTime end,
}) {
  final ts = DateTime.now();
  String two(int v) => v.toString().padLeft(2, '0');
  final range = '${_dateKey(start)}-${_dateKey(end)}';
  final safeCat = _slug(categoryLabel.isEmpty ? 'all' : categoryLabel);
  return 'lifeos_export_entries_${safeCat}_$range'
      '_${ts.year}${two(ts.month)}${two(ts.day)}_'
      '${two(ts.hour)}${two(ts.minute)}${two(ts.second)}.$extension';
}

String _slug(String value) {
  final lower = value.toLowerCase();
  final safe = lower.replaceAll(RegExp(r'[^a-z0-9]+'), '_');
  return safe
      .replaceAll(RegExp(r'_+'), '_')
      .replaceAll(RegExp(r'^_+'), '')
      .replaceAll(RegExp(r'_+$'), '');
}

String _dateKey(DateTime dt) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${dt.year}-${two(dt.month)}-${two(dt.day)}';
}
