import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/features/vehicle/providers/vehicle_provider.dart';

class AddVehicleDialog extends ConsumerStatefulWidget {
  const AddVehicleDialog({super.key});

  @override
  ConsumerState<AddVehicleDialog> createState() => _AddVehicleDialogState();
}

class _AddVehicleDialogState extends ConsumerState<AddVehicleDialog> {
  final _nameController = TextEditingController();
  final _makeController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _mileageController = TextEditingController();
  String _fuelType = 'Gasoline';
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _makeController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _mileageController.dispose();
    super.dispose();
  }

  void _submit() async {
    final l10n = AppLocalizations.of(context)!;
    if (_nameController.text.isEmpty ||
        _makeController.text.isEmpty ||
        _modelController.text.isEmpty ||
        _yearController.text.isEmpty ||
        _mileageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.miscVehicleAllFieldsRequired)),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ref.read(vehicleProvider.notifier).addVehicle(
        name: _nameController.text,
        make: _makeController.text,
        model: _modelController.text,
        year: int.parse(_yearController.text),
        mileage: double.parse(_mileageController.text),
        fuelType: _fuelType,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        decoration: GlassTheme.cardDecoration(radius: 20),
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.miscAddVehicleTitle,
                style: GlassTheme.headingSmall,
              ),
              const SizedBox(height: 20),
              _buildTextField(l10n.miscVehicleNameLabel, _nameController, hint: 'Daily Driver'),
              const SizedBox(height: 12),
              _buildTextField(l10n.miscVehicleMakeLabel, _makeController, hint: 'Toyota'),
              const SizedBox(height: 12),
              _buildTextField(l10n.miscVehicleModelLabel, _modelController, hint: 'Corolla'),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      l10n.miscVehicleYearLabel,
                      _yearController,
                      hint: '2021',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(
                      l10n.miscVehicleMileageLabel,
                      _mileageController,
                      hint: '45000',
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(l10n.miscVehicleFuelTypeLabel, style: GlassTheme.bodySmall),
              const SizedBox(height: 8),
              Container(
                decoration: GlassTheme.cardDecoration(),
                child: DropdownButton<String>(
                  value: _fuelType,
                  isExpanded: true,
                  underline: const SizedBox(),
                  items: ['Gasoline', 'Diesel', 'Hybrid', 'Electric']
                      .map((type) => DropdownMenuItem(
                            value: type,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Text(type),
                            ),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _fuelType = value);
                  },
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: GlassTheme.primaryGradient,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(
                            l10n.miscAddVehicleButton,
                            style: GlassTheme.headingSmall.copyWith(
                              color: Colors.white,
                              fontSize: 15,
                            ),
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

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    String? hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GlassTheme.bodySmall),
        const SizedBox(height: 6),
        Container(
          decoration: GlassTheme.cardDecoration(),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            style: GlassTheme.bodyMedium,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GlassTheme.bodyMedium.copyWith(
                color: GlassTheme.textTertiary,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(12),
            ),
          ),
        ),
      ],
    );
  }
}
