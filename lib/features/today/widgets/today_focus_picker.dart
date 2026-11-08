import 'package:flutter/material.dart';

import 'package:lifeos/domain/today/priority/today_focus.dart';
import 'package:lifeos/l10n/app_localizations.dart';

String todayFocusAreaLabel(AppLocalizations l10n, TodayFocusArea area) =>
    switch (area) {
      TodayFocusArea.bills => l10n.todayFocusAreaBills,
      TodayFocusArea.appointments => l10n.todayFocusAreaAppointments,
      TodayFocusArea.warranties => l10n.todayFocusAreaWarranties,
    };

/// LIFE-P0-04b: atlanabilir çoklu seçim. Hiçbir seçim zorunlu değildir; boş
/// küme "genel sıralama" demektir. Onboarding ve Ayarlar aynı bileşeni kullanır.
class TodayFocusPicker extends StatelessWidget {
  const TodayFocusPicker({
    required this.selected,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });

  final Set<TodayFocusArea> selected;
  final ValueChanged<Set<TodayFocusArea>> onChanged;

  /// Saklı seçim okunana dek kapalı: yükleme bitmeden dokunuş seçimi ezmesin.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final area in TodayFocusArea.values)
          FilterChip(
            key: ValueKey('today-focus-${area.storageId}'),
            label: Text(todayFocusAreaLabel(l10n, area)),
            selected: selected.contains(area),
            onSelected: !enabled
                ? null
                : (on) {
                    final next = {...selected};
                    on ? next.add(area) : next.remove(area);
                    onChanged(next);
                  },
          ),
      ],
    );
  }
}
