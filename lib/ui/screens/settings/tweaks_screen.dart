import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/theme_mode_provider.dart';
import 'package:lifeos/core/services/tweaks_controller.dart';
import 'package:lifeos/ui/shell/app_shell.dart';
import 'package:lifeos/ui/theme/app_theme.dart';
import 'package:lifeos/ui/theme/tokens.dart';
import 'package:lifeos/ui/widgets/atoms/atoms.dart';

/// `/settings/tweaks` — Tweaks Hub.
///
/// All choices persist to Hive AppMeta via [tweaksProvider]. Dark mode
/// is wired to [themeModeProvider] so it actually flips the global
/// theme. Other dimensions (accent / warmth / density / font) are
/// captured for later wiring into [AppTheme] without breaking the
/// already-shipped warm-paper baseline.
class TweaksScreen extends ConsumerWidget {
  const TweaksScreen({super.key});

  static const _swatches = [
    (AppColors.accent, 'Terracotta'),
    (Color(0xFF3E4459), 'Slate'),
    (Color(0xFF6B8E5A), 'Sage'),
    (Color(0xFFA84A3A), 'Brick'),
    (Color(0xFF5A6B8E), 'Steel'),
    (Color(0xFF8B6B47), 'Walnut'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.lifeos;
    final tweaks = ref.watch(tweaksProvider);
    final tweaksCtl = ref.read(tweaksProvider.notifier);
    final themeMode = ref.watch(themeModeProvider);
    final themeCtl = ref.read(themeModeProvider.notifier);
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);

    return Scaffold(
      backgroundColor: t.bgPrimary,
      body: Column(
        children: [
          const TopBar(title: 'İnce ayar', breadcrumb: 'Ben · Görünüm'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.s5),
              children: [
                const SectionHeader('Aksan'),
                Wrap(
                  spacing: AppSpace.s2,
                  runSpacing: AppSpace.s2,
                  children: _swatches.map((s) {
                    final selected = tweaks.accentArgb == s.$1.toARGB32();
                    return GestureDetector(
                      onTap: () => tweaksCtl.setAccent(s.$1),
                      child: Column(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: s.$1,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected ? t.inkPrimary : t.line,
                                width: selected ? 3 : 1,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(s.$2,
                              style: TextStyle(
                                  fontSize: 11, color: t.inkTertiary)),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Sıcaklık'),
                _SegmentRow(
                  options: const ['warm', 'neutral', 'cool'],
                  labels: const ['Sıcak', 'Nötr', 'Soğuk'],
                  active: tweaks.warmth,
                  onChanged: tweaksCtl.setWarmth,
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Yoğunluk'),
                _SegmentRow(
                  options: const ['compact', 'regular', 'comfy'],
                  labels: const ['Sıkı', 'Standart', 'Geniş'],
                  active: tweaks.density,
                  onChanged: tweaksCtl.setDensity,
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Başlık tipografisi'),
                _SegmentRow(
                  options: const ['fraunces', 'newsreader'],
                  labels: const ['Fraunces', 'Newsreader'],
                  active: tweaks.font,
                  onChanged: tweaksCtl.setFont,
                ),
                const SizedBox(height: AppSpace.s5),
                const SectionHeader('Erişilebilirlik'),
                _ToggleRow(
                  label: 'Karanlık mod',
                  description: 'Kâğıt tonu siyah-kahveye dönüşür',
                  value: isDark,
                  onChanged: (v) =>
                      themeCtl.setThemeMode(v ? ThemeMode.dark : ThemeMode.light),
                ),
                _ToggleRow(
                  label: 'Hareketi azalt',
                  description: 'Animasyonlar yalnızca opacity ile yapılır',
                  value: tweaks.reducedMotion,
                  onChanged: tweaksCtl.setReducedMotion,
                ),
                _ToggleRow(
                  label: 'Büyük tipografi',
                  description: 'Tüm gövde +1 px',
                  value: tweaks.largerText,
                  onChanged: tweaksCtl.setLargerText,
                ),
                const SizedBox(height: AppSpace.s7),
                Container(
                  padding: const EdgeInsets.all(AppSpace.s4),
                  decoration: BoxDecoration(
                    color: t.bgElevated,
                    borderRadius: AppRadius.brLg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Önizleme',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: AppSpace.s2),
                      AiLineCard(
                        message: '"Sade kalsın. Sıcak. Az şey, çok anlam."',
                        accent: tweaks.accent,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.s4),
                Text(
                  'İnce ayarın kâğıt tonunu, başlık fontunu ve yoğunluğu '
                  'değiştirmesi v1.1 tema güncellemesinde tüm ekranlara '
                  'uygulanacak. Bugün için tercihlerin kaydedildi.',
                  style: TextStyle(
                      fontSize: 12, color: t.inkTertiary, height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentRow extends StatelessWidget {
  final List<String> options;
  final List<String> labels;
  final String active;
  final ValueChanged<String> onChanged;
  const _SegmentRow({
    required this.options,
    required this.labels,
    required this.active,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Container(
      decoration: BoxDecoration(
        color: t.bgInset,
        borderRadius: AppRadius.brMd,
      ),
      child: Row(
        children: List.generate(options.length, (i) {
          final on = options[i] == active;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(options[i]),
              child: Container(
                margin: const EdgeInsets.all(3),
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: on ? t.bgPrimary : Colors.transparent,
                  borderRadius: AppRadius.brSm,
                  border: on ? Border.all(color: t.line) : null,
                ),
                alignment: Alignment.center,
                child: Text(
                  labels[i],
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: on ? FontWeight.w600 : FontWeight.w400,
                    color: on ? t.inkPrimary : t.inkSecondary,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleRow({
    required this.label,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.lifeos;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(fontSize: 14, color: t.inkPrimary)),
                Text(description,
                    style: TextStyle(fontSize: 12, color: t.inkTertiary)),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
