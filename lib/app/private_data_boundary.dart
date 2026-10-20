import 'package:lifeos/core/localization/app_locale.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

/// Composition-root boundary for private widget state, including navigator
/// overlays and TextEditingControllers outside Riverpod.
class PrivateDataBoundary extends StatefulWidget {
  const PrivateDataBoundary({
    super.key,
    required this.child,
    this.locale,
    this.themeMode = ThemeMode.system,
  });
  final Widget child;
  final Locale? locale;
  final ThemeMode themeMode;

  @override
  State<PrivateDataBoundary> createState() => _PrivateDataBoundaryState();
}

class _PrivateDataBoundaryState extends State<PrivateDataBoundary>
    implements PrivateDataResource {
  bool _retrying = false;
  ThemeMode? _lastVisibleThemeMode;
  int _detachedGeneration = -1;
  final _detachments = <int, Completer<void>>{};

  @override
  void initState() {
    super.initState();
    PrivateDataResources.register(this);
  }

  @override
  void dispose() {
    PrivateDataResources.unregister(this);
    for (final pending in _detachments.values) {
      if (!pending.isCompleted) pending.complete();
    }
    _detachments.clear();
    super.dispose();
  }

  @override
  Future<void> closeForErasure() async {
    if (!AccountErasureUi.state.value.busy || !mounted) return;
    // A real frame must remove every private Element/WidgetRef before the
    // service can finish and make fresh repositories writable. Otherwise a
    // retained callback could borrow a fresh provider before its next frame.
    final generation = AccountErasureUi.state.value.generation;
    if (_detachedGeneration >= generation) return;
    await _detachments.putIfAbsent(generation, Completer<void>.new).future;
  }

  @override
  void invalidatePrivateState() {}

  @override
  Future<void> reopenAfterErasure() async {}

  @override
  Widget build(
    BuildContext context,
  ) => ValueListenableBuilder<AccountErasureUiState>(
    valueListenable: AccountErasureUi.state,
    builder: (context, state, _) {
      if (!state.busy && !state.failed && !state.remoteDeletionUnconfirmed) {
        _lastVisibleThemeMode = widget.themeMode;
        return KeyedSubtree(
          key: ValueKey(state.generation),
          child: widget.child,
        );
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _detachedGeneration = state.generation;
        _detachments.remove(state.generation)?.complete();
      });
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: widget.locale,
        localeListResolutionCallback: AppLocale.resolve,
        // Keep only the last visible enum while private providers are erased.
        // New normal content adopts the fresh preference after the shell exits.
        themeMode: _lastVisibleThemeMode ?? widget.themeMode,
        theme: buildAppTheme(),
        darkTheme: buildAppTheme(brightness: Brightness.dark),
        highContrastTheme: buildAppTheme(highContrast: true),
        highContrastDarkTheme: buildAppTheme(
          brightness: Brightness.dark,
          highContrast: true,
        ),
        // The erasure shell needs no animated theme transition.
        themeAnimationDuration: Duration.zero,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocale.supported,
        home: Scaffold(
          body: SafeArea(
            child: Builder(
              builder: (context) {
                final l10n = AppLocalizations.of(context)!;
                return Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (state.busy) ...[
                          CircularProgressIndicator(
                            semanticsLabel: l10n.loading,
                          ),
                          const SizedBox(height: 16),
                          Text(l10n.loading),
                        ] else if (state.failed) ...[
                          Text(
                            l10n.settingsAccountDeleteFailedSnack(
                              l10n.genericError,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: _retrying || state.retry == null
                                ? null
                                : () async {
                                    setState(() => _retrying = true);
                                    try {
                                      await state.retry!();
                                    } catch (_) {
                                      // The content-free failure/retry state remains visible.
                                    } finally {
                                      if (mounted) {
                                        setState(() => _retrying = false);
                                      }
                                    }
                                  },
                            child: Text(l10n.retry),
                          ),
                        ] else ...[
                          Text(
                            l10n.settingsRemoteDeletionUnconfirmedTitle,
                            style: Theme.of(context).textTheme.titleLarge,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.settingsRemoteDeletionUnconfirmedBody,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: AccountErasureUi
                                .acknowledgeRemoteDeletionNotice,
                            child: Text(l10n.close),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );
    },
  );
}
