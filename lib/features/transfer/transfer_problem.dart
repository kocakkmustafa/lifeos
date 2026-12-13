import 'package:lifeos/core/transfer/transfer_export_service.dart';
import 'package:lifeos/core/transfer/transfer_format.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Destek adresi: "dürüst metin + destek yolu" (LIFE-142 PR3 md.5).
const String kTransferSupportEmail = 'support@yulalab.com';

/// Dışa aktarmanın kullanıcıya gösterilen sonuçları. Ham hata metni ekrana
/// ASLA konmaz: her hata bu kümeden birine düşer (bilinmeyen → [other]).
enum TransferExportProblem {
  keysUnavailable,
  databaseUnreadable,
  consistencyFailed,
  copyVerificationFailed,
  unsupportedFile,
  other;

  /// Dürüst metin destek yolunu da gösterir.
  bool get offersSupport =>
      this == unsupportedFile ||
      this == keysUnavailable ||
      this == databaseUnreadable ||
      this == other;

  String message(AppLocalizations l10n) => switch (this) {
    keysUnavailable => l10n.xferExportErrKeys(kTransferSupportEmail),
    databaseUnreadable => l10n.xferExportErrDatabase(kTransferSupportEmail),
    consistencyFailed => l10n.xferExportErrConsistency,
    copyVerificationFailed => l10n.xferExportErrVerify,
    unsupportedFile => l10n.xferExportErrUnsupported(kTransferSupportEmail),
    other => l10n.xferExportErrOther(kTransferSupportEmail),
  };

  static TransferExportProblem from(Object error) {
    if (error is TransferExportException) {
      return switch (error.failure) {
        TransferExportFailure.keysUnavailable => keysUnavailable,
        TransferExportFailure.databaseUnreadable => databaseUnreadable,
        TransferExportFailure.consistencyFailed => consistencyFailed,
        TransferExportFailure.copyVerificationFailed => copyVerificationFailed,
        TransferExportFailure.unsupportedFile => unsupportedFile,
      };
    }
    return other;
  }
}

/// Geri yüklemenin kullanıcıya gösterilen sonuçları.
enum TransferRestoreProblem {
  codeFormat,
  wrongCodeOrFile,
  notPackage,
  newerVersion,
  damaged,
  alreadyHasData,
  secureStorage,
  placementInterrupted,
  resumePending,
  other;

  bool get offersSupport => this == other;

  /// Yerleştirme yarıda kaldıysa yeniden başlatma yolu açıktır.
  bool get needsRestart =>
      this == placementInterrupted || this == resumePending;

  String message(AppLocalizations l10n) => switch (this) {
    codeFormat => l10n.xferRestoreErrCodeFormat,
    wrongCodeOrFile => l10n.xferRestoreErrWrong,
    notPackage => l10n.xferRestoreErrNotPackage,
    newerVersion => l10n.xferRestoreErrNewer,
    damaged => l10n.xferRestoreErrDamaged,
    alreadyHasData => l10n.xferRestoreErrHasData,
    secureStorage => l10n.xferRestoreErrStorage,
    placementInterrupted => l10n.xferRestoreErrPlacement,
    resumePending => l10n.xferRestoreErrPending,
    other => l10n.xferRestoreErrOther(kTransferSupportEmail),
  };

  static TransferRestoreProblem from(Object error) {
    if (error is TransferRestoreException) {
      return switch (error.failure) {
        TransferRestoreFailure.packageRejected => _fromPackage(
          error.packageFailure,
        ),
        TransferRestoreFailure.keysInvalid ||
        TransferRestoreFailure.databaseInvalid ||
        TransferRestoreFailure.hiveInvalid => damaged,
        TransferRestoreFailure.alreadyHasData => alreadyHasData,
        TransferRestoreFailure.keyUnavailable => secureStorage,
        TransferRestoreFailure.placementFailed => placementInterrupted,
        TransferRestoreFailure.resumePending => resumePending,
      };
    }
    return other;
  }

  static TransferRestoreProblem _fromPackage(TransferFailure? failure) =>
      switch (failure) {
        TransferFailure.notAPackage => notPackage,
        TransferFailure.newerFormat => newerVersion,
        TransferFailure.wrongCodeOrCorrupted => wrongCodeOrFile,
        TransferFailure.malformedHeader ||
        TransferFailure.truncated ||
        TransferFailure.trailingData ||
        TransferFailure.manifestInvalid ||
        TransferFailure.entryMismatch ||
        TransferFailure.sourceChanged => damaged,
        null => damaged,
      };
}
