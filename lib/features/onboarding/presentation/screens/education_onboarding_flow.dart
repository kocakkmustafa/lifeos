import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/onboarding/widgets/tag_input.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

import 'package:lifeos/features/onboarding/presentation/providers/education_onboarding_provider.dart';

class EducationOnboardingFlow extends ConsumerStatefulWidget {
  const EducationOnboardingFlow({super.key});

  @override
  ConsumerState<EducationOnboardingFlow> createState() =>
      _EducationOnboardingFlowState();
}

class _EducationOnboardingFlowState
    extends ConsumerState<EducationOnboardingFlow> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(educationOnboardingProvider);
    final notifier = ref.read(educationOnboardingProvider.notifier);

    return Scaffold(
      backgroundColor: LifeTokens.bgPrimary,
      appBar: AppBar(
        backgroundColor: LifeTokens.bgPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: LifeTokens.bgPrimary,
        title: Text('Eğitim Kurulumu', style: LifeType.h2(context)),
        leading: _currentPage > 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new,
                    size: 18, color: LifeTokens.inkPrimary),
                onPressed: _prevPage,
              )
            : null,
        actions: [
          TextButton(
            onPressed: () {
              // Skip flow — go directly to Education Dashboard
              context.go('/education');
            },
            child: Text(
              'Atla',
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkSecondary,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress Bar
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: List.generate(5, (index) {
                  return Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2.0),
                      height: 4,
                      decoration: BoxDecoration(
                        color: index <= _currentPage
                            ? LifeTokens.accent
                            : LifeTokens.bgInset,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (idx) {
                  setState(() => _currentPage = idx);
                },
                children: [
                  _buildStep1Profile(state, notifier),
                  _buildStep2Items(state, notifier),
                  _buildStep3Availability(state, notifier),
                  _buildStep4Schedule(state, notifier),
                  _buildStep5Review(state, notifier, context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1Profile(
      EducationOnboardingState state, EducationOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Mevcut Odak',
      subtitle: 'Şu anki birincil eğitim veya kariyer hedefin nedir?',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSegmentedControl(
            options: ['university', 'exam', 'career-switch', 'skill-building'],
            currentValue: state.primaryFocus,
            onChanged: (val) => notifier.setProfile(
                val, state.interestTags, state.weeklyTargetHours),
          ),
          const SizedBox(height: 24),
          TagInput(
            label: 'İlgi Etiketleri',
            tags: state.interestTags,
            onChanged: (tags) => notifier.setProfile(
                state.primaryFocus ?? 'university',
                tags,
                state.weeklyTargetHours),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Haftalık Hedef',
                  style: LifeType.body(context)
                      .copyWith(fontWeight: FontWeight.w600)),
              Text('${state.weeklyTargetHours.toStringAsFixed(1)} saat',
                  style: LifeType.numInline(context).copyWith(
                    color: LifeTokens.accent,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
          const SizedBox(height: 8),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: LifeTokens.accent,
              inactiveTrackColor: LifeTokens.bgInset,
              thumbColor: LifeTokens.accent,
              overlayColor: LifeTokens.accent.withValues(alpha: 0.15),
            ),
            child: Slider(
              value: state.weeklyTargetHours,
              min: 1.0,
              max: 40.0,
              divisions: 39,
              onChanged: (val) => notifier.setProfile(
                  state.primaryFocus ?? 'university', state.interestTags, val),
            ),
          ),
        ],
      ),
      onNext: state.primaryFocus != null ? _nextPage : null,
    );
  }

  Widget _buildStep2Items(
      EducationOnboardingState state, EducationOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Çalışma Konuları',
      subtitle:
          'Şu anda üzerinde çalıştığın dersleri, kitapları veya projeleri ekle.',
      content: Column(
        children: [
          ...state.courses.map((c) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: LifeTokens.bgElevated,
                  borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
                  border: Border.all(color: LifeTokens.line),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: LifeType.body(context).copyWith(
                                fontWeight: FontWeight.w600,
                              )),
                          const SizedBox(height: 4),
                          Text(c.type, style: LifeType.caption(context)),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => notifier.removeCourse(c.id),
                      icon: const Icon(Icons.delete_outline,
                          color: LifeTokens.danger),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: LifeButton.ghost(
              label: 'Konu Ekle',
              icon: Icons.add,
              onPressed: () {
                // Show dialog to add course
                _showAddCourseDialog(context, notifier);
              },
            ),
          ),
        ],
      ),
      onNext: state.courses.isNotEmpty ? _nextPage : null,
    );
  }

  Widget _buildStep3Availability(
      EducationOnboardingState state, EducationOnboardingNotifier notifier) {
    const days = [
      ('Monday', 'Pazartesi'),
      ('Tuesday', 'Salı'),
      ('Wednesday', 'Çarşamba'),
      ('Thursday', 'Perşembe'),
      ('Friday', 'Cuma'),
      ('Saturday', 'Cumartesi'),
      ('Sunday', 'Pazar'),
    ];
    return _WizardPage(
      title: 'Haftalık Uygunluk',
      subtitle: 'Hangi günler çalışmaya uygunsun?',
      content: Column(
        children: days.map((day) {
          final isSelected = state.availableDays.contains(day.$1);
          return GestureDetector(
            onTap: () => notifier.toggleAvailableDay(day.$1),
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color:
                    isSelected ? LifeTokens.accentSoft : LifeTokens.bgElevated,
                borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
                border: Border.all(
                  color: isSelected ? LifeTokens.accent : LifeTokens.line,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(day.$2,
                      style: LifeType.body(context).copyWith(
                        color: isSelected
                            ? LifeTokens.accent
                            : LifeTokens.inkPrimary,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                      )),
                  if (isSelected)
                    const Icon(Icons.check, size: 18, color: LifeTokens.accent),
                ],
              ),
            ),
          );
        }).toList(),
      ),
      onNext: state.availableDays.isNotEmpty ? _nextPage : null,
    );
  }

  Widget _buildStep4Schedule(
      EducationOnboardingState state, EducationOnboardingNotifier notifier) {
    return _WizardPage(
      title: 'Program Oluşturucu',
      subtitle: 'Haftalık dakikalarını eşit dağıttık. Gerekirse düzenle.',
      content: state.studyProgram.isEmpty
          ? Center(
              child: Text('Henüz program oluşturulmadı.',
                  style: LifeType.caption(context)))
          : Column(
              children: state.studyProgram.entries
                  .where((entry) => state.courses.any((c) => c.id == entry.key))
                  .map((entry) {
                final course =
                    state.courses.firstWhere((c) => c.id == entry.key);
                return Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(course.name,
                          style: LifeType.body(context).copyWith(
                            color: LifeTokens.accent,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          )),
                      const SizedBox(height: 12),
                      ...entry.value.entries.map((dayEntry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(dayEntry.key,
                                  style: LifeType.body(context)
                                      .copyWith(fontSize: 14)),
                              Row(
                                children: [
                                  Text('${dayEntry.value} dk',
                                      style: LifeType.numCaption(context)),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.remove_circle_outline,
                                        size: 20,
                                        color: LifeTokens.inkSecondary),
                                    onPressed: () =>
                                        notifier.updateScheduleMinutes(
                                            course.id,
                                            dayEntry.key,
                                            dayEntry.value - 10),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(Icons.add_circle_outline,
                                        size: 20, color: LifeTokens.accent),
                                    onPressed: () =>
                                        notifier.updateScheduleMinutes(
                                            course.id,
                                            dayEntry.key,
                                            dayEntry.value + 10),
                                  ),
                                ],
                              )
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                );
              }).toList(),
            ),
      onNext: _nextPage,
    );
  }

  Widget _buildStep5Review(EducationOnboardingState state,
      EducationOnboardingNotifier notifier, BuildContext context) {
    return _WizardPage(
      title: 'Gözden Geçir & Oluştur',
      subtitle: 'Eğitim ortamın hazır.',
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ReviewItem(label: 'Odak', value: state.primaryFocus ?? ''),
          _ReviewItem(
              label: 'Haftalık Hedef',
              value: '${state.weeklyTargetHours.toStringAsFixed(1)} sa'),
          _ReviewItem(
              label: 'Aktif Konular',
              value: AppLocalizations.of(context)!
                  .onboardingItemsCount(state.courses.length)),
          const SizedBox(height: 24),
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Text(state.error!,
                  style: LifeType.body(context).copyWith(
                    fontSize: 13,
                    color: LifeTokens.danger,
                  )),
            ),
        ],
      ),
      onNext: state.isSubmitting
          ? null
          : () async {
              await notifier.submit();
              if (!context.mounted) return;
              if (ref.read(educationOnboardingProvider).error == null) {
                context.go('/education');
              }
            },
      nextLabel: state.isSubmitting ? 'Oluşturuluyor...' : 'Kurulumu Bitir',
    );
  }

  Widget _buildSegmentedControl({
    required List<String> options,
    required String? currentValue,
    required Function(String) onChanged,
  }) {
    const labels = {
      'university': 'ÜNİVERSİTE',
      'exam': 'SINAV',
      'career-switch': 'KARİYER DEĞİŞİMİ',
      'skill-building': 'BECERİ GELİŞTİRME',
    };
    return Column(
      children: options.map((opt) {
        final isSelected = opt == currentValue;
        return GestureDetector(
          onTap: () => onChanged(opt),
          child: Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color:
                  isSelected ? LifeTokens.accentSoft : LifeTokens.bgElevated,
              borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
              border: Border.all(
                  color: isSelected ? LifeTokens.accent : LifeTokens.line),
            ),
            child: Text(
              labels[opt] ?? opt.toUpperCase(),
              textAlign: TextAlign.center,
              style: LifeType.body(context).copyWith(
                color:
                    isSelected ? LifeTokens.accent : LifeTokens.inkPrimary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _showAddCourseDialog(
      BuildContext context, EducationOnboardingNotifier notifier) {
    String name = '';
    const type = 'school_course';

    showDialog(
      context: context,
      builder: (ctx) {
        final ctrl = TextEditingController();
        return AlertDialog(
          backgroundColor: LifeTokens.bgPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
          ),
          title: Text('Konu Ekle', style: LifeType.h2(ctx)),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            cursorColor: LifeTokens.accent,
            style: LifeType.body(ctx),
            decoration: InputDecoration(
              hintText: 'Örn. Kalkülüs 101, Python Kampı',
              hintStyle: LifeType.body(ctx).copyWith(
                fontSize: 14,
                color: LifeTokens.inkTertiary,
              ),
              filled: true,
              fillColor: LifeTokens.bgInset,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
                  borderSide: const BorderSide(color: LifeTokens.line)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
                  borderSide: const BorderSide(color: LifeTokens.line)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(LifeTokens.radiusInput),
                  borderSide: const BorderSide(color: LifeTokens.accent)),
            ),
            onChanged: (val) => name = val,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('İptal',
                  style: LifeType.body(ctx).copyWith(
                    fontSize: 14,
                    color: LifeTokens.inkSecondary,
                  )),
            ),
            TextButton(
              onPressed: () {
                if (name.isNotEmpty) {
                  notifier.addCourse(name: name, type: type);
                  Navigator.pop(ctx);
                }
              },
              child: Text('Ekle',
                  style: LifeType.body(ctx).copyWith(
                    fontSize: 14,
                    color: LifeTokens.accent,
                    fontWeight: FontWeight.w600,
                  )),
            ),
          ],
        );
      },
    );
  }
}

class _WizardPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget content;
  final VoidCallback? onNext;
  final String nextLabel;

  const _WizardPage({
    required this.title,
    required this.subtitle,
    required this.content,
    this.onNext,
    this.nextLabel = 'İleri',
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: LifeType.h1(context)),
          const SizedBox(height: 8),
          Text(subtitle, style: LifeType.caption(context)),
          const SizedBox(height: 32),
          Expanded(
            child: SingleChildScrollView(
              child: content,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: LifeTokens.accent,
                foregroundColor: Colors.white,
                disabledBackgroundColor: LifeTokens.bgInset,
                disabledForegroundColor: LifeTokens.inkTertiary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(LifeTokens.radiusCard)),
              ),
              onPressed: onNext,
              child: Text(nextLabel,
                  style: LifeType.body(context).copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color:
                        onNext == null ? LifeTokens.inkTertiary : Colors.white,
                  )),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewItem extends StatelessWidget {
  final String label;
  final String value;
  const _ReviewItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkSecondary,
              )),
          Text(value,
              style: LifeType.numInline(context).copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              )),
        ],
      ),
    );
  }
}
