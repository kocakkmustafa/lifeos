import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';

/// Relationship types for social contacts.
enum RelationshipType {
  family('Aile'),
  friend('Arkadas'),
  colleague('Is Arkadasi'),
  mentor('Mentor'),
  other('Diger');

  const RelationshipType(this.label);
  final String label;
}

/// In-memory person model (will be replaced by Drift entity).
class _Person {
  _Person({
    required this.name,
    required this.relationship,
    required this.lastContact,
  });

  final String name;
  final RelationshipType relationship;
  DateTime lastContact;
}

class SocialTrackerScreen extends StatefulWidget {
  const SocialTrackerScreen({super.key});

  @override
  State<SocialTrackerScreen> createState() => _SocialTrackerScreenState();
}

class _SocialTrackerScreenState extends State<SocialTrackerScreen> {
  final List<_Person> _people = [];

  Color _contactColor(DateTime lastContact) {
    final days = DateTime.now().difference(lastContact).inDays;
    if (days < 30) return AppColors.success;
    if (days < 60) return AppColors.warning;
    return AppColors.danger;
  }

  String _daysSinceLabel(DateTime lastContact) {
    final days = DateTime.now().difference(lastContact).inDays;
    if (days == 0) return 'Bugun';
    return '$days gun once';
  }

  void _addPerson() {
    final nameController = TextEditingController();
    var selectedType = RelationshipType.friend;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.lg,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Kisi Ekle', style: AppTextStyles.titleLarge),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: nameController,
                style: AppTextStyles.bodyLarge,
                decoration: InputDecoration(
                  hintText: 'Isim',
                  hintStyle: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textDisabled,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.borderSubtle),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: AppColors.borderSubtle),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.primary),
                  ),
                  filled: true,
                  fillColor: AppColors.surfaceLow,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Iliski Turu', style: AppTextStyles.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: RelationshipType.values.map((type) {
                  final isSelected = type == selectedType;
                  return ChoiceChip(
                    label: Text(type.label),
                    selected: isSelected,
                    selectedColor: AppColors.primary.withValues(alpha: 0.2),
                    backgroundColor: AppColors.surfaceLow,
                    labelStyle: AppTextStyles.bodySmall.copyWith(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    side: BorderSide(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.borderSubtle,
                    ),
                    onSelected: (selected) {
                      if (selected) {
                        setSheetState(() => selectedType = type);
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    if (nameController.text.trim().isEmpty) return;
                    setState(() {
                      _people.add(_Person(
                        name: nameController.text.trim(),
                        relationship: selectedType,
                        lastContact: DateTime.now(),
                      ));
                    });
                    Navigator.pop(ctx);
                  },
                  child: Text(
                    'Ekle',
                    style: AppTextStyles.titleSmall.copyWith(
                      color: AppColors.background,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _updateContactDate(_Person person) {
    setState(() {
      person.lastContact = DateTime.now();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${person.name} ile iletisim guncellendi'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Sosyal Takip')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: _addPerson,
        child: const Icon(Icons.person_add, color: AppColors.background),
      ),
      body: SafeArea(
        child: _people.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 64,
                      color: AppColors.textTertiary,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Henuz kisi eklenmedi.\n+ butonuyla ekle.',
                      style: AppTextStyles.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: _people.length,
                itemBuilder: (context, index) {
                  final person = _people[index];
                  return _PersonTile(
                    person: person,
                    contactColor: _contactColor(person.lastContact),
                    daysSince: _daysSinceLabel(person.lastContact),
                    onTap: () => _updateContactDate(person),
                  );
                },
              ),
      ),
    );
  }
}

class _PersonTile extends StatelessWidget {
  const _PersonTile({
    required this.person,
    required this.contactColor,
    required this.daysSince,
    required this.onTap,
  });

  final _Person person;
  final Color contactColor;
  final String daysSince;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: GestureDetector(
        onTap: onTap,
        child: GlassCard(
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: contactColor,
                  boxShadow: [
                    BoxShadow(
                      color: contactColor.withValues(alpha: 0.4),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(person.name, style: AppTextStyles.titleSmall),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      person.relationship.label,
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    daysSince,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: contactColor,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Dokunarak guncelle',
                    style: AppTextStyles.labelSmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
