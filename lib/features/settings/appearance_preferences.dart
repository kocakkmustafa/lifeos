import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/app/di/platform_accessibility_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

@immutable
class AppearancePreferences {
  final bool reduceGlass;
  final bool reduceMotion;
  final ThemeMode themeMode;
  final bool isLoaded;
  const AppearancePreferences({
    this.reduceGlass = false,
    this.reduceMotion = false,
    this.themeMode = ThemeMode.system,
    this.isLoaded = true,
  });

  factory AppearancePreferences.fromMeta(Map<String, dynamic>? meta) =>
      AppearancePreferences(
        reduceGlass: meta?['reduceGlass'] == true,
        reduceMotion: meta?['reduceMotion'] == true,
        themeMode: switch (meta?['appearanceTheme']) {
          'light' => ThemeMode.light,
          'dark' => ThemeMode.dark,
          _ => ThemeMode.system,
        },
      );
}

final appearancePreferencesProvider =
    StateNotifierProvider<AppearanceController, AppearancePreferences>(
      (ref) => AppearanceController(),
    );

class AppearanceController extends StateNotifier<AppearancePreferences> {
  final Future<void> Function(AppearancePreferences) _persist;
  final AppearancePreferences Function() _read;
  bool _saving = false;

  /// Creating the root provider never reads unopened Hive storage.
  AppearanceController({
    AppearancePreferences? initial,
    Future<void> Function(AppearancePreferences)? persist,
    AppearancePreferences Function()? read,
  }) : _persist = persist ?? _save,
       _read = read ?? _readStored,
       super(initial ?? const AppearancePreferences(isLoaded: false));

  static AppearancePreferences _readStored() =>
      AppearancePreferences.fromMeta(HiveService.readAppMeta());

  /// Called by BootScreen after Hive initialization and migrations.
  /// A failed read stays unhydrated, allowing the boot recovery retry.
  bool hydrateFromStorage() {
    if (!mounted) return false;
    if (state.isLoaded) return true;
    try {
      final loaded = _read();
      if (!loaded.isLoaded) return false;
      state = loaded;
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> _save(AppearancePreferences value) async {
    final latest = HiveService.readAppMeta() ?? {};
    await HiveService.writeAppMeta({
      ...latest,
      'reduceGlass': value.reduceGlass,
      'reduceMotion': value.reduceMotion,
      'appearanceTheme': value.themeMode.name,
    });
  }

  Future<bool> update({
    bool? reduceGlass,
    bool? reduceMotion,
    ThemeMode? themeMode,
  }) async {
    if (!mounted || !state.isLoaded || _saving) return false;
    _saving = true;
    final next = AppearancePreferences(
      reduceGlass: reduceGlass ?? state.reduceGlass,
      reduceMotion: reduceMotion ?? state.reduceMotion,
      themeMode: themeMode ?? state.themeMode,
    );
    try {
      await _persist(next);
      if (mounted) state = next;
      return true;
    } catch (_) {
      return false;
    } finally {
      _saving = false;
    }
  }
}

class AppearanceScope extends ConsumerWidget {
  final Widget child;
  const AppearanceScope({super.key, required this.child});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(appearancePreferencesProvider);
    final native = ref.watch(platformAccessibilityProvider);
    final content = Builder(
      builder: (context) {
        final system = MediaQuery.of(context);
        final reduceMotion =
            system.disableAnimations ||
            prefs.reduceMotion ||
            native.reduceMotion;
        return MediaQuery(
          data: system.copyWith(
            disableAnimations: reduceMotion,
            highContrast: system.highContrast || native.highContrast,
          ),
          child: AuroraSettings(
            reduceGlass: prefs.reduceGlass || native.reduceTransparency,
            reduceMotion: reduceMotion,
            child: child,
          ),
        );
      },
    );
    // Root has a View but may not yet have a MaterialApp/MediaQuery.
    return MediaQuery.maybeOf(context) == null
        ? MediaQuery.fromView(view: View.of(context), child: content)
        : content;
  }
}

class AppearanceControls extends ConsumerStatefulWidget {
  const AppearanceControls({super.key});
  @override
  ConsumerState<AppearanceControls> createState() => _AppearanceControlsState();
}

class _AppearanceControlsState extends ConsumerState<AppearanceControls> {
  bool _saving = false;
  Future<void> _save({bool? glass, bool? motion, ThemeMode? theme}) async {
    if (_saving) return;
    setState(() => _saving = true);
    final saved = await ref
        .read(appearancePreferencesProvider.notifier)
        .update(reduceGlass: glass, reduceMotion: motion, themeMode: theme);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!saved) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.v6AppearanceSaveFailed),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(appearancePreferencesProvider);
    final l10n = AppLocalizations.of(context)!;
    final enabled = !_saving && prefs.isLoaded;
    final p = LifePalette.of(context);
    return LifeCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Theme(
        data: Theme.of(context).copyWith(switchTheme: lifeSwitchTheme(p)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Wrap(
                spacing: 8,
                runSpacing: 0,
                children: [
                  for (final option in [
                    (ThemeMode.system, l10n.nightThemeSystem),
                    (ThemeMode.light, l10n.nightThemeLight),
                    (ThemeMode.dark, l10n.nightThemeDark),
                  ])
                    LifeChip(
                      label: option.$2,
                      selected: prefs.themeMode == option.$1,
                      onTap: enabled ? () => _save(theme: option.$1) : null,
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Text(
                l10n.nightThemeHelp,
                style: LifeType.caption(context),
              ),
            ),
            SwitchListTile.adaptive(
              title: Text(l10n.v6ReduceGlass, style: LifeType.body(context)),
              subtitle: Text(
                l10n.v6ReduceGlassHelp,
                style: LifeType.caption(context),
              ),
              value: prefs.reduceGlass,
              onChanged: enabled ? (value) => _save(glass: value) : null,
            ),
            SwitchListTile.adaptive(
              title: Text(l10n.v6ReduceMotion, style: LifeType.body(context)),
              value: prefs.reduceMotion,
              onChanged: enabled ? (value) => _save(motion: value) : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Gümüş Erik anahtarı: 52x32 (Material 3 ölçüsü), açık = erik iz + beyaz
/// başparmak, kapalı = çizgili iz. Konum (sağ/sol) durumu rengin yanında da
/// gösterir; renk tek başına anlam taşımaz.
SwitchThemeData lifeSwitchTheme(LifePalette p) => SwitchThemeData(
  trackColor: WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? p.accent : p.bgInset,
  ),
  trackOutlineColor: WidgetStateProperty.resolveWith(
    (states) =>
        states.contains(WidgetState.selected) ? p.accent : p.inkSecondary,
  ),
  thumbColor: WidgetStateProperty.resolveWith(
    (states) =>
        states.contains(WidgetState.selected) ? p.onAccent : p.inkSecondary,
  ),
);
