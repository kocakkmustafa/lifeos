import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_ben_b.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Avatar initials: first letters of up to two words, upper-cased with the
/// locale's rule (i -> İ for tr/az only; see [LifeType.upper]).
@visibleForTesting
String profileInitials(String name, Locale? locale) => LifeType.upper(
  name.trim().split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join(),
  locale,
);

/// Comprehensive user profile screen for personalization.
class UserProfileScreen extends ConsumerStatefulWidget {
  const UserProfileScreen({super.key});

  @override
  ConsumerState<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends ConsumerState<UserProfileScreen> {
  // Personal info — MOCK YOK: alanlar boş başlar, kayıtlı profil varsa
  // initState'te doldurulur (DEFTER L-023: ekran "Kullanici /
  // user@lifeos.app / Erkek / 175 / 75 / A+" ile açılıyordu; kullanıcının
  // girmediği SAĞLIK verisi görünüyordu).
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  DateTime? _birthDate;
  String? _gender;
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  String? _bloodType;
  final Set<String> _chronicDiseases = {};
  final _allergiesController = TextEditingController();

  // Goals
  // Kanonik depodan doldurulur (initState) — sabit varsayılan YAZILMAZ.
  final _waterGoalController = TextEditingController();

  bool _saving = false;

  static const _bloodTypes = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

  /// KARARLI anahtarlar — depoya bunlar yazılır, ekranda `_chronicLabel()`
  /// ile çevrilir. Eskiden burada sabit Türkçe metinler vardı ve Hive'a AYNEN
  /// yazılıyordu: 10 dilde Türkçe görünüyor, üstelik diakritikleri de bozuktu
  /// ('Astim'/'Diger'), yani Türkçede bile yanlıştı. L4'ün "DB'de lokalize
  /// metin YOK" dersinin ihlaliydi.
  static const _chronicOptions = [
    'diabetes',
    'hypertension',
    'asthma',
    'heart',
    'thyroid',
    'other',
  ];

  /// Eski (Türkçe metin) kayıtları kararlı anahtara çevirir.
  /// TANIMAYAN değeri AYNEN korur — eşleşmeyeni atmak, kullanıcının girdiği
  /// sağlık verisini sessizce silmek olurdu.
  static String _normalizeChronicKey(String stored) {
    switch (stored.trim().toLowerCase()) {
      case 'diyabet':
        return 'diabetes';
      case 'hipertansiyon':
        return 'hypertension';
      case 'astim':
      case 'astım':
        return 'asthma';
      case 'kalp':
        return 'heart';
      case 'tiroid':
        return 'thyroid';
      case 'diger':
      case 'diğer':
        return 'other';
      default:
        return stored;
    }
  }

  String _chronicLabel(AppLocalizations l10n, String key) {
    switch (key) {
      case 'diabetes':
        return l10n.profileChronicDiabetes;
      case 'hypertension':
        return l10n.profileChronicHypertension;
      case 'asthma':
        return l10n.profileChronicAsthma;
      case 'heart':
        return l10n.profileChronicHeart;
      case 'thyroid':
        return l10n.profileChronicThyroid;
      case 'other':
        return l10n.profileChronicOther;
      default:
        // Tanınmayan (ör. eski sürümden gelen serbest) değer: ham göster,
        // uydurma bir etiket üretme.
        return key;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadSavedProfile();
    // Su hedefi profil kaydında DEĞİL, kendi kanonik yerinde yaşıyor
    // (Hive `app_meta.hydrationGoalMl`); Today hidrasyon kartı da oradan okur.
    _waterGoalController.text = HiveService.readHydrationGoalMl().toString();
  }

  /// Kayıtlı profili forma doldurur. Kayıt yoksa alanlar BOŞ kalır —
  /// uydurma varsayılan yazılmaz (DEFTER L-023).
  void _loadSavedProfile() {
    final p = HiveService.readUserProfile();
    if (p == null) return;
    _nameController.text = (p['name'] as String?) ?? '';
    _emailController.text = (p['email'] as String?) ?? '';
    _gender = p['gender'] as String?;
    final birth = p['birthDate'] as String?;
    if (birth != null) _birthDate = DateTime.tryParse(birth);
    _showHealth();
  }

  /// The health fields as they are saved.
  void _showHealth() {
    final p = HiveService.readUserProfile() ?? const <String, dynamic>{};
    _heightController.text = (p['heightCm']?.toString()) ?? '';
    _weightController.text = (p['weightKg']?.toString()) ?? '';
    _bloodType = p['bloodType'] as String?;
    _chronicDiseases.clear();
    final chronic = p['chronicDiseases'];
    if (chronic is List) {
      // Eski Türkçe-metin kayıtları kararlı anahtara göç ettirilir; aksi hâlde
      // kayıtlı hastalıklar hiçbir çiple eşleşmez, ekran BOŞ görünür ve ilk
      // kaydetmede kullanıcının sağlık verisi silinirdi.
      _chronicDiseases.addAll(
        chronic.map((e) => _normalizeChronicKey(e.toString())),
      );
    }
    _allergiesController.text = (p['allergies'] as String?) ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _allergiesController.dispose();
    _waterGoalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final s = LifeStrings.of(context);
    final p = LifePalette.of(context);
    return LifeScreenScaffold(
      title: l10n.settingsProfileAppBarTitle,
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          // Özet: baş harf diski + ad + e-posta (yalnız kullanıcının girdiği).
          Semantics(
            container: true,
            label: s.bProfileSummaryLabel,
            child: Center(
              child: Column(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p.accent,
                    ),
                    // Ad yoksa uydurma harf basılmaz; nötr simge.
                    child: _nameController.text.trim().isEmpty
                        ? Icon(
                            Icons.person_outline_rounded,
                            size: 36,
                            color: p.onAccent,
                          )
                        : Text(
                            profileInitials(
                              _nameController.text,
                              Localizations.maybeLocaleOf(context),
                            ),
                            style: LifeType.h1(
                              context,
                            ).copyWith(color: p.onAccent),
                          ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _nameController.text,
                    style: LifeType.h2(context),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    _emailController.text,
                    style: LifeType.caption(context),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ── Personal Info ──
          _sectionTitle(l10n.settingsProfileSectionPersonal),
          const SizedBox(height: 8),
          LifeCard(
            child: Column(
              children: [
                _textField(l10n.settingsProfileFieldFullName, _nameController),
                const SizedBox(height: 12),
                _textField(
                  l10n.settingsProfileFieldEmail,
                  _emailController,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),

                // Birth date
                _tapField(
                  l10n.settingsProfileFieldBirthDate,
                  _birthDate != null
                      ? '${_birthDate!.day.toString().padLeft(2, '0')}/${_birthDate!.month.toString().padLeft(2, '0')}/${_birthDate!.year}'
                      : l10n.profileFieldSelectPlaceholder,
                  isPlaceholder: _birthDate == null,
                  Icons.calendar_today_rounded,
                  () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _birthDate ?? DateTime(1990, 1, 1),
                      firstDate: DateTime(1940),
                      lastDate: DateTime.now(),
                      builder: (ctx, child) => Theme(
                        data: Theme.of(ctx).copyWith(
                          colorScheme: Theme.of(ctx).colorScheme.copyWith(
                            primary: p.accent,
                            onPrimary: p.onAccent,
                            surface: p.bgPrimary,
                            onSurface: p.inkPrimary,
                          ),
                          dialogTheme: DialogThemeData(
                            backgroundColor: p.bgPrimary,
                          ),
                        ),
                        child: child!,
                      ),
                    );
                    if (date != null) setState(() => _birthDate = date);
                  },
                ),
                const SizedBox(height: 12),

                // Gender
                _segmentField(
                  l10n.settingsProfileFieldGender,
                  [
                    l10n.settingsProfileGenderMale,
                    l10n.settingsProfileGenderFemale,
                    l10n.settingsProfileGenderOther,
                  ],
                  _gender,
                  (v) => setState(() => _gender = v),
                ),
                const SizedBox(height: 12),

                // Height / Weight
                Row(
                  children: [
                    Expanded(
                      child: _textField(
                        l10n.settingsProfileFieldHeight,
                        _heightController,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _textField(
                        l10n.settingsProfileFieldWeight,
                        _weightController,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Blood type
                _dropdownField(
                  l10n.settingsProfileFieldBloodType,
                  _bloodType,
                  _bloodTypes,
                  (v) => setState(() => _bloodType = v ?? _bloodType),
                ),
                const SizedBox(height: 16),

                // Chronic diseases
                _chipSelectField(
                  l10n.settingsProfileFieldChronicDiseases,
                  _chronicOptions,
                  _chronicDiseases,
                  (k) => _chronicLabel(l10n, k),
                ),
                const SizedBox(height: 12),

                // Allergies
                _textField(
                  l10n.settingsProfileFieldAllergies,
                  _allergiesController,
                  hint: l10n.settingsProfileAllergiesHint,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // ── Goals ──
          // Yalnız SU hedefi: kanonik deposu ve tek-yazar API'si
          // (`setHydrationGoalMl`) gerçekten var, Today hidrasyon kartı okuyor.
          // Diğer hedeflerin okuyucusu yok; ölü alan eklenmez (DEFTER L-093).
          // Tercihler (Dil + Tema) bilinçli olarak yok (denetim 2026-08-13).
          _sectionTitle(l10n.settingsProfileSectionGoals),
          const SizedBox(height: 8),
          LifeCard(
            child: _goalRow(
              Icons.water_drop_rounded,
              l10n.settingsProfileGoalDailyWater,
              _waterGoalController,
              'ml',
            ),
          ),
          const SizedBox(height: 24),

          // Save button (>= 56 dp)
          Semantics(
            button: true,
            enabled: !_saving,
            label: _saving ? s.bSaving : l10n.settingsProfileUpdateButton,
            excludeSemantics: true,
            onTap: _saving ? null : _handleSave,
            child: Material(
              color: p.accent,
              borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
              child: InkWell(
                borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                onTap: _saving ? null : _handleSave,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Center(
                    child: _saving
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: p.onAccent,
                            ),
                          )
                        : Text(
                            l10n.settingsProfileUpdateButton,
                            style: LifeType.body(context).copyWith(
                              color: p.onAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ──

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        LifeType.upperOf(context, text),
        style: LifeType.label(context),
      ),
    );
  }

  Widget _fieldLabel(String label) =>
      Text(label, style: LifeType.caption(context));

  OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: c, width: w),
  );

  Widget _textField(
    String label,
    TextEditingController controller, {
    TextInputType? keyboardType,
    String? hint,
  }) {
    final p = LifePalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: LifeType.body(context),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: LifeType.caption(context),
            filled: true,
            fillColor: p.bgElevated,
            constraints: const BoxConstraints(minHeight: kLifeTouchTarget),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: _border(p.line),
            enabledBorder: _border(p.line),
            focusedBorder: _border(p.accent, 1.5),
          ),
        ),
      ],
    );
  }

  /// [isPlaceholder] = alan henüz doldurulmadı → ikincil renk.
  Widget _tapField(
    String label,
    String value,
    IconData icon,
    VoidCallback onTap, {
    bool isPlaceholder = false,
  }) {
    final p = LifePalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        const SizedBox(height: 6),
        Semantics(
          button: true,
          label: '$label, $value',
          excludeSemantics: true,
          onTap: onTap,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              constraints: const BoxConstraints(minHeight: kLifeTouchTarget),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: p.bgElevated,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: p.line),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      value,
                      style: LifeType.body(context).copyWith(
                        color: isPlaceholder ? p.inkSecondary : p.inkPrimary,
                      ),
                    ),
                  ),
                  Icon(icon, color: p.inkSecondary, size: 18),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _segmentField(
    String label,
    List<String> options,
    // Seçim YAPILMAMIŞ olabilir — hiçbir seçenek vurgulanmaz (DEFTER L-023).
    String? selected,
    ValueChanged<String> onChanged,
  ) {
    final p = LifePalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final opt in options)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: selected == opt,
                  label: opt,
                  excludeSemantics: true,
                  onTap: () => onChanged(opt),
                  child: InkWell(
                    onTap: () => onChanged(opt),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      constraints: const BoxConstraints(
                        minHeight: kLifeTouchTarget,
                      ),
                      margin: EdgeInsets.only(
                        right: opt != options.last ? 8 : 0,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected == opt ? p.accentSoft : p.bgElevated,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected == opt ? p.accent : p.line,
                          width: selected == opt ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        opt,
                        textAlign: TextAlign.center,
                        style: LifeType.caption(context).copyWith(
                          color: selected == opt
                              ? p.accentText
                              : p.inkSecondary,
                          fontWeight: selected == opt
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _dropdownField(
    String label,
    // null = henüz seçilmedi (hint gösterilir).
    String? value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    final p = LifePalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Etiket aşağıdaki Semantics(label) ile okunur; çift okunmasın.
        ExcludeSemantics(child: _fieldLabel(label)),
        const SizedBox(height: 6),
        Container(
          constraints: const BoxConstraints(minHeight: kLifeTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: p.bgElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: p.line),
          ),
          child: Semantics(
            label: label,
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                dropdownColor: p.bgElevated,
                style: LifeType.body(context),
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: p.inkSecondary,
                ),
                items: items
                    .map(
                      (item) =>
                          DropdownMenuItem(value: item, child: Text(item)),
                    )
                    .toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _chipSelectField(
    String label,
    List<String> options,
    Set<String> selected,
    String Function(String) labelOf,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldLabel(label),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          children: [
            for (final opt in options)
              LifeChip(
                label: labelOf(opt),
                selected: selected.contains(opt),
                icon: selected.contains(opt) ? Icons.check_rounded : null,
                onTap: () {
                  setState(() {
                    if (selected.contains(opt)) {
                      selected.remove(opt);
                    } else {
                      selected.add(opt);
                    }
                  });
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _goalRow(
    IconData icon,
    String label,
    TextEditingController controller,
    String unit,
  ) {
    final p = LifePalette.of(context);
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: p.accentSoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: p.accentText, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: LifeType.body(context))),
        SizedBox(
          width: 88,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: LifeType.numInline(
              context,
            ).copyWith(fontWeight: FontWeight.w600),
            decoration: InputDecoration(
              constraints: const BoxConstraints(minHeight: kLifeTouchTarget),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 12,
              ),
              filled: true,
              fillColor: p.bgElevated,
              border: _border(p.line),
              enabledBorder: _border(p.line),
              focusedBorder: _border(p.accent, 1.5),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 28,
          child: Text(unit, style: LifeType.caption(context)),
        ),
      ],
    );
  }

  Future<void> _handleSave() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _saving = true);
    // GERÇEK yazım (DEFTER L-023). Eskiden burada `// Simulate save` +
    // 600 ms sahte gecikme vardı ve ardından "Profil güncellendi" BAŞARI
    // mesajı gösteriliyordu — kullanıcı gerçek boy/kilo/kan grubu/kronik
    // hastalık girip onay alıyor, veri hiçbir yere yazılmıyordu.
    final health = await HiveService.writeUserProfile({
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'birthDate': _birthDate?.toIso8601String(),
      'gender': _gender,
      'heightCm': double.tryParse(_heightController.text.replaceAll(',', '.')),
      'weightKg': double.tryParse(_weightController.text.replaceAll(',', '.')),
      'bloodType': _bloodType,
      'chronicDiseases': _chronicDiseases.toList(),
      'allergies': _allergiesController.text.trim(),
    });

    // L2-173: without the consent the health fields stay as they were (the
    // person was told); the form shows them so again.
    if (!health && mounted) setState(_showHealth);

    // Su hedefi profil kaydına DEĞİL, kendi kanonik yerine yazılır — ikinci bir
    // yazar açmamak için mevcut tek-yazar yolu (`setHydrationGoalMl`)
    // kullanılır; o hem diski hem provider state'ini günceller, böylece Today
    // hidrasyon kartı anında doğru hedefi gösterir (bellek/disk ayrışması yok).
    // Ayrıştırılamayan girdi SESSİZCE 0 yapılmaz: geçersizse hedef DEĞİŞMEZ.
    final waterGoal = int.tryParse(_waterGoalController.text.trim());
    if (waterGoal != null && waterGoal > 0) {
      try {
        await setHydrationGoalMl(ref, waterGoal);
      } catch (_) {
        // Su hedefi şifreli kutuya yazılır; veri anahtarı yokken fırlar.
        if (mounted) {
          setState(() => _saving = false);
          _waterGoalController.text = HiveService.readHydrationGoalMl()
              .toString();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.providerStateStorageUnavailable)),
          );
        }
        return;
      }
    } else {
      _waterGoalController.text = HiveService.readHydrationGoalMl().toString();
    }

    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.settingsProfileUpdatedSnack,
            style: TextStyle(color: LifePalette.of(context).bgPrimary),
          ),
          backgroundColor: LifePalette.of(context).inkPrimary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }
}
