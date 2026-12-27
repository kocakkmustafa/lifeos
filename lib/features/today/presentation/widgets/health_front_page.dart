import 'package:flutter/material.dart';

import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// LIFE-UI-04 — Bugün > Sağlık ön ekranlarının ortak gövdesi: Gümüş Erik
/// iskele (geri düğmeli), 16 dp kenar boşluğu, içerik, tek tip "Sohbette ekle"
/// satırı ve "Bu bir tıbbi tavsiye değildir." güven metni. Ekran yalnız
/// gösterir; kayıt sohbette yazılır.
class HealthFrontPage extends StatelessWidget {
  final String title;
  final List<Widget> children;

  /// Sohbet satırı etiketi; null ise `chatAsk` ("Sohbette ekle" yalnız ekranın
  /// gerçekten okuduğu türlerde, ör. uyku).
  final String? chatLabel;

  const HealthFrontPage({
    super.key,
    required this.title,
    required this.children,
    this.chatLabel,
  });

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    return LifeScreenScaffold(
      title: title,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          for (final c in children) ...[c, const SizedBox(height: 12)],
          LifeChatLink(label: chatLabel ?? s.chatAsk),
          const SizedBox(height: 16),
          Text(
            s.notMedical,
            textAlign: TextAlign.center,
            style: LifeType.caption(context).copyWith(color: p.inkSecondary),
          ),
        ],
      ),
    );
  }
}

/// LifeRow'un taşmaz ikizi: başlık ve değer sığmazsa alt alta iner (>= %200
/// yazı ölçeğinde). En az 56 dp; altyazı ve sağ öğe ([trailing]) desteklenir.
class HealthKvRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? value;
  final Widget? trailing;
  final bool divider;

  /// Opens the record of this row; null: the row only shows.
  final VoidCallback? onTap;

  const HealthKvRow({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.trailing,
    this.divider = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final row = DecoratedBox(
      decoration: BoxDecoration(
        border: divider ? Border(bottom: BorderSide(color: p.line)) : null,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: LifeRow.minHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 4,
                children: [
                  Text(title, style: LifeType.body(context)),
                  if (value != null)
                    Text(
                      value!,
                      style: LifeType.numInline(
                        context,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                ],
              ),
              if (subtitle != null)
                Text(subtitle!, style: LifeType.caption(context)),
              if (trailing != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: trailing!,
                ),
            ],
          ),
        ),
      ),
    );
    return onTap == null
        ? row
        : MergeSemantics(
            child: Semantics(
              button: true,
              child: InkWell(onTap: onTap, child: row),
            ),
          );
  }
}
