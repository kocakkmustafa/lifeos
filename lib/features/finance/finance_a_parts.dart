// LIFE-UI-05 — Finans A ekranlarının ortak yapı taşları (yalnız bu ekranlara
// aittir): bölüm etiketi, satır, anahtar-değer, güven metni, yardımcılar.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/domain/finance/finance_category.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

const EdgeInsets kFinPadding = EdgeInsets.fromLTRB(20, 16, 20, 32);

/// Büyük yazıda (≈%140 üstü) yan yana öğeler alt alta dizilir.
bool finLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(15) / 15 > 1.4;

String finMonthName(BuildContext context, DateTime d) =>
    DateFormat.MMMM(Localizations.localeOf(context).toString()).format(d);

String finDayMonth(BuildContext context, DateTime d) =>
    DateFormat('d MMM', Localizations.localeOf(context).toString()).format(d);

String finMonthYear(BuildContext context, DateTime d) =>
    DateFormat.yMMMM(Localizations.localeOf(context).toString()).format(d);

/// The stored category [c] in words of the app's language: what the app wrote
/// itself reads "Other", what the person named stays as named.
String finCategory(BuildContext context, String c) => isUntoldFinanceCategory(c)
    ? AppLocalizations.of(context)!.financeCategoryOther
    : c;

DateTime? finParseDate(String? iso) =>
    iso == null ? null : DateTime.tryParse(iso);

/// 12 pt büyük harf bölüm etiketi.
class FinSection extends StatelessWidget {
  const FinSection(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: LifeTokens.space5, bottom: 8),
    child: Semantics(
      header: true,
      child: Text(
        LifeType.upperOf(context, text),
        style: LifeType.label(context),
      ),
    ),
  );
}

/// Kart içinde tek satır açıklama / boş durum.
class FinNote extends StatelessWidget {
  const FinNote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => LifeCard(
    child: SizedBox(
      width: double.infinity,
      child: Text(text, style: LifeType.caption(context)),
    ),
  );
}

/// Sayfa sonu güven metinleri.
class FinTrust extends StatelessWidget {
  const FinTrust(this.lines, {super.key});
  final List<String> lines;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final l in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              l,
              key: const ValueKey('finance-trust'),
              style: LifeType.caption(context),
            ),
          ),
      ],
    ),
  );
}

/// Satırları tek kartta toplar.
class FinRows extends StatelessWidget {
  const FinRows({super.key, required this.rows});
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => LifeCard(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(children: rows),
  );
}

/// En az 56 dp satır: başlık (+alt yazı), sağda değer, isteğe bağlı çubuk ve
/// alt açıklama. Büyük yazıda değer başlığın altına iner (taşma yok).
class FinRow extends StatelessWidget {
  const FinRow({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.valueColor,
    this.bar,
    this.caption,
    this.captionColor,
    this.onTap,
    this.divider = true,
    this.extra,
  });

  final String title;
  final String? subtitle;
  final String? value;
  final Color? valueColor;

  /// 0..1; null çubuğu gizler.
  final double? bar;
  final String? caption;
  final Color? captionColor;
  final VoidCallback? onTap;
  final bool divider;

  /// Stands under everything else of the row.
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final stacked = finLargeText(context);
    final titleCol = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: LifeType.body(context)),
        if (subtitle != null) Text(subtitle!, style: LifeType.caption(context)),
      ],
    );
    final valueText = value == null
        ? null
        : Text(
            value!,
            style: LifeType.numInline(
              context,
            ).copyWith(fontWeight: FontWeight.w600, color: valueColor),
          );
    final chevron = onTap == null
        ? null
        : Icon(Icons.chevron_right_rounded, size: 20, color: p.inkSecondary);
    final Widget head = stacked
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [titleCol, ?valueText],
          )
        : Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: titleCol),
              if (valueText != null) ...[
                const SizedBox(width: 12),
                Flexible(child: valueText),
              ],
            ],
          );
    return InkWell(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: LifeRow.minHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      head,
                      if (bar != null) ...[
                        const SizedBox(height: 8),
                        LifeBar(value: bar!),
                      ],
                      if (caption != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          caption!,
                          style: LifeType.caption(
                            context,
                          ).copyWith(color: captionColor),
                        ),
                      ],
                      ?extra,
                    ],
                  ),
                ),
                if (chevron != null) ...[const SizedBox(width: 8), chevron],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ayrıntı ekranı anahtar-değer satırı (büyük yazıda alt alta).
class FinKv extends StatelessWidget {
  const FinKv(this.label, this.value, {super.key, this.divider = true});
  final String label;
  final String value;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final stacked = finLargeText(context);
    final l = Text(label, style: LifeType.caption(context));
    final v = Text(
      value,
      textAlign: stacked ? TextAlign.start : TextAlign.end,
      style: LifeType.numInline(context),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: LifeRow.minHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [l, v],
                )
              : Row(
                  children: [
                    Expanded(child: l),
                    const SizedBox(width: 12),
                    Flexible(child: v),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Yükleniyor / hata / veri iskeleti.
Widget finAsync<T>(
  BuildContext context,
  AsyncValue<T> async,
  String errorText,
  Widget Function(T data) builder,
) => async.when(
  loading: () => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Center(
      child: CircularProgressIndicator(color: LifePalette.of(context).accent),
    ),
  ),
  error: (e, _) => FinNote(errorText),
  data: builder,
);

/// Ödeme (gider) tipindeki, tarihi olan tekrarlayanlar, tarihe göre.
List<SubscriptionView> finPayments(List<SubscriptionView> subs) {
  final out = [
    for (final s in subs)
      if (s.txType != 'income' && finParseDate(s.nextChargeDate) != null) s,
  ]..sort((a, b) => a.nextChargeDate!.compareTo(b.nextChargeDate!));
  return out;
}

String finKindLabel(
  String kind, {
  required String sub,
  required String bill,
  required String rent,
  required String salary,
}) => switch (kind) {
  'bill' => bill,
  'rent' => rent,
  'salary' => salary,
  _ => sub,
};

/// Hedef için tahmini bitiş ayı (bugün + ay sayısı) ya da null.
DateTime? finGoalEta(GoalView g, DateTime now) {
  final remaining = g.targetAmount - g.currentAmount;
  if (remaining <= 0 || g.monthlyContribution <= 0) return null;
  final months = (remaining / g.monthlyContribution).ceil();
  return DateTime(now.year, now.month + months);
}
