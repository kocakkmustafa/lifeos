import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';
import 'package:lifeos/features/today/presentation/widgets/marble_background.dart';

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
    _heightController.text = (p['heightCm']?.toString()) ?? '';
    _weightController.text = (p['weightKg']?.toString()) ?? '';
    _gender = p['gender'] as String?;
    _bloodType = p['bloodType'] as String?;
    final birth = p['birthDate'] as String?;
    if (birth != null) _birthDate = DateTime.tryParse(birth);
    final chronic = p['chronicDiseases'];
    if (chronic is List) {
      // Eski Türkçe-metin kayıtları kararlı anahtara göç ettirilir; aksi hâlde
      // kayıtlı hastalıklar hiçbir çiple eşleşmez, ekran BOŞ görünür ve ilk
      // kaydetmede kullanıcının sağlık verisi silinirdi.
      _chronicDiseases
        ..clear()
        ..addAll(chronic.map((e) => _normalizeChronicKey(e.toString())));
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
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          l10n.settingsProfileAppBarTitle,
          style: TextStyle(
            color: LifePalette.of(context).inkPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: LifePalette.of(context).inkPrimary),
      ),
      body: MarbleBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              // Profile avatar
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: LifePalette.of(context).primaryGradient,
                        ),
                        border: Border.all(
                          color: LifePalette.of(
                            context,
                          ).accent.withValues(alpha: 0.4),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        // Ad boşken sabit 'K' basılıyordu — kullanıcının baş
                        // harfi sanılan, aslında uydurma bir harf. Ad yoksa
                        // nötr bir simge gösterilir.
                        child: _nameController.text.isEmpty
                            ? Icon(
                                Icons.person_outline_rounded,
                                size: 36,
                                color: LifePalette.of(context).onAccent,
                              )
                            : Text(
                                _nameController.text
                                    .split(' ')
                                    .map((w) => w.isNotEmpty ? w[0] : '')
                                    .take(2)
                                    .join()
                                    .toUpperCase(),
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                  color: LifePalette.of(context).onAccent,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _nameController.text,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: LifePalette.of(context).inkPrimary,
                        height: 1.4,
                      ),
                    ),
                    Text(
                      _emailController.text,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: LifePalette.of(context).inkSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── Personal Info ──
              _sectionTitle(l10n.settingsProfileSectionPersonal),
              const SizedBox(height: 8),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _textField(
                      l10n.settingsProfileFieldFullName,
                      _nameController,
                    ),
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
                                primary: LifePalette.of(context).accent,
                                onPrimary: LifePalette.of(context).onAccent,
                                surface: LifePalette.of(context).bgPrimary,
                                onSurface: LifePalette.of(context).inkPrimary,
                              ),
                              dialogTheme: DialogThemeData(
                                backgroundColor: LifePalette.of(
                                  context,
                                ).bgPrimary,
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
              // Burada altı hedef alanı vardı ve HİÇBİRİ kaydedilmiyordu:
              // `_handleSave` yalnız kişisel bilgileri yazıyor, ardından
              // koşulsuz "Profil güncellendi" yeşil mesajı çıkıyordu. Kullanıcı
              // kalori/su/uyku/egzersiz/tasarruf/okuma hedeflerini düzenliyor,
              // onay alıyor, hepsi sessizce çöpe gidiyordu (denetim 2026-08-13).
              //
              // Yalnız SU hedefi bırakıldı: kanonik deposu ve tek-yazar API'si
              // (`setHydrationGoalMl` → Hive `app_meta` + provider) GERÇEKTEN
              // var ve Today hidrasyon kartı onu okuyor. Diğer beşinin lib
              // içinde tek bir okuyucusu bile yok — kaydetseydik de hiçbir şeyi
              // etkilemezdi, yani "çalışıyor" görüntüsü veren ölü alanlar
              // olurlardı (DEFTER L-093 sınıfı). Gerçek okuyucuları olan bir
              // "Hedeflerim" yüzeyi gelirse buraya KABLOLU olarak dönerler.
              _sectionTitle(l10n.settingsProfileSectionGoals),
              const SizedBox(height: 8),
              GlassCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _goalRow(
                      Icons.water_drop_rounded,
                      l10n.settingsProfileGoalDailyWater,
                      _waterGoalController,
                      'ml',
                      color: const Color(0xFF4DABF7),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ── "Tercihler" (Dil + Tema) SÖKÜLDÜ (denetim 2026-08-13).
              // İki segment kontrolü de tamamen ölüydü: yalnız widget state'ini
              // değiştiriyorlardı, `_handleSave()` bunları KAYDETMİYORDU bile,
              // ardından koşulsuz "Profil güncellendi" yeşil mesajı çıkıyordu.
              // Uygulanabilir de değillerdi: tema `app.dart` içinde
              // `ThemeMode.light` olarak SABİT (dark tema hiç kablolanmamış),
              // dil ise bilinçli olarak sistem yerelini izliyor (l10n politikası).
              // Üstelik varsayılanlar sabit 'TR'/'Dark' olduğu için İngilizce ve
              // açık temalı bir cihazda kontrol baştan yanlış görünüyordu.
              // Gerçek bir dil/tema seçici gelirse buraya KABLOLU olarak döner.

              // Save button
              GestureDetector(
                onTap: _saving ? null : _handleSave,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: LifePalette.of(context).primaryGradient,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: LifePalette.of(
                          context,
                        ).accent.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: _saving
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: LifePalette.of(context).onAccent,
                            ),
                          )
                        : Text(
                            l10n.settingsProfileUpdateButton,
                            style: TextStyle(
                              color: LifePalette.of(context).onAccent,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helpers ──

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: LifePalette.of(context).accent,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _textField(
    String label,
    TextEditingController controller, {
    TextInputType? keyboardType,
    String? hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: LifePalette.of(context).inkSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: TextStyle(
            color: LifePalette.of(context).inkPrimary,
            fontSize: 15,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: LifePalette.of(context).inkTertiary,
              fontSize: 14,
            ),
            filled: true,
            fillColor: LifePalette.of(context).bgElevated,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: LifePalette.of(context).line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: LifePalette.of(context).line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: LifePalette.of(context).accent,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// [isPlaceholder] = alan henüz doldurulmadı → soluk renk. Eskiden bu,
  /// değerin sabit `'Sec...'` metnine EŞİT olmasıyla anlaşılıyordu; metin
  /// çevrilince o karşılaştırma sessizce bozulurdu.
  Widget _tapField(
    String label,
    String value,
    IconData icon,
    VoidCallback onTap, {
    bool isPlaceholder = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: LifePalette.of(context).inkSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: LifePalette.of(context).bgElevated,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: LifePalette.of(context).line),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    style: TextStyle(
                      color: isPlaceholder
                          ? LifePalette.of(context).inkTertiary
                          : LifePalette.of(context).inkPrimary,
                      fontSize: 15,
                    ),
                  ),
                ),
                Icon(
                  icon,
                  color: LifePalette.of(context).inkTertiary,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _segmentField(
    String label,
    List<String> options,
    // Seçim YAPILMAMIŞ olabilir (kayıtsız profil) — o durumda hiçbir seçenek
    // vurgulanmaz; uydurma varsayılan seçilmez (DEFTER L-023).
    String? selected,
    ValueChanged<String> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: LifePalette.of(context).inkSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: options
              .map(
                (opt) => Expanded(
                  child: GestureDetector(
                    onTap: () => onChanged(opt),
                    child: Container(
                      margin: EdgeInsets.only(
                        right: opt != options.last ? 8 : 0,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: selected == opt
                            ? LifePalette.of(
                                context,
                              ).accent.withValues(alpha: 0.2)
                            : LifePalette.of(context).bgElevated,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected == opt
                              ? LifePalette.of(context).accent
                              : LifePalette.of(context).line,
                          width: selected == opt ? 1.5 : 1,
                        ),
                      ),
                      child: Text(
                        opt,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: selected == opt
                              ? LifePalette.of(context).accent
                              : LifePalette.of(context).inkSecondary,
                          fontWeight: selected == opt
                              ? FontWeight.w700
                              : FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: LifePalette.of(context).inkSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: LifePalette.of(context).bgElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: LifePalette.of(context).line),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: LifePalette.of(context).bgElevated,
              style: TextStyle(
                color: LifePalette.of(context).inkPrimary,
                fontSize: 15,
              ),
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: LifePalette.of(context).inkTertiary,
              ),
              items: items
                  .map(
                    (item) => DropdownMenuItem(value: item, child: Text(item)),
                  )
                  .toList(),
              onChanged: onChanged,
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
        Text(
          label,
          style: TextStyle(
            color: LifePalette.of(context).inkSecondary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options
              .map(
                (opt) => GestureDetector(
                  onTap: () {
                    setState(() {
                      if (selected.contains(opt)) {
                        selected.remove(opt);
                      } else {
                        selected.add(opt);
                      }
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected.contains(opt)
                          ? LifePalette.of(
                              context,
                            ).success.withValues(alpha: 0.2)
                          : LifePalette.of(context).bgElevated,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected.contains(opt)
                            ? LifePalette.of(context).success
                            : LifePalette.of(context).line,
                      ),
                    ),
                    child: Text(
                      labelOf(opt),
                      style: TextStyle(
                        color: selected.contains(opt)
                            ? LifePalette.of(context).success
                            : LifePalette.of(context).inkSecondary,
                        fontWeight: selected.contains(opt)
                            ? FontWeight.w700
                            : FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _goalRow(
    IconData icon,
    String label,
    TextEditingController controller,
    String unit, {
    Color? color,
  }) {
    color ??= LifePalette.of(context).accent;
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: LifePalette.of(context).inkPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        SizedBox(
          width: 80,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 8,
              ),
              filled: true,
              fillColor: color.withValues(alpha: 0.08),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: color.withValues(alpha: 0.2)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: color.withValues(alpha: 0.2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: color, width: 1.5),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 40,
          child: Text(
            unit,
            style: TextStyle(
              color: LifePalette.of(context).inkTertiary,
              fontSize: 12,
            ),
          ),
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
    await HiveService.writeUserProfile({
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

    // Su hedefi profil kaydına DEĞİL, kendi kanonik yerine yazılır — ikinci bir
    // yazar açmamak için mevcut tek-yazar yolu (`setHydrationGoalMl`)
    // kullanılır; o hem diski hem provider state'ini günceller, böylece Today
    // hidrasyon kartı anında doğru hedefi gösterir (bellek/disk ayrışması yok).
    // Ayrıştırılamayan girdi SESSİZCE 0 yapılmaz: geçersizse hedef DEĞİŞMEZ.
    final waterGoal = int.tryParse(_waterGoalController.text.trim());
    if (waterGoal != null && waterGoal > 0) {
      await setHydrationGoalMl(ref, waterGoal);
    } else {
      _waterGoalController.text = HiveService.readHydrationGoalMl().toString();
    }

    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.settingsProfileUpdatedSnack),
          backgroundColor: LifePalette.of(
            context,
          ).success.withValues(alpha: 0.9),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }
}
