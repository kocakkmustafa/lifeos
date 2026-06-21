import 'dart:io';

import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Last-resort error screen shown when `GlobalErrorNotifier.isFatalError`
/// is flipped. Claude Design V2: warm paper, italic Fraunces error
/// quote, terracotta restart CTA.
class SafeRecoveryScreen extends StatelessWidget {
  const SafeRecoveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // This is a last-resort shell rendered INSTEAD of the main app
      // (see app.dart fatal-error branch), so it must carry its own
      // localization delegates for `AppLocalizations.of` to resolve.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: LifeTokens.bgPrimary,
      ),
      home: Scaffold(
        backgroundColor: LifeTokens.bgPrimary,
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
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.08 * 11,
                        color: LifeTokens.danger,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.safeRecoveryHeadline,
                      style: const TextStyle(
                        fontFamily: 'Fraunces',
                        fontSize: 28,
                        fontWeight: FontWeight.w500,
                        color: LifeTokens.inkPrimary,
                        height: 1.1,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.only(left: 14),
                      decoration: const BoxDecoration(
                        border: Border(
                          left: BorderSide(
                              color: LifeTokens.danger, width: 2),
                        ),
                      ),
                      child: Text(
                        l10n.safeRecoveryQuote,
                        style: const TextStyle(
                          fontFamily: 'Fraunces',
                          fontStyle: FontStyle.italic,
                          fontSize: 16,
                          color: LifeTokens.inkSecondary,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => exit(0),
                        style: FilledButton.styleFrom(
                          backgroundColor: LifeTokens.accent,
                          foregroundColor: LifeTokens.bgPrimary,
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
                        onPressed: () => _confirmReset(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: LifeTokens.danger,
                          side: const BorderSide(color: LifeTokens.line),
                          minimumSize: const Size.fromHeight(48),
                          shape: const StadiumBorder(),
                        ),
                        child: Text(l10n.safeRecoveryResetLocal),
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

  void _confirmReset(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: LifeTokens.bgPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          l10n.safeRecoveryResetDialogTitle,
          style: const TextStyle(
            fontFamily: 'Fraunces',
            color: LifeTokens.inkPrimary,
          ),
        ),
        content: Text(
          l10n.safeRecoveryResetDialogBody,
          style: const TextStyle(
            fontFamily: 'Fraunces',
            fontStyle: FontStyle.italic,
            color: LifeTokens.inkSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.safeRecoveryResetDialogCancel,
                style: const TextStyle(color: LifeTokens.inkSecondary)),
          ),
          TextButton(
            onPressed: _performReset,
            child: Text(l10n.safeRecoveryResetDialogConfirm,
                style: const TextStyle(color: LifeTokens.danger)),
          ),
        ],
      ),
    );
  }

  void _performReset() async {
    exit(0);
  }
}
