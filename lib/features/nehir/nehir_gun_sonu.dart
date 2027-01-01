// LIFE-UX-05a — Gün sonu bölümü: Ruh hâli (mevcut rota), günlük (mevcut
// `journalProvider.addEntry` yolu), "Daha fazla" (mevcut rotalar).
// Günlük `DateTime.now()` ile yazar → YALNIZ seçili gün = bugünken yazılır;
// diğer günlerde o günün günlüğü salt-okunur gösterilir (yanlış güne yazma yok).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
import 'package:lifeos/features/nehir/nehir_b_strings.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/features/nehir/nehir_c_strings.dart';
import 'package:lifeos/features/nehir/nehir_sensitive.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

class NehirGunSonu extends ConsumerStatefulWidget {
  const NehirGunSonu({super.key, required this.gun, required this.bugunMu});
  final DateTime gun;
  final bool bugunMu;

  @override
  ConsumerState<NehirGunSonu> createState() => _NehirGunSonuState();
}

class _NehirGunSonuState extends ConsumerState<NehirGunSonu> {
  final _ctrl = TextEditingController();
  final _odak = FocusNode();
  final _alanAnahtari = GlobalKey();
  bool _yaziyor = false;

  /// Yarım metne ne zaman başlandı (boş kutuda null): kayıt o günündür.
  DateTime? _basladi;

  /// Metin önceki bir gün başladıysa o an; yoksa null.
  DateTime? _eskiGun(DateTime bugun) {
    final b = _basladi;
    return b != null && AppDay.dayOf(b).isBefore(bugun) ? b : null;
  }

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(() {
      _basladi = _ctrl.text.trim().isEmpty
          ? null
          : _basladi ?? ref.read(dayClockProvider)();
    });
    // Odaklanınca alan Anlat/Sor çubuğunun altında kalmasın: görünür alana kaydır.
    _odak.addListener(() {
      if (!_odak.hasFocus) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _alanAnahtari.currentContext;
        if (ctx != null && ctx.mounted) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 200),
            alignment: .3,
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _odak.dispose();
    super.dispose();
  }

  Future<void> _kaydet() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _yaziyor || !widget.bugunMu) return;
    final bugun = ref.read(appDayProvider.notifier).check();
    final an = _eskiGun(bugun) ?? ref.read(dayClockProvider)();
    final c = NehirC.of(context);
    final l10n = AppLocalizations.of(context)!;
    final danger = LifePalette.of(context).danger;
    final messenger = ScaffoldMessenger.of(context);
    final ilk = text.split('\n').first.trim();
    setState(() => _yaziyor = true);
    final bool saved;
    try {
      saved = await ref
          .read(journalProvider.notifier)
          .addEntry(
            JournalEntry.create(
              date: an,
              title: ilk.isEmpty ? l10n.todayJournalDefaultTitle : ilk,
              content: text,
            ),
          );
    } finally {
      if (mounted) setState(() => _yaziyor = false);
    }
    if (!mounted) return;
    if (!saved) {
      // Metin TEK NÜSHA: kutuda kalır.
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.lifeJournalSaveFailed),
          backgroundColor: danger,
        ),
      );
      return;
    }
    _ctrl.clear();
    messenger.showSnackBar(SnackBar(content: Text(c.journalSaved)));
  }

  Widget _satir(
    BuildContext context, {
    required Key key,
    required String etiket,
    required VoidCallback onTap,
    IconData? simge,
  }) {
    final p = LifePalette.of(context);
    return Semantics(
      button: true,
      label: etiket,
      onTap: onTap,
      child: ExcludeSemantics(
        child: InkWell(
          key: key,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                if (simge != null) ...[
                  Icon(simge, size: 18, color: p.accent),
                  const SizedBox(width: LifeTokens.space2),
                ],
                Expanded(child: Text(etiket, style: LifeType.body(context))),
                Icon(Icons.chevron_right, color: p.inkSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = NehirC.of(context);
    final p = LifePalette.of(context);
    final ai = watchAiAvailable(ref);
    final l10n = AppLocalizations.of(context)!;
    final eskiGun = _eskiGun(ref.watch(appDayProvider));
    final girisler = widget.bugunMu
        ? const <JournalEntry>[]
        : [
            for (final e in ref.watch(journalProvider).entries)
              if (DateUtils.isSameDay(e.date, widget.gun)) e,
          ];
    return Column(
      key: const ValueKey('nehir-gun-sonu'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _satir(
          context,
          key: const ValueKey('nehir-ruh-hali'),
          etiket: c.mood,
          simge: Icons.mood_outlined,
          onTap: () => context.push('/today/mood'),
        ),
        if (widget.bugunMu) ...[
          SizedBox(key: _alanAnahtari, height: 1),
          TextField(
            key: const ValueKey('nehir-gunluk-girdi'),
            controller: _ctrl,
            focusNode: _odak,
            scrollPadding: const EdgeInsets.only(bottom: 160),
            minLines: 2,
            maxLines: null,
            decoration: InputDecoration(
              hintText: c.journalHint,
              border: const OutlineInputBorder(),
            ),
          ),
          if (eskiGun != null)
            Text(
              NehirB.of(
                context,
              ).willBeSavedOn(NehirStrings.of(context).dateTitle(eskiGun)),
              key: const ValueKey('nehir-gunluk-gun'),
              style: LifeType.caption(context).copyWith(color: p.warning),
            ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              key: const ValueKey('nehir-gunluk-kaydet'),
              onPressed: _yaziyor ? null : _kaydet,
              child: Text(c.journalSave),
            ),
          ),
        ] else if (!ref.watch(nehirHassasProvider))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: LifeTokens.space2),
            child: Text(
              l10n.nehirSensitiveJournalHidden,
              key: const ValueKey('nehir-gunluk-gizli'),
              style: LifeType.caption(context).copyWith(color: p.inkSecondary),
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: LifeTokens.space2),
            child: Text(
              c.journalReadOnly,
              key: const ValueKey('nehir-gunluk-salt-okunur'),
              style: LifeType.caption(context).copyWith(color: p.inkSecondary),
            ),
          ),
          if (girisler.isEmpty)
            Text(c.journalNone, style: LifeType.body(context))
          else
            for (final e in girisler)
              Padding(
                padding: const EdgeInsets.only(bottom: LifeTokens.space2),
                child: Text(
                  e.content,
                  key: ValueKey('nehir-gunluk-${e.id}'),
                  style: LifeType.body(context),
                ),
              ),
        ],
        Padding(
          padding: const EdgeInsets.only(top: LifeTokens.space2),
          child: Text(c.more, style: LifeType.sectionLabel(context)),
        ),
        _satir(
          context,
          key: const ValueKey('nehir-arsiv'),
          etiket: c.archive,
          onTap: () => context.push('/settings/archive-center'),
        ),
        _satir(
          context,
          key: const ValueKey('nehir-programlar'),
          etiket: c.programs,
          onTap: () => context.push('/programs'),
        ),
        if (ai) ...[
          _satir(
            context,
            key: const ValueKey('nehir-ai-gunluk'),
            etiket: c.aiJournal,
            simge: Icons.auto_awesome,
            onTap: () => context.push('/ai-journal'),
          ),
          _satir(
            context,
            key: const ValueKey('nehir-z-raporu'),
            etiket: c.zReport,
            onTap: () => context.push('/brain/z-report'),
          ),
        ],
      ],
    );
  }
}
