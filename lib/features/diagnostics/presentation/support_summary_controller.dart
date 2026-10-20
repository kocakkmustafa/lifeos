import 'package:flutter_riverpod/legacy.dart';

import 'package:lifeos/core/diagnostics/support_summary.dart';

final class SupportSummaryState {
  const SupportSummaryState({
    this.preview,
    this.isCopying = false,
    this.generationFailed = false,
  });

  final SupportSummary? preview;
  final bool isCopying;
  final bool generationFailed;
}

/// Production controller. Construction/preview never invoke clipboard writes.
/// The UI alone invokes copyPreview after an explicit tap on Copy summary.
final class SupportSummaryController
    extends StateNotifier<SupportSummaryState> {
  SupportSummaryController({
    required SupportSummaryFields Function() read,
    required SupportOsFamily Function() osFamily,
    required DateTime Function() now,
    required Future<void> Function(String text) copy,
  }) : _read = read,
       _osFamily = osFamily,
       _now = now,
       _copy = copy,
       super(const SupportSummaryState());

  final SupportSummaryFields Function() _read;
  final SupportOsFamily Function() _osFamily;
  final DateTime Function() _now;
  final Future<void> Function(String text) _copy;
  bool _disposed = false;

  bool generatePreview() {
    if (_disposed || state.isCopying) return false;
    try {
      final summary = buildSupportSummary(
        fields: _read(),
        osFamily: _osFamily(),
        generatedAt: _now(),
      );
      state = SupportSummaryState(preview: summary);
      return true;
    } catch (_) {
      // Deliberately discard the previous preview. Never render/log exceptions.
      state = const SupportSummaryState(generationFailed: true);
      return false;
    }
  }

  /// null means no copy was attempted (no preview, busy, or disposed).
  Future<bool?> copyPreview() async {
    if (_disposed || state.isCopying) return null;
    final preview = state.preview;
    if (preview == null) return null;
    // This immutable payload is exactly the text displayed in the preview.
    final payload = preview.toJson();
    state = SupportSummaryState(preview: preview, isCopying: true);
    var copied = false;
    try {
      await _copy(payload);
      copied = true;
    } catch (_) {
      // OS failures may contain paths/tokens. Only a fixed UI failure is used.
    }
    if (_disposed) return null;
    state = SupportSummaryState(preview: preview);
    return copied;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
