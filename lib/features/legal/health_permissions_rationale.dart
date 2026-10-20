import 'package:lifeos/core/localization/app_locale.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:lifeos/features/legal/legal_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

/// System-launched, read-only policy. Uses the same localized document as the
/// app but no router, ProviderScope, account, preferences or permission APIs.
class HealthPermissionsRationaleApp extends StatelessWidget {
  const HealthPermissionsRationaleApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocale.supported,
      localeListResolutionCallback: AppLocale.resolve,
    theme: buildAppTheme(),
    darkTheme: buildAppTheme(brightness: Brightness.dark),
    highContrastTheme: buildAppTheme(highContrast: true),
    highContrastDarkTheme: buildAppTheme(
      brightness: Brightness.dark,
      highContrast: true,
    ),
    home: const _PolicyScreen(),
  );
}

class _PolicyScreen extends StatelessWidget {
  const _PolicyScreen();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final doc = privacyDocument(l10n);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('LifeOS'),
        leading: IconButton(
          tooltip: l10n.close,
          onPressed: SystemNavigator.pop,
          icon: const Icon(Icons.close),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(doc.title, style: text.headlineLarge),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.legalLastUpdated(doc.lastUpdated),
                style: text.bodySmall,
              ),
              const SizedBox(height: 24),
              for (final section in doc.sections) ...[
                Semantics(
                  header: true,
                  child: Text(section.heading, style: text.headlineSmall),
                ),
                const SizedBox(height: 8),
                for (final paragraph in section.paragraphs) ...[
                  Text(paragraph, style: text.bodyLarge),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 16),
              ],
              Text(doc.contactNote, style: text.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
