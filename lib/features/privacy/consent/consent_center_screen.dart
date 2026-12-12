import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/features/privacy/consent/consent_center.dart';
import 'package:lifeos/features/privacy/consent/consent_copy.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';

/// `?missing=health,finance` sorgusunu YALNIZ bilinen [AiDataClass] adlarına
/// süzer; bilinmeyen ad yok sayılır (LIFE-218).
Set<AiDataClass> parseMissingClasses(String? raw) {
  if (raw == null || raw.isEmpty) return const {};
  final known = {for (final c in AiDataClass.values) c.name: c};
  return {for (final part in raw.split(',')) ?known[part.trim()]};
}

/// Rıza merkezinin ince kabuğu: başlık, geri, kaydırma. Metinler ARB'den.
class ConsentCenterScreen extends StatelessWidget {
  const ConsentCenterScreen({super.key, this.missing = const {}});

  final Set<AiDataClass> missing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return LifeScreenScaffold(
      title: l10n.consentTitle,
      showBack: true,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: ConsentCenter(
          copy: ConsentCopy.fromL10n(l10n),
          highlight: missing,
          onNotNow: () {
            if (context.canPop()) {
              context.pop();
            } else {
              // Derin bağlantıyla yığınsız açıldıysa Gizlilik ekranına.
              context.go('/settings/privacy');
            }
          },
        ),
      ),
    );
  }
}
