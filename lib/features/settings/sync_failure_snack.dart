import 'package:flutter/material.dart';
import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

/// What a sync run that ended with [code] (`lastSyncError`) says.
///
/// L2-130: a record too large for the server is no general failure: it stays
/// here, and the run went on with the others.
SnackBar syncFailureSnackBar(BuildContext context, String code) =>
    code == kSyncErrRecordTooLarge
    ? stayingSnackBar(
        AppLocalizations.of(context)!.settingsSyncTooLargeSnack,
        matter: Matter.sync,
      )
    : failureSnackBar(
        context,
        UnknownFailure(cause: code.isEmpty ? null : code),
        matter: Matter.sync,
      );
