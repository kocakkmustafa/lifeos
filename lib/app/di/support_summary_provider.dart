import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'package:lifeos/app/di/account_scope_provider.dart';
import 'package:lifeos/core/diagnostics/support_summary.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/diagnostics/presentation/support_summary_controller.dart';

/// Read-only local adapter. Does not build the detailed diagnostics bundle.
final class HiveSupportSummaryMetadataSource
    implements SupportSummaryMetadataSource {
  const HiveSupportSummaryMetadataSource();

  @override
  SupportSummaryFields read() {
    if (!HiveService.isInitialized) {
      throw StateError('support_summary_storage_unavailable');
    }
    return SupportSummaryFields.fromMetadata(
      appMeta: HiveService.readAppMeta(),
      scopedMeta: HiveService.readScopedMeta(),
    );
  }
}

final supportSummaryMetadataSourceProvider =
    Provider<SupportSummaryMetadataSource>(
      (ref) => const HiveSupportSummaryMetadataSource(),
    );

final supportSummaryClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

final supportSummaryOsFamilyProvider = Provider<SupportOsFamily>((ref) {
  if (kIsWeb) return SupportOsFamily.web;
  return switch (defaultTargetPlatform) {
    TargetPlatform.android => SupportOsFamily.android,
    TargetPlatform.iOS => SupportOsFamily.ios,
    TargetPlatform.macOS => SupportOsFamily.macos,
    TargetPlatform.windows => SupportOsFamily.windows,
    TargetPlatform.linux => SupportOsFamily.linux,
    TargetPlatform.fuchsia => SupportOsFamily.fuchsia,
  };
});

typedef SupportSummaryClipboardWriter = Future<void> Function(String text);

final supportSummaryClipboardWriterProvider =
    Provider<SupportSummaryClipboardWriter>(
      (ref) =>
          (text) => Clipboard.setData(ClipboardData(text: text)),
    );

final supportSummaryProvider =
    StateNotifierProvider<SupportSummaryController, SupportSummaryState>((ref) {
      // YENİ-15: hesap değişince denetleyici (A'nın önizlemesi) yeniden kurulur.
      ref.watch(accountScopeProvider);
      return SupportSummaryController(
        read: () => ref.read(supportSummaryMetadataSourceProvider).read(),
        osFamily: () => ref.read(supportSummaryOsFamilyProvider),
        now: () => ref.read(supportSummaryClockProvider)(),
        copy: (text) => ref.read(supportSummaryClipboardWriterProvider)(text),
      );
    });
