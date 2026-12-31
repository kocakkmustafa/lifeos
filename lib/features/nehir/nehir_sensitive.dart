// The Day River shows sensitive records only when the person turned that on.
// Off by default, kept per account. What counts as sensitive follows the
// record search: whatever is not plainly outside health, finance and
// relationships counts as inside them, so only study routines are shown while
// the choice is off.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/features/finance/domain/providers/finance_owner_providers.dart'
    show financeOwnerEpochProvider;
import 'package:lifeos/features/nehir/nehir_model.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

bool nehirRutinHassasDegil(Routine r) => r.moduleType == 'education';

/// Under the prefix of the other sensitive-area answers, so that erasing a
/// guest removes it with them.
String nehirHassasAnahtari(String scope) => 'memory.sensitive.river.$scope';

final _nehirAyarlarProvider = FutureProvider<SharedPreferences>(
  (_) => SharedPreferences.getInstance(),
  retry: (_, _) => null,
);

/// False while nothing is read yet, on a read failure and for another account
/// that has not turned it on.
class NehirHassasTercihi extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(financeOwnerEpochProvider);
    final prefs = ref.watch(_nehirAyarlarProvider).value;
    return prefs?.getBool(nehirHassasAnahtari(ScopeService.currentScope())) ??
        false;
  }

  Future<void> sec(bool acik) async {
    final scope = ScopeService.currentScope();
    final prefs = await SharedPreferences.getInstance();
    if (!await prefs.setBool(nehirHassasAnahtari(scope), acik)) return;
    if (ref.mounted) ref.invalidateSelf();
  }
}

final nehirHassasProvider = NotifierProvider<NehirHassasTercihi, bool>(
  NehirHassasTercihi.new,
);

extension NehirHassasSuzgeci on NehirIndeks {
  /// What is left without sensitive records. Titles and every count derived
  /// from the index follow from this.
  NehirIndeks hassassiz() {
    final kalan = rutinler.where(nehirRutinHassasDegil).toList();
    final kimlikler = {for (final r in kalan) r.id};
    Map<String, Set<String>> suz(Map<String, Set<String>> m) => {
      for (final e in m.entries) e.key: e.value.intersection(kimlikler),
    };
    return NehirIndeks(
      rutinler: kalan,
      tamamlanan: suz(tamamlanan),
      atlanan: suz(atlanan),
    );
  }
}

/// The choice itself, on the river.
class NehirHassasDugmesi extends ConsumerWidget {
  const NehirHassasDugmesi({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    return Material(
      type: MaterialType.transparency,
      child: SwitchListTile.adaptive(
        key: const ValueKey('nehir-hassas'),
        contentPadding: EdgeInsets.zero,
        title: Text(l.nehirSensitiveShow, style: LifeType.body(context)),
        subtitle: Text(
          l.nehirSensitiveShowSub,
          style: LifeType.caption(context),
        ),
        value: ref.watch(nehirHassasProvider),
        onChanged: (v) => ref.read(nehirHassasProvider.notifier).sec(v),
      ),
    );
  }
}
