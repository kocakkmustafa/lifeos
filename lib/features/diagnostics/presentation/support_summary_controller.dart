import 'package:flutter_riverpod/legacy.dart';

import 'package:lifeos/app/di/account_scope_provider.dart';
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
    required this._read,
    required this._osFamily,
    required this._now,
    required this._copy,
    this._scope = AccountScope.current,
  }) : super(const SupportSummaryState());

  final SupportSummaryFields Function() _read;
  final SupportOsFamily Function() _osFamily;
  final DateTime Function() _now;
  final Future<void> Function(String text) _copy;
  final AccountScope Function() _scope;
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
    // YENİ-15: kapsam await'ten ÖNCE yakalanır; kopyalama sürerken hesap
    // değişirse (A->B ya da A->B->A) önizleme (A'nın verisi) yeni hesabın
    // durumuna geri yazılmaz, durum sıfırlanır.
    var copied = false;
    final wrote = await runAccountScoped<bool>(
      readScope: _scope,
      fetch: (_) async {
        try {
          await _copy(payload);
          return true;
        } catch (_) {
          // OS failures may contain paths/tokens. Only a fixed UI failure is used.
          return false;
        }
      },
      write: (_, ok) {
        copied = ok;
        if (!_disposed) state = SupportSummaryState(preview: preview);
      },
    );
    if (_disposed) return null;
    if (!wrote) {
      state = const SupportSummaryState();
      return null;
    }
    return copied;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
