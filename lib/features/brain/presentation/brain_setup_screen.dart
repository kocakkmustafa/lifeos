import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/features/brain/presentation/brain_privacy_boundary.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/core/providers/identity_provider.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/domain/cell.dart'
    as brain_cell
    show LifeDomain;
import 'package:lifeos/features/brain/domain/identity_brain_seeder.dart';
import 'package:lifeos/features/brain/domain/onboarding_seeder.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

/// `/brain/setup` — "Beyin Kurulumu" (ilk açılış anketi) — LifeOS v2 beyni.
///
/// Kullanıcının sağlık profilini (hastalık / alerji / ilaç / takviye) + kimlik
/// anlatımını ("şu anki ben" / "hayalimdeki ben") + hedeflerini toplar, sonra
/// SAF [seedFromOnboarding] ile bunları beyin hücrelerine çevirip her hücreyi
/// [BrainRepository.upsertCell] + [BrainService.indexAndLink] ile beyne tohumlar
/// (AI yoksa indexAndLink güvenli no-op'tur → akış bozulmaz).
///
/// [ZReportScreen] ile aynı iskelet: [LifePageScaffold] + [LifeTopBar], tek
/// kaydırılabilir form, async durum `setState` ile; renk/tipo yalnız tokens'tan.
/// Beyin domain/data/integration mantığına DOKUNMAZ — yalnız seeder'ı + facade'i
/// (brainServiceProvider) + repo'yu kullanır.
class BrainSetupScreen extends StatelessWidget {
  const BrainSetupScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const BrainPrivacyBoundary(child: _BrainSetupBody());
}

class _BrainSetupBody extends ConsumerStatefulWidget {
  const _BrainSetupBody();

  @override
  ConsumerState<_BrainSetupBody> createState() => _BrainSetupScreenState();
}

class _BrainSetupScreenState extends ConsumerState<_BrainSetupBody>
    with BrainPrivateState {
  // Sağlık profili — 4 ayrı büyüyen etiket listesi.
  final List<String> _diseases = <String>[];
  final List<String> _allergies = <String>[];
  final List<String> _medications = <String>[];
  final List<String> _supplements = <String>[];

  // Hedefler — büyüyen liste.
  final List<String> _goals = <String>[];

  // Çok-satırlı serbest metinler.
  final TextEditingController _currentSelfCtrl = TextEditingController();
  final TextEditingController _dreamSelfCtrl = TextEditingController();

  bool _seeding = false;

  /// Tohumlama bitince kaç hücre oluştuğu (null = henüz çalıştırılmadı).
  int? _seededCount;

  @override
  void dispose() {
    _currentSelfCtrl.dispose();
    _dreamSelfCtrl.dispose();
    super.dispose();
  }

  // ── Beynimi oluştur ────────────────────────────────────────────────
  Future<void> _seed() async {
    if (_seeding || !brainIsCurrent) return;
    FocusScope.of(context).unfocus();

    // await öncesi messenger + router'ı yakala (context.mounted güvenliği).
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final l10n = AppLocalizations.of(context)!;

    final answers = OnboardingAnswers(
      diseases: List<String>.from(_diseases),
      allergies: List<String>.from(_allergies),
      medications: List<String>.from(_medications),
      supplements: List<String>.from(_supplements),
      currentSelf: _currentSelfCtrl.text.trim().isEmpty
          ? null
          : _currentSelfCtrl.text.trim(),
      dreamSelf: _dreamSelfCtrl.text.trim().isEmpty
          ? null
          : _dreamSelfCtrl.text.trim(),
      goals: List<String>.from(_goals),
    );

    // Hiç bilgi yoksa → nazikçe uyar, beyne dokunma.
    if (answers.isEmpty) {
      messenger.showSnackBar(
        stayingSnackBar(
          l10n.brainSetupNeedAtLeastOne,
          matter: Matter.brainSetup,
        ),
      );
      return;
    }
    messenger.settle(Matter.brainSetup);

    setState(() {
      _seeding = true;
      _seededCount = null;
    });

    final repo = ref.read(brainRepositoryProvider);
    final brain = ref.read(brainServiceProvider);

    var count = 0;
    try {
      final cells = seedFromOnboarding(answers, now: DateTime.now());
      // Kimlik profilini de tohumla (yaş/cinsiyet/biyometri/uyku/aktivite/hedef)
      // → beyin demografiyi bilir; daha önce HİÇ ulaşmıyordu (denetim boşluğu).
      final identityCells = seedCellsFromIdentity(
        ref.read(identityProvider),
        now: DateTime.now(),
      );
      // A health answer needs the consent; the others are kept without it.
      final all = [...cells, ...identityCells];
      final healthOk =
          !all.any((c) => c.domain == brain_cell.LifeDomain.health) ||
          await HealthValueConsent.given();
      if (!brainIsCurrent) return;
      for (final cell in all) {
        if (!healthOk && cell.domain == brain_cell.LifeDomain.health) continue;
        await repo.upsertCell(cell);
        // AI yoksa indexAndLink güvenli no-op — deterministik tohumlama bozulmaz.
        await brain.indexAndLink(cell);
        count++;
      }
    } catch (_) {
      // Beyin patlamaz: hata olsa da o ana dek yazılan hücreler kalır.
    }

    if (!brainIsCurrent) return;
    setState(() {
      _seeding = false;
      _seededCount = count;
    });

    // v2 L-027 — başarı mesajı KOŞULSUZ verilemez: şifreli beyin DB'si
    // açılamamışsa hücreler yalnız bellekte durur ve uygulama kapanınca
    // kaybolur. Kullanıcı bunu ekranda öğrenmeli.
    final degraded =
        ref.read(brainStorageModeProvider) == BrainStorageMode.inMemoryFallback;
    if (degraded) {
      messenger.showSnackBar(
        stayingSnackBar(
          l10n.brainStorageFallbackWarning,
          matter: Matter.brainSetup,
        ),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.brainSetupBuiltSnack(count))),
      );
    }

    // Kısa bir başarı anı sonrası ana sayfaya geç (uyarı okunabilsin diye
    // düşüş kipinde daha uzun beklenir).
    await Future<void>.delayed(Duration(milliseconds: degraded ? 2500 : 700));
    if (!brainIsCurrent) return;
    router.go('/today');
  }

  void _skip() {
    // Şimdilik geç — beyne hiç dokunmadan ana sayfaya dön.
    context.go('/today');
  }

  @override
  Widget build(BuildContext context) {
    final seeded = _seededCount;
    final l10n = AppLocalizations.of(context)!;
    return LifePageScaffold(
      topBar: LifeTopBar(leftLabel: l10n.brainSetupTopBar),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          Text(
            l10n.brainSetupTitle,
            style: LifeType.h1(context).copyWith(fontSize: 24),
          ),
          const SizedBox(height: 6),
          Text(l10n.brainSetupSubtitle, style: LifeType.caption(context)),
          const SizedBox(height: 4),
          // 10.3 gizlilik cümle #3 — AI tanıtımı: brainSetupSubtitle "veri
          // cihazda kalır" der, bu satır AI'nın KENDİSİNİN internete hiç
          // çıkmadan cihazda düşündüğünü netleştirir (Character.AI korkusu).
          Text(
            l10n.privacyHook3,
            style: LifeType.caption(context).copyWith(fontSize: 11.5),
          ),
          const SizedBox(height: LifeTokens.space6),

          // ── Sağlık profili ─────────────────────────────────────────
          Text(
            l10n.brainSetupHealthSection,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space2),
          Text(
            l10n.brainSetupHealthDesc,
            style: LifeType.caption(context).copyWith(fontSize: 12),
          ),
          const SizedBox(height: LifeTokens.space4),

          _TagSection(
            label: l10n.brainSetupDiseasesLabel,
            hint: l10n.brainSetupDiseasesHint,
            items: _diseases,
            onAdd: (v) => setState(() => _diseases.add(v)),
            onRemove: (i) => setState(() => _diseases.removeAt(i)),
          ),
          const SizedBox(height: LifeTokens.space4),
          _TagSection(
            label: l10n.brainSetupAllergiesLabel,
            hint: l10n.brainSetupAllergiesHint,
            items: _allergies,
            onAdd: (v) => setState(() => _allergies.add(v)),
            onRemove: (i) => setState(() => _allergies.removeAt(i)),
          ),
          const SizedBox(height: LifeTokens.space4),
          _TagSection(
            label: l10n.brainSetupMedicationsLabel,
            hint: l10n.brainSetupMedicationsHint,
            items: _medications,
            onAdd: (v) => setState(() => _medications.add(v)),
            onRemove: (i) => setState(() => _medications.removeAt(i)),
          ),
          const SizedBox(height: LifeTokens.space4),
          _TagSection(
            label: l10n.brainSetupSupplementsLabel,
            hint: l10n.brainSetupSupplementsHint,
            items: _supplements,
            onAdd: (v) => setState(() => _supplements.add(v)),
            onRemove: (i) => setState(() => _supplements.removeAt(i)),
          ),

          const SizedBox(height: LifeTokens.space6),

          // ── Şu anki ben ────────────────────────────────────────────
          Text(
            l10n.brainSetupCurrentSelfSection,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          _MultilineField(
            controller: _currentSelfCtrl,
            enabled: !_seeding,
            hint: l10n.brainSetupCurrentSelfHint,
          ),

          const SizedBox(height: LifeTokens.space6),

          // ── Hayalimdeki ben ────────────────────────────────────────
          Text(
            l10n.brainSetupDreamSelfSection,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space3),
          _MultilineField(
            controller: _dreamSelfCtrl,
            enabled: !_seeding,
            hint: l10n.brainSetupDreamSelfHint,
          ),

          const SizedBox(height: LifeTokens.space6),

          // ── Hedefler ───────────────────────────────────────────────
          Text(
            l10n.brainSetupGoalsSection,
            style: LifeType.sectionLabel(context),
          ),
          const SizedBox(height: LifeTokens.space2),
          Text(
            l10n.brainSetupGoalsDesc,
            style: LifeType.caption(context).copyWith(fontSize: 12),
          ),
          const SizedBox(height: LifeTokens.space4),
          _TagSection(
            label: l10n.brainSetupGoalsLabel,
            hint: l10n.brainSetupGoalsHint,
            items: _goals,
            onAdd: (v) => setState(() => _goals.add(v)),
            onRemove: (i) => setState(() => _goals.removeAt(i)),
          ),

          const SizedBox(height: LifeTokens.space7),

          // ── Aksiyonlar ─────────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: LifeButton.accent(
              label: _seeding
                  ? l10n.brainSetupSeeding
                  : l10n.brainSetupBuildButton,
              icon: Icons.auto_awesome,
              onPressed: _seeding ? null : _seed,
            ),
          ),
          const SizedBox(height: LifeTokens.space3),
          SizedBox(
            width: double.infinity,
            child: LifeButton.ghost(
              label: l10n.brainSetupSkipButton,
              onPressed: _seeding ? null : _skip,
            ),
          ),

          if (_seeding) ...[
            const SizedBox(height: LifeTokens.space4),
            const Center(child: CircularProgressIndicator()),
          ],
          if (seeded != null) ...[
            const SizedBox(height: LifeTokens.space4),
            AiCard(
              body: seeded > 0
                  ? l10n.brainSetupResultSuccess(seeded)
                  : l10n.brainSetupResultEmpty,
              roleTag: l10n.brainSetupResultRoleTag,
            ),
          ],

          // ── Disclaimer dipnotu ─────────────────────────────────────
          const SizedBox(height: LifeTokens.space7),
          Container(
            padding: const EdgeInsets.only(top: 16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: LifePalette.of(context).line),
              ),
            ),
            child: Text(
              l10n.brainSetupDisclaimer,
              style: LifeType.caption(context).copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Ekle" ile büyüyen etiket bölümü: başlık + (TextField + ekle butonu) +
/// kaldırılabilir chip listesi. [ZReportScreen]'in alan stiliyle aynı dil.
class _TagSection extends StatefulWidget {
  const _TagSection({
    required this.label,
    required this.hint,
    required this.items,
    required this.onAdd,
    required this.onRemove,
  });

  final String label;
  final String hint;
  final List<String> items;
  final ValueChanged<String> onAdd;
  final ValueChanged<int> onRemove;

  @override
  State<_TagSection> createState() => _TagSectionState();
}

class _TagSectionState extends State<_TagSection> {
  final TextEditingController _ctrl = TextEditingController();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _ctrl.text.trim();
    if (value.isEmpty) return;
    widget.onAdd(value);
    _ctrl.clear();
    // Klavyeyi açık tut → arka arkaya ekleme akıcı kalır.
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: LifeType.body(context).copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: LifePalette.of(context).inkSecondary,
          ),
        ),
        const SizedBox(height: LifeTokens.space2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: TextField(
                controller: _ctrl,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                style: LifeType.body(context).copyWith(fontSize: 15),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  hintStyle: LifeType.body(context).copyWith(
                    fontSize: 15,
                    color: LifePalette.of(context).inkTertiary,
                  ),
                  filled: true,
                  fillColor: LifePalette.of(context).bgInset,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
                    borderSide: BorderSide(color: LifePalette.of(context).line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
                    borderSide: BorderSide(color: LifePalette.of(context).line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
                    borderSide: BorderSide(
                      color: LifePalette.of(context).accent,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: LifeTokens.space2),
            LifeButton(
              label: AppLocalizations.of(context)!.brainSetupAddButton,
              icon: Icons.add,
              onPressed: _submit,
            ),
          ],
        ),
        if (widget.items.isNotEmpty) ...[
          const SizedBox(height: LifeTokens.space3),
          Wrap(
            spacing: LifeTokens.space2,
            runSpacing: LifeTokens.space2,
            children: [
              for (var i = 0; i < widget.items.length; i++)
                _RemovableChip(
                  label: widget.items[i],
                  onRemove: () => widget.onRemove(i),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Kaldırılabilir etiket — [ChipAtom] diline yakın, sağında küçük "×".
class _RemovableChip extends StatelessWidget {
  const _RemovableChip({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LifePalette.of(context).bgPrimary,
      borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
      child: InkWell(
        onTap: onRemove,
        borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
          decoration: BoxDecoration(
            border: Border.all(color: LifePalette.of(context).line),
            borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  style: LifeType.body(context).copyWith(
                    fontSize: 13,
                    color: LifePalette.of(context).inkSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.close,
                size: 14,
                color: LifePalette.of(context).inkTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Çok-satırlı serbest metin alanı — bgInset, hairline ([ZReportScreen] dili).
class _MultilineField extends StatelessWidget {
  const _MultilineField({
    required this.controller,
    required this.enabled,
    required this.hint,
  });

  final TextEditingController controller;
  final bool enabled;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      minLines: 3,
      maxLines: 6,
      keyboardType: TextInputType.multiline,
      style: LifeType.body(context).copyWith(fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: LifeType.body(
          context,
        ).copyWith(fontSize: 15, color: LifePalette.of(context).inkTertiary),
        filled: true,
        fillColor: LifePalette.of(context).bgInset,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          borderSide: BorderSide(color: LifePalette.of(context).line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          borderSide: BorderSide(color: LifePalette.of(context).line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          borderSide: BorderSide(color: LifePalette.of(context).accent),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
          borderSide: BorderSide(color: LifePalette.of(context).line),
        ),
      ),
    );
  }
}
