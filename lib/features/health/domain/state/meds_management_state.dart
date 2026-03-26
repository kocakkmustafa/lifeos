import 'package:lifeos/features/health/data/models/med_management_model.dart';

class MedsManagementState {
  final List<MedManagementModel> items;
  final bool isLoading;
  final String? error;

  const MedsManagementState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  MedsManagementState copyWith({
    List<MedManagementModel>? items,
    bool? isLoading,
    String? error,
  }) =>
      MedsManagementState(
        items: items ?? this.items,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}
