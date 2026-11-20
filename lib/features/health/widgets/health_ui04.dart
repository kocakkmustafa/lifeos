// LIFE-UI-04 — Sağlık ekranlarının ortak parçaları (yalnız okuma düzeni).
import 'package:flutter/material.dart';

import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/tokens.dart';

const EdgeInsets kHealthPadding = EdgeInsets.fromLTRB(20, 16, 20, 32);

/// 12 pt büyük harf bölüm etiketi.
class HealthSectionLabel extends StatelessWidget {
  const HealthSectionLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: LifeTokens.space5, bottom: 8),
    child: Text(
      LifeType.upperOf(context, text),
      style: LifeType.label(context),
    ),
  );
}

/// Kart içinde tek satır açıklama / boş durum.
class HealthNote extends StatelessWidget {
  const HealthNote(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => LifeCard(
    child: SizedBox(
      width: double.infinity,
      child: Text(text, style: LifeType.caption(context)),
    ),
  );
}

/// Satırları tek kartta toplar (son satırın çizgisi kapalı).
class HealthRows extends StatelessWidget {
  const HealthRows({super.key, required this.rows});
  final List<LifeRow> rows;

  @override
  Widget build(BuildContext context) => LifeCard(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(children: rows),
  );
}

/// Ekranın altı: sohbet satırı + güven metinleri.
class HealthFooter extends StatelessWidget {
  const HealthFooter({
    super.key,
    required this.chatLabel,
    this.correlation = false,
  });
  final String chatLabel;
  final bool correlation;

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: LifeTokens.space5),
        LifeChatLink(label: chatLabel),
        const SizedBox(height: 12),
        if (correlation) ...[
          Text(s.correlationNote, style: LifeType.caption(context)),
          const SizedBox(height: 8),
        ],
        Text(s.notMedical, style: LifeType.caption(context)),
      ],
    );
  }
}

/// Yükleme / hata gövdesi.
Widget healthLoading(BuildContext context) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 24),
  child: Center(
    child: CircularProgressIndicator(color: LifePalette.of(context).accent),
  ),
);
