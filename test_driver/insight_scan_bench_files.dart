// L2-222: the files the device round leaves behind, one JSON with every
// measured number and one Markdown table, both with the time of the run.
import 'dart:convert';
import 'dart:io';

Future<List<File>> writeBenchFiles(
  Map<String, dynamic>? data,
  Directory root, {
  DateTime? now,
}) async {
  final report = data?['insight_scan_bench'];
  if (report is! Map) {
    throw StateError('the device sent no insight_scan_bench report');
  }
  final at = (now ?? DateTime.now()).toUtc();
  final stamp = at
      .toIso8601String()
      .replaceAll(RegExp(r'[:.]'), '-')
      .substring(0, 19);
  await root.create(recursive: true);
  final json = File('${root.path}/insight_scan_bench_$stamp.json');
  final md = File('${root.path}/insight_scan_bench_$stamp.md');
  await json.writeAsString(
    const JsonEncoder.withIndent('  ').convert({
      'measured_at_utc': at.toIso8601String(),
      ...report.cast<String, Object?>(),
    }),
  );
  final table = (report['table'] as List?) ?? const [];
  await md.writeAsString(
    [
      '${report['title']}',
      'measured at ${at.toIso8601String()} (UTC)',
      '',
      ...table.map((l) => '$l'),
      '',
    ].join('\n'),
  );
  return [json, md];
}
