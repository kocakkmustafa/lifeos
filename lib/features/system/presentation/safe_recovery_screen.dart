import 'package:lifeos/core/localization/app_locale.dart';
import 'dart:io';

import 'package:flutter/material.dart';

import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/features/system/recovery/typed_reset_confirmation.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';

/// Last-resort error screen shown when `GlobalErrorNotifier.isFatalError`
/// is flipped. Keeps an independent localized, themed recovery shell.
class SafeRecoveryScreen extends StatefulWidget {
  final ThemeMode themeMode;
  final Locale? locale;
  @visibleForTesting
  final VoidCallback? onExit;
  const SafeRecoveryScreen({
    super.key,
    this.themeMode = ThemeMode.system,
    this.locale,
    this.onExit,
  });

  @override
  State<SafeRecoveryScreen> createState() => _SafeRecoveryScreenState();
}

class _SafeRecoveryScreenState extends State<SafeRecoveryScreen> {
  bool _isResetting = false;
  bool _isWiping = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: widget.locale,
      localeListResolutionCallback: AppLocale.resolve,
      // This is a last-resort shell rendered INSTEAD of the main app
      // (see app.dart fatal-error branch), so it must carry its own
      // localization delegates for `AppLocalizations.of` to resolve.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocale.supported,
      themeMode: widget.themeMode,
      theme: buildAppTheme(),
      darkTheme: buildAppTheme(brightness: Brightness.dark),
      highContrastTheme: buildAppTheme(highContrast: true),
      highContrastDarkTheme: buildAppTheme(
        brightness: Brightness.dark,
        highContrast: true,
      ),
      themeAnimationDuration:
          MediaQuery.maybeOf(context) == null || AuroraSettings.still(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      home: Scaffold(
        body: SafeArea(
          child: Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context)!;
              return SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 48),
                    Text(
                      l10n.safeRecoveryCriticalError,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.08 * 11,
                        color: LifePalette.of(context).danger,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.safeRecoveryHeadline,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w500,
                        color: LifePalette.of(context).inkPrimary,
                        height: 1.1,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.only(left: 14),
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: LifePalette.of(context).danger,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Text(
                        l10n.safeRecoveryQuote,
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          fontSize: 16,
                          color: LifePalette.of(context).inkSecondary,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _isResetting ? null : _exitApp,
                        style: FilledButton.styleFrom(
                          backgroundColor: LifePalette.of(context).accent,
                          foregroundColor: LifePalette.of(context).onAccent,
                          minimumSize: const Size.fromHeight(48),
                          shape: const StadiumBorder(),
                        ),
                        child: Text(l10n.safeRecoveryRestart),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: _isResetting
                            ? null
                            : () => _confirmReset(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: LifePalette.of(context).danger,
                          side: BorderSide(color: LifePalette.of(context).line),
                          minimumSize: const Size.fromHeight(48),
                          shape: const StadiumBorder(),
                        ),
                        child: Text(l10n.safeRecoveryResetLocal),
                      ),
                    ),
                    if (_isWiping)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Center(
                          child: CircularProgressIndicator(
                            semanticsLabel: l10n.loading,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    if (_isResetting) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _isResetting = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          backgroundColor: LifePalette.of(context).bgPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            l10n.safeRecoveryResetDialogTitle,
            style: TextStyle(color: LifePalette.of(context).inkPrimary),
          ),
          content: Text(
            l10n.safeRecoveryResetDialogBody,
            style: TextStyle(
              fontStyle: FontStyle.italic,
              color: LifePalette.of(context).inkSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(
                l10n.safeRecoveryResetDialogCancel,
                style: TextStyle(color: LifePalette.of(context).inkSecondary),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                l10n.safeRecoveryResetDialogConfirm,
                style: TextStyle(color: LifePalette.of(context).danger),
              ),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted || !context.mounted) return;
      if (!await confirmResetByWord(context) || !mounted) return;
      setState(() => _isWiping = true);
      await SecureWipeService.wipeAllData();
      if (mounted) _exitApp();
    } catch (_) {
      if (mounted && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.genericError)));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isResetting = false;
          _isWiping = false;
        });
      }
    }
  }

  void _exitApp() => widget.onExit != null ? widget.onExit!() : exit(0);
}
