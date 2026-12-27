import 'package:flutter/material.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';

/// What a sync run that ended with [code] (`lastSyncError`) says.
///
/// L2-130: a record too large for the server is no general failure: it stays
/// here, and the run went on with the others.
SnackBar syncFailureSnackBar(BuildContext context, String code) =>
    code == kSyncErrRecordTooLarge
    ? SnackBar(
        content: Text(AppLocalizations.of(context)!.settingsSyncTooLargeSnack),
        duration: const Duration(seconds: 10),
      )
    : failureSnackBar(
        context,
        UnknownFailure(cause: code.isEmpty ? null : code),
      );
