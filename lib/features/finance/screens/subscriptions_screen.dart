import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/finance/subscriptions` — Claude Design V2.
///
/// 1:1 port of `Subscriptions.html`: Fraunces hero "₺487 / ay" + italic
/// caption, 4-segment allocation bar, AI cumle line, 5 active subscriptions
/// + 2 unused with `Kullanılmıyor` accent-soft badge, annual savings
/// callout, hairline footnote.
class SubscriptionsScreen extends StatelessWidget {
  const SubscriptionsScreen({super.key});

  // Domain-ish colors for sub categories
  static const _ent = Color(0xFF8E6BA0); // plum
  static const _prod = Color(0xFF4A6FA5); // slate
  static const _health = Color(0xFF6B8E5A); // sage
  static const _other = Color(0xFF8B7355); // walnut

  static const _active = <_Sub>[
    _Sub(
      title: 'Spotify Premium',
      meta: 'aylık · sonraki ödeme 18 Mayıs · kullanım: günlük',
      price: '₺59',
      period: '/ ay',
      color: _ent,
    ),
    _Sub(
      title: 'Netflix Standart',
      meta: 'aylık · sonraki ödeme 22 Mayıs · kullanım: haftada 3 gün',
      price: '₺149',
      period: '/ ay',
      color: _ent,
    ),
    _Sub(
      title: 'iCloud+ 200GB',
      meta: 'aylık · sonraki ödeme 3 Haz · kullanım: %78 dolu',
      price: '₺49',
      period: '/ ay',
      color: _prod,
    ),
    _Sub(
      title: 'Notion Plus',
      meta: 'yıllık · son ödeme 11 Eyl 2025 · kullanım: günlük',
      price: '₺77',
      period: '/ ay · ₺924/yıl',
      color: _prod,
    ),
    _Sub(
      title: 'MACFit Üyelik',
      meta: 'aylık · sonraki ödeme 1 Haz · kullanım: ayda 12 ziyaret',
      price: '₺89',
      period: '/ ay',
      color: _health,
    ),
  ];

  static const _unused = <_Sub>[
    _Sub(
      title: 'Disney+ Standart',
      meta: 'aylık · sonraki ödeme 14 Mayıs · son giriş 58 gün önce',
      price: '₺96',
      period: '/ ay',
      color: _ent,
      unused: true,
    ),
    _Sub(
      title: 'Headspace Yıllık',
      meta: 'yıllık · son ödeme 22 Kas 2025 · son giriş 4 ay önce',
      price: '₺43',
      period: '/ ay · ₺516/yıl',
      color: _other,
      unused: true,
    ),
  ];

  static const _alloc = [
    (_ent, 0.47, 'Eğlence', '₺229'),
    (_prod, 0.26, 'Üretkenlik', '₺126'),
    (_health, 0.18, 'Sağlık', '₺89'),
    (_other, 0.09, 'Diğer', '₺43'),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: LifeTokens.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: () => context.go('/finance'),
                    icon: const Icon(Icons.chevron_left,
                        size: 18, color: LifeTokens.inkSecondary),
                    label: Text(l10n.financeSubsBackLabel,
                        style: LifeType.body(context).copyWith(
                          fontSize: 14,
                          color: LifeTokens.inkSecondary,
                        )),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  const Spacer(),
                  Text(l10n.financeSubsAddButton,
                      style: LifeType.body(context).copyWith(
                        fontSize: 13,
                        color: LifeTokens.accent,
                        fontWeight: FontWeight.w500,
                      )),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
                children: [
                  // Hero
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('₺',
                          style: LifeType.numCaption(context).copyWith(
                            fontSize: 18,
                            color: LifeTokens.inkTertiary,
                          )),
                      const SizedBox(width: 2),
                      Text('487',
                          style: LifeType.numLarge(context).copyWith(fontSize: 36)),
                      const SizedBox(width: 6),
                      Text('/ ay',
                          style: LifeType.numCaption(context).copyWith(
                            fontSize: 14,
                            color: LifeTokens.inkTertiary,
                          )),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('"5 aktif · 2 kullanılmıyor"',
                      style: LifeType.aiVoice(context).copyWith(fontSize: 14)),

                  const SizedBox(height: LifeTokens.space4),
                  // Allocation bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: SizedBox(
                      height: 6,
                      child: Row(
                        children: [
                          for (var i = 0; i < _alloc.length; i++) ...[
                            if (i > 0) const SizedBox(width: 2),
                            Expanded(
                              flex: (_alloc[i].$2 * 100).round(),
                              child: Container(color: _alloc[i].$1),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: LifeTokens.space3),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      for (final a in _alloc)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: a.$1,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(a.$3,
                                style: LifeType.caption(context)
                                    .copyWith(fontSize: 12)),
                            const SizedBox(width: 6),
                            Text(a.$4,
                                style: LifeType.numCaption(context)
                                    .copyWith(fontSize: 12)),
                          ],
                        ),
                    ],
                  ),

                  const SizedBox(height: LifeTokens.space5),
                  AiCard(
                    roleTag: l10n.financeSubsRoleTagFinance,
                    body:
                        '"Bu ay 2 abonelik kullanılmıyor. ₺139 / ay · ₺1.668 / yıl iptal fırsatı var."',
                  ),

                  const SizedBox(height: LifeTokens.space5),
                  Text(l10n.financeSubsSectionActive,
                      style: LifeType.sectionLabel(context)),
                  const SizedBox(height: LifeTokens.space2),
                  for (final s in _active) _SubRow(sub: s),

                  const SizedBox(height: LifeTokens.space5),
                  Text(l10n.financeSubsSectionUnused,
                      style: LifeType.sectionLabel(context)),
                  const SizedBox(height: LifeTokens.space2),
                  for (final s in _unused) _SubRow(sub: s),

                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    decoration: BoxDecoration(
                      color: LifeTokens.accentSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(
                            style: LifeType.aiVoice(context).copyWith(
                              fontSize: 13.5,
                              color: LifeTokens.inkPrimary,
                            ),
                            children: const [
                              TextSpan(
                                  text:
                                      '"2 aboneliği iptal edersen yılda '),
                              TextSpan(
                                text: '₺1.668',
                                style: TextStyle(
                                  fontStyle: FontStyle.normal,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              TextSpan(text: ' tasarruf — DCA fonuna ekleyebilirim."'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.financeSubsCancelBothLink,
                          style: LifeType.body(context).copyWith(
                            fontSize: 13,
                            color: LifeTokens.accent,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.only(top: 18),
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: LifeTokens.line)),
                    ),
                    child: Text(
                      l10n.financeSubsFooterNote,
                      style: LifeType.caption(context).copyWith(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Sub {
  final String title;
  final String meta;
  final String price;
  final String period;
  final Color color;
  final bool unused;
  const _Sub({
    required this.title,
    required this.meta,
    required this.price,
    required this.period,
    required this.color,
    this.unused = false,
  });
}

class _SubRow extends StatelessWidget {
  final _Sub sub;
  const _SubRow({required this.sub});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: LifeTokens.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: sub.color,
                shape: BoxShape.circle,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sub.title,
                    style: LifeType.h2(context).copyWith(
                      fontSize: 16,
                      color: sub.unused
                          ? LifeTokens.inkSecondary
                          : LifeTokens.inkPrimary,
                    )),
                const SizedBox(height: 2),
                Text(sub.meta,
                    style: LifeType.caption(context).copyWith(fontSize: 12)),
              ],
            ),
          ),
          if (sub.unused)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              margin: const EdgeInsets.only(right: 10, top: 2),
              decoration: BoxDecoration(
                color: LifeTokens.accentSoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                l10n.financeSubsUnusedBadge,
                style: LifeType.caption(context).copyWith(
                  fontSize: 10,
                  color: LifeTokens.accent,
                ),
              ),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(sub.price,
                  style: LifeType.numInline(context).copyWith(fontSize: 15)),
              const SizedBox(height: 2),
              Text(sub.period,
                  style: LifeType.numCaption(context).copyWith(fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }
}
