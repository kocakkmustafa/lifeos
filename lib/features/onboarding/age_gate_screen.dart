import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/services/erase_offer.dart';
import 'package:lifeos/features/settings/account_deletion_dialog.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// LIFE-036 · `/age-gate` — 18+ erişim kapısı.
///
/// Tarafsız soru (eşik metinde ima edilmez): doğum yılı + ayı, ön seçili değer
/// yok. Yalnız SONUÇ saklanır (`adult` | `under18`); yıl/ay saklanmaz.
/// `under18` → aynı rotada kilit görünümü (veri silinmez; dışa aktarma ve
/// hesap silme açık, başka hiçbir yol açılmaz).
class AgeGateScreen extends StatefulWidget {
  const AgeGateScreen({
    super.key,
    this.now = DateTime.now,
    this.openSignInForAccountDeletion,
  });

  /// Test edilebilir saat kaynağı.
  final DateTime Function() now;

  /// Test seam of the account deletion's fresh sign-in (see SettingsScreen).
  @visibleForTesting
  final Future<bool> Function(BuildContext context)?
  openSignInForAccountDeletion;

  /// Eşik: tamamlanmış 216 ay (18 yıl).
  static const adultMonths = 216;

  /// Saf hesap: (şimdiYıl*12+şimdiAy) − (doğumYılı*12+doğumAyı) ≥ 216.
  static String outcomeFor({
    required DateTime now,
    required int birthYear,
    required int birthMonth,
  }) {
    final diff = (now.year * 12 + now.month) - (birthYear * 12 + birthMonth);
    return diff >= adultMonths ? 'adult' : 'under18';
  }

  @override
  State<AgeGateScreen> createState() => _AgeGateScreenState();
}

class _AgeGateScreenState extends State<AgeGateScreen> {
  int? _year;
  int? _month;
  bool _saving = false;

  Future<void> _continue() async {
    final y = _year;
    final m = _month;
    if (y == null || m == null || _saving) return;
    setState(() => _saving = true);
    final outcome = AgeGateScreen.outcomeFor(
      now: widget.now(),
      birthYear: y,
      birthMonth: m,
    );
    await HiveService.writeAgeDeclaration(outcome);
    if (!mounted) return;
    setState(() => _saving = false);
    if (outcome == 'adult') context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (HiveService.readAgeDeclaration() == 'under18') {
      return _lockedView(context, l10n);
    }
    final nowYear = widget.now().year;
    final locale = Localizations.localeOf(context).toString();
    final years = [for (var y = nowYear; y >= nowYear - 110; y--) y];
    String monthName(int m) {
      try {
        return DateFormat.MMMM(locale).format(DateTime(2000, m));
      } catch (_) {
        return DateFormat.MMMM('en').format(DateTime(2000, m));
      }
    }

    return LifeScreenScaffold(
      title: l10n.ageGateTitle,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(l10n.ageGateIntro, style: LifeType.body(context)),
          const SizedBox(height: LifeTokens.space4),
          DropdownButtonFormField<int>(
            key: const Key('ageGateYear'),
            initialValue: _year,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.ageGateYearLabel),
            items: [
              for (final y in years)
                DropdownMenuItem(value: y, child: Text('$y')),
            ],
            onChanged: (v) => setState(() => _year = v),
          ),
          const SizedBox(height: LifeTokens.space4),
          DropdownButtonFormField<int>(
            key: const Key('ageGateMonth'),
            initialValue: _month,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.ageGateMonthLabel),
            items: [
              for (var m = 1; m <= 12; m++)
                DropdownMenuItem(value: m, child: Text(monthName(m))),
            ],
            onChanged: (v) => setState(() => _month = v),
          ),
          const SizedBox(height: LifeTokens.space4),
          LifeButton(
            key: const Key('ageGateContinue'),
            label: l10n.ageGateContinue,
            onPressed: (_year == null || _month == null || _saving)
                ? null
                : _continue,
          ),
        ],
      ),
    );
  }

  Widget _lockedView(BuildContext context, AppLocalizations l10n) {
    return LifeScreenScaffold(
      title: l10n.ageGateLockedTitle,
      child: ListView(
        key: const Key('ageGateLocked'),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(l10n.ageGateLockedBody, style: LifeType.body(context)),
          const SizedBox(height: LifeTokens.space4),
          LifeButton(
            key: const Key('ageGateExport'),
            label: l10n.ageGateExportData,
            onPressed: () => context.push('/settings/export-all'),
          ),
          const SizedBox(height: LifeTokens.space4),
          // Deletion runs here, on the lock screen itself: no route behind
          // the lock is opened for it (the router allows only this screen
          // and the export).
          // A person without an account has no account to delete: the lock
          // offers to erase the records on this phone instead. While it is
          // not known who is signed in, it offers neither (L2-225).
          Consumer(
            builder: (context, ref, _) =>
                switch (ref.watch(eraseOfferProvider)) {
                  EraseOffer.unknown => const SizedBox.shrink(),
                  EraseOffer.guest => LifeButton(
                    key: const Key('ageGateEraseGuestData'),
                    label: l10n.ageGateEraseGuestData,
                    style: LifeButtonStyle.ghost,
                    onPressed: () => showGuestDataErasure(context, ref),
                  ),
                  EraseOffer.account => LifeButton(
                    key: const Key('ageGateDeleteAccount'),
                    label: l10n.settingsRowDeleteAccountTitle,
                    style: LifeButtonStyle.ghost,
                    onPressed: () => showAccountDeletion(
                      context,
                      ref,
                      openSignIn: widget.openSignInForAccountDeletion,
                    ),
                  ),
                },
          ),
        ],
      ),
    );
  }
}
