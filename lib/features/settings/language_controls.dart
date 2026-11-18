import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/localization/app_locale.dart';
import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';

class LanguageControls extends ConsumerStatefulWidget {
  const LanguageControls({super.key});
  @override
  ConsumerState<LanguageControls> createState() => _LanguageControlsState();
}

class _LanguageControlsState extends ConsumerState<LanguageControls> {
  bool _saving = false;
  int _fieldRevision = 0;

  Future<void> _select(String? value) async {
    if (_saving || value == null) return;
    setState(() => _saving = true);
    final saved = await ref
        .read(localePreferencesProvider.notifier)
        .select(value == 'system' ? null : value);
    if (!mounted) return;
    setState(() {
      _saving = false;
      // FormField keeps a tentative selection internally. Recreate it after
      // a failed durable save so it again displays the retained preference.
      if (!saved) _fieldRevision++;
    });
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
    final prefs = ref.watch(localePreferencesProvider);
    final l10n = AppLocalizations.of(context)!;
    return LifeCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: DropdownButtonFormField<String>(
        key: ValueKey(
          '${prefs.locale?.toLanguageTag() ?? 'system'}:$_fieldRevision',
        ),
        initialValue: prefs.locale?.toLanguageTag() ?? 'system',
        isExpanded: true,
        decoration: InputDecoration(
          labelText: l10n.settingsProfileFieldLanguage,
          border: InputBorder.none,
        ),
        items: [
          DropdownMenuItem(value: 'system', child: Text(l10n.nightThemeSystem)),
          for (final entry in AppLocale.names.entries)
            DropdownMenuItem(
              value: entry.key,
              child: Text(
                entry.value,
                textDirection: entry.key == 'ar'
                    ? TextDirection.rtl
                    : TextDirection.ltr,
              ),
            ),
        ],
        onChanged: !_saving && prefs.isLoaded ? _select : null,
      ),
    );
  }
}
