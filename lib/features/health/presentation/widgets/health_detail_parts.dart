import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/widgets/failure_detail.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_health_detail.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// LIFE-UI-04: Sağlık ayrıntı ekranlarının ortak yapı taşları (yalnız bu
/// ekranlara aittir).

/// Kısa tarih (yerel biçim), ör. "2 Kas 2026".
String healthShortDate(BuildContext context, DateTime d) =>
    DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(d);

/// 12 pt büyük harfli bölüm etiketi.
class HealthSectionLabel extends StatelessWidget {
  final String text;
  const HealthSectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 8),
    child: Text(
      LifeType.upperOf(context, text),
      style: LifeType.label(context),
    ),
  );
}

/// Sayfa sonu güven metni (tıbbi tavsiye değildir).
class HealthNotMedical extends StatelessWidget {
  const HealthNotMedical({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Text(
      LifeStrings.of(context).notMedical,
      key: const ValueKey('health-not-medical'),
      style: LifeType.caption(context),
    ),
  );
}

/// Yan yana renk + metin etiketi: renk tek başına işaret değildir.
class HealthPill extends StatelessWidget {
  final String label;
  final Color tone;
  const HealthPill({super.key, required this.label, required this.tone});

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: p.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
        border: Border.all(color: p.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(child: Text(label, style: LifeType.caption(context))),
        ],
      ),
    );
  }
}

/// Programın: dört yönetim ekranının ortak, SALT-OKUR iskeleti.
/// Kayıt/düzeltme/silme yoktur; yalnız mevcut kayıtlar listelenir ve
/// "Sohbette sor" satırı vardır (sohbet bu türleri henüz yazmaz).
class HealthProgramScaffold extends StatelessWidget {
  final String title;
  final String currentRoute;
  final bool isLoading;
  final AppFailure? error;
  final String emptyMessage;
  final List<LifeRow> rows;
  const HealthProgramScaffold({
    super.key,
    required this.title,
    required this.currentRoute,
    required this.isLoading,
    required this.error,
    required this.emptyMessage,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    final tabs = <(String, String)>[
      (s.programTrainingTab, '/health/training/manage'),
      (s.programNutritionTab, '/health/nutrition/manage'),
      (s.programMedsTab, '/health/meds/manage'),
      (s.programRoutineTab, '/health/routines/manage'),
    ];
    return LifeScreenScaffold(
      title: title,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Wrap(
            spacing: 8,
            children: [
              for (final t in tabs)
                LifeChip(
                  label: t.$1,
                  selected: t.$2 == currentRoute,
                  onTap: t.$2 == currentRoute ? null : () => context.go(t.$2),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FailureDetailBlock(
                failure: error!,
                style: LifeType.caption(context).copyWith(color: p.danger),
              ),
            ),
          if (isLoading)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: CircularProgressIndicator(color: p.accent),
              ),
            )
          else if (rows.isEmpty)
            LifeCard(
              child: Text(
                emptyMessage,
                key: const ValueKey('program-empty'),
                style: LifeType.body(context),
              ),
            )
          else
            LifeCard(
              key: const ValueKey('program-list'),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (var i = 0; i < rows.length; i++)
                    LifeRow(
                      title: rows[i].title,
                      subtitle: rows[i].subtitle,
                      value: rows[i].value,
                      onTap: rows[i].onTap,
                      divider: i < rows.length - 1,
                    ),
                ],
              ),
            ),
          // L2-080: not said of a list whose rows open.
          if (rows.every((r) => r.onTap == null)) ...[
            const SizedBox(height: 12),
            Text(s.programReadOnlyNote, style: LifeType.caption(context)),
          ],
          const SizedBox(height: 20),
          LifeChatLink(label: s.chatAsk),
          const HealthNotMedical(),
        ],
      ),
    );
  }
}
