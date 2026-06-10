import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// First-run medical disclaimer modal.
///
/// Gated by [HiveService.readMedicalDisclaimerAccepted]. The router
/// redirect forces this route until the user accepts; acceptance is
/// persisted in the app meta Hive box so it survives cold starts.
class MedicalDisclaimerScreen extends StatefulWidget {
  /// Optional override — when null, the widget persists the accepted flag
  /// to Hive and navigates back to `/home`. Supplied by Settings when we
  /// want to reuse this screen purely as a viewer.
  final VoidCallback? onAccept;

  /// When true, the accept CTA is shown as the localized "Close" label and
  /// the accept persistence is skipped — used from Settings as a viewer.
  final bool readOnly;

  const MedicalDisclaimerScreen({
    super.key,
    this.onAccept,
    this.readOnly = false,
  });

  @override
  State<MedicalDisclaimerScreen> createState() =>
      _MedicalDisclaimerScreenState();
}

class _MedicalDisclaimerScreenState extends State<MedicalDisclaimerScreen> {
  bool _accepted = false;

  @override
  void initState() {
    super.initState();
    // Auto-accept in debug/simulator builds for screenshot QA
    if (kDebugMode && !widget.readOnly) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _confirm();
      });
    }
  }

  Future<void> _confirm() async {
    if (widget.readOnly) {
      if (widget.onAccept != null) {
        widget.onAccept!();
      } else if (mounted) {
        Navigator.of(context).maybePop();
      }
      return;
    }
    await HiveService.writeMedicalDisclaimerAccepted(true);
    if (widget.onAccept != null) {
      widget.onAccept!();
      return;
    }
    if (!mounted) return;
    if (GoRouter.maybeOf(context) != null) {
      context.go('/home');
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),
              Text(
                l10n.medicalDisclaimerTitle,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(l10n.medicalDisclaimerBody),
                ),
              ),
              if (!widget.readOnly)
                CheckboxListTile(
                  value: _accepted,
                  onChanged: (v) => setState(() => _accepted = v ?? false),
                  title: Text(l10n.medicalDisclaimerAcceptCheckbox),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed:
                      (widget.readOnly || _accepted) ? _confirm : null,
                  child: Text(widget.readOnly
                      ? l10n.medicalDisclaimerCloseButton
                      : l10n.medicalDisclaimerAcceptButton),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
