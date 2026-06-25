// lib/features/common/presentation/domain_content_screen.dart
//
// Yeniden-kullanılabilir domain içerik şablonu.
// 5 placeholder ekranı tek tutarlı kalıpla doldurur:
//   Eğitim → Kurslar / Kitaplar / Alışkanlıklar / Hedefler
//   Yaşam  → Günlük Özet (DailySummaryView varyantı)
//
// Tüm widget'lar SAF / props-tabanlı — yeni state/provider/persistence yok.
// Hiçbir renk/ölçü/font hardcoded değildir — hepsi LifeTokens / LifeType.

import 'package:flutter/material.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/design/atoms.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Tipler
// ─────────────────────────────────────────────────────────────────────────────

class DomainItem {
  const DomainItem({
    required this.title,
    this.subtitle,
    this.trailing,
    this.progress, // 0..1 opsiyonel
  });

  final String title;
  final String? subtitle;
  final String? trailing;
  final double? progress;
}

class SummaryStat {
  const SummaryStat({
    required this.label,
    required this.value,
    this.icon,
  });

  final String label;
  final String value;
  final IconData? icon;
}

// ─────────────────────────────────────────────────────────────────────────────
// 1) DomainContentScreen
// ─────────────────────────────────────────────────────────────────────────────

class DomainContentScreen extends StatelessWidget {
  const DomainContentScreen({
    super.key,
    required this.title,
    this.subtitle,
    required this.items,
    this.emptyMessage,
    this.onAdd,
    this.onTap,
    this.loading = false,
  });

  final String title;
  final String? subtitle;
  final List<DomainItem> items;
  final String? emptyMessage;
  final VoidCallback? onAdd;
  final void Function(DomainItem)? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return LifePageScaffold(
      topBar: LifeTopBar(
        leftLabel: title,
        showBack: true,
        // üst sağ aksiyon yalnız onAdd verilmişse
        trailing: onAdd != null
            ? [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onAdd,
                  child: Text(
                    AppLocalizations.of(context)!.brainDomainAddAction,
                    style:
                        LifeType.caption(context).copyWith(color: LifeTokens.accent),
                  ),
                ),
              ]
            : null,
      ),
      child: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty) {
      return EmptyState(
        message: emptyMessage ??
            AppLocalizations.of(context)!.domainContentEmptyDefault,
      );
    }
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: LifeTokens.space5,
        vertical: LifeTokens.space4,
      ),
      children: <Widget>[
        if (subtitle != null) ...<Widget>[
          Text(subtitle!, style: LifeType.caption(context)),
          const SizedBox(height: LifeTokens.space4),
        ],
        for (final DomainItem item in items)
          _DomainRow(item: item, onTap: onTap),
      ],
    );
  }
}

class _DomainRow extends StatelessWidget {
  const _DomainRow({required this.item, required this.onTap});
  final DomainItem item;
  final void Function(DomainItem)? onTap;

  @override
  Widget build(BuildContext context) {
    final Widget content = Container(
      padding: const EdgeInsets.symmetric(vertical: LifeTokens.space4),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: LifeTokens.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(item.title, style: LifeType.body(context)),
                    if (item.subtitle != null) ...<Widget>[
                      const SizedBox(height: LifeTokens.space1),
                      Text(item.subtitle!, style: LifeType.caption(context)),
                    ],
                  ],
                ),
              ),
              if (item.trailing != null) ...<Widget>[
                const SizedBox(width: LifeTokens.space3),
                Text(
                  item.trailing!,
                  style: LifeType.numCaption(context).copyWith(color: LifeTokens.inkPrimary),
                ),
              ],
            ],
          ),
          if (item.progress != null) ...<Widget>[
            const SizedBox(height: LifeTokens.space3),
            _ProgressLine(value: item.progress!.clamp(0.0, 1.0)),
          ],
        ],
      ),
    );

    if (onTap == null) return content;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTap!(item),
      child: content,
    );
  }
}

class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.value});
  final double value; // 0..1

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        return Stack(
          children: <Widget>[
            Container(
              height: 4,
              decoration: BoxDecoration(
                color: LifeTokens.bgInset,
                borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
              ),
            ),
            Container(
              height: 4,
              width: c.maxWidth * value,
              decoration: BoxDecoration(
                color: LifeTokens.accent,
                borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// 3) DailySummaryView — "Günlük Özet" varyantı
// ─────────────────────────────────────────────────────────────────────────────

class DailySummaryView extends StatelessWidget {
  const DailySummaryView({
    super.key,
    required this.stats,
    this.note,
    this.loading = false,
  });

  final List<SummaryStat> stats;
  final String? note;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (stats.isEmpty && (note == null || note!.isEmpty)) {
      return EmptyState(
        message:
            AppLocalizations.of(context)!.brainDomainDailySummaryEmpty,
      );
    }

    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: LifeTokens.space5,
        vertical: LifeTokens.space4,
      ),
      children: <Widget>[
        Text(AppLocalizations.of(context)!.brainDomainTodayLabel,
            style: LifeType.sectionLabel(context)),
        const SizedBox(height: LifeTokens.space3),
        for (int i = 0; i < stats.length; i++) ...<Widget>[
          _StatRow(stat: stats[i]),
          if (i < stats.length - 1)
            const SizedBox(height: LifeTokens.space2),
        ],
        if (note != null && note!.isNotEmpty) ...<Widget>[
          const SizedBox(height: LifeTokens.space5),
          AiCard(body: note!),
        ],
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.stat});
  final SummaryStat stat;

  @override
  Widget build(BuildContext context) {
    if (stat.icon == null) {
      return MetricRow(label: stat.label, value: stat.value);
    }
    // İkon varsa MetricRow'u ikonla zenginleştir.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: LifeTokens.space2),
      child: Row(
        children: <Widget>[
          Icon(stat.icon, size: 16, color: LifeTokens.inkTertiary),
          const SizedBox(width: LifeTokens.space2),
          Expanded(child: Text(stat.label, style: LifeType.body(context))),
          Text(
            stat.value,
            style: LifeType.numCaption(context).copyWith(color: LifeTokens.inkPrimary),
          ),
        ],
      ),
    );
  }
}
