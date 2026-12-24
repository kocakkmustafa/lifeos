import 'package:flutter/material.dart';

import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// LIFE-UI-05 Varlık-2/3/4 ortak yapı taşları (kategori + izleyici ekranları).

/// 12 pt büyük harfli bölüm etiketi.
class VarlikBLabel extends StatelessWidget {
  final String text;
  const VarlikBLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 8),
    child: Text(
      LifeType.upperOf(context, text),
      style: LifeType.label(context),
    ),
  );
}

/// En az 56 dp, 2x yazıda taşmaz (başlık Expanded, değer Flexible).
class VarlikBRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool divider;
  const VarlikBRow({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.onTap,
    this.divider = true,
  });

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final end =
        trailing ??
        (value != null
            ? Text(
                value!,
                textAlign: TextAlign.end,
                style: LifeType.numInline(
                  context,
                ).copyWith(fontWeight: FontWeight.w600),
              )
            : (onTap != null
                  ? Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: p.inkSecondary,
                    )
                  : null));
    return InkWell(
      onTap: onTap,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: LifeRow.minHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: LifeType.body(context)),
                      if (subtitle != null)
                        Text(subtitle!, style: LifeType.caption(context)),
                    ],
                  ),
                ),
                if (end != null) ...[
                  const SizedBox(width: 12),
                  Flexible(
                    flex: 2,
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: end,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Düz bilgi/boş durum kartı.
class VarlikBNote extends StatelessWidget {
  final String text;
  const VarlikBNote(this.text, {super.key});

  @override
  Widget build(BuildContext context) =>
      LifeCard(child: Text(text, style: LifeType.body(context)));
}

/// Sayı biçimi: tam sayıda binlik ayracı, değilse en çok 2 ondalık.
String varlikBNumber(num v) {
  if (v == v.roundToDouble()) return lifeGrouped(v.toInt());
  return lifeDecimal(v, twoDigits: true);
}
