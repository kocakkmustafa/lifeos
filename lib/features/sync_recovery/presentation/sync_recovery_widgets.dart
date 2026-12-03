import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Kullanıcının yapıştırdığı ya da yazdığı kodun boşluklarını temizler
/// (gösterimdeki gruplama boşlukları girişte atılır). Tire, büyük/küçük harf ve
/// benzer simge ayrımı servisin ayrıştırıcısına bırakılır.
String normalizeRecoveryCode(String raw) => raw.replaceAll(RegExp(r'\s+'), '');

/// Gösterim: servisin verdiği İnsan Kodu (`RK1-XXXX-XXXX-…`, 4'lü gruplar)
/// tireler boşluğa çevrilerek satır kırılabilir yazılır; ayrıştırma (büyük/küçük
/// harf, tire, boşluk, O/I/L) servisin işidir. Tiresiz bir dizgi gelirse 4'lü
/// gruplanır.
String groupRecoveryCode(String code) {
  final trimmed = code.trim();
  if (trimmed.contains('-')) {
    return trimmed.split(RegExp(r'[\s-]+')).join(' ');
  }
  final plain = normalizeRecoveryCode(trimmed);
  final out = StringBuffer();
  for (var i = 0; i < plain.length; i += 4) {
    if (i > 0) out.write(' ');
    out.write(plain.substring(i, (i + 4).clamp(0, plain.length)));
  }
  return out.toString();
}

/// Kurtarma kodunun ekranda gösterildiği kutu. Metin seçilebilir ve ekran
/// okuyucuya gruplanmış hâliyle okunur.
class RecoveryCodeBox extends StatelessWidget {
  const RecoveryCodeBox({
    super.key,
    required this.code,
    required this.semanticsLabel,
    this.group = true,
  });

  final String code;
  final String semanticsLabel;

  /// Uzun kurtarma kodu gruplanır; kısa eşleme kodu olduğu gibi gösterilir.
  final bool group;

  @override
  Widget build(BuildContext context) {
    final grouped = group ? groupRecoveryCode(code) : code;
    return LifeCard(
      padding: const EdgeInsets.all(16),
      child: Semantics(
        label: semanticsLabel,
        value: grouped,
        readOnly: true,
        child: ExcludeSemantics(
          child: SelectableText(
            grouped,
            key: const Key('syncRecoveryCodeText'),
            style: LifeType.body(context).copyWith(
              fontFamily: 'monospace',
              height: 1.6,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}

/// Kod giriş alanı: otomatik düzeltme ve öneri kapalı, çok satırlı yapıştırma.
class RecoveryCodeField extends StatelessWidget {
  const RecoveryCodeField({
    super.key,
    required this.controller,
    required this.label,
    this.onChanged,
    this.errorText,
    this.enabled = true,
    this.minLines = 2,
    this.textCapitalization = TextCapitalization.characters,
  });

  final TextEditingController controller;
  final String label;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final bool enabled;
  final int minLines;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      onChanged: onChanged,
      minLines: minLines,
      maxLines: minLines + 2,
      autocorrect: false,
      enableSuggestions: false,
      textCapitalization: textCapitalization,
      keyboardType: TextInputType.visiblePassword,
      inputFormatters: [LengthLimitingTextInputFormatter(400)],
      style: LifeType.body(
        context,
      ).copyWith(fontFamily: 'monospace', letterSpacing: 0.5),
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        errorMaxLines: 4,
        border: const OutlineInputBorder(),
      ),
    );
  }
}

enum RecoveryNoticeTone { info, success, warning, danger }

/// Sonuç ve uyarı satırı. Renge ek olarak simge taşır (renk tek ipucu olmaz) ve
/// değişince ekran okuyucuya duyurulur.
class RecoveryNotice extends StatelessWidget {
  const RecoveryNotice({
    super.key,
    required this.text,
    this.tone = RecoveryNoticeTone.info,
    this.live = false,
  });

  final String text;
  final RecoveryNoticeTone tone;
  final bool live;

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final (IconData icon, Color color) = switch (tone) {
      RecoveryNoticeTone.info => (Icons.info_outline, p.inkSecondary),
      RecoveryNoticeTone.success => (Icons.check_circle_outline, p.success),
      RecoveryNoticeTone.warning => (Icons.warning_amber_rounded, p.warning),
      RecoveryNoticeTone.danger => (Icons.error_outline, p.danger),
    };
    return Semantics(
      liveRegion: live,
      container: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: Icon(icon, size: 20, color: color)),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: LifeType.body(context))),
        ],
      ),
    );
  }
}

/// Uyarı kartı (kayıp sonucu gibi atlanmaması gereken metin).
class RecoveryWarningCard extends StatelessWidget {
  const RecoveryWarningCard({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return LifeCard(
      padding: const EdgeInsets.all(16),
      child: RecoveryNotice(text: text, tone: RecoveryNoticeTone.warning),
    );
  }
}
