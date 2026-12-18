import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/models/medication.dart';
import 'package:habit_forge/providers/storage_provider.dart';
import 'package:habit_forge/services/local_storage_service.dart';

final medicationProvider =
    StateNotifierProvider<MedicationNotifier, List<Medication>>((ref) {
      final storageService = ref.watch(localStorageServiceProvider);
      return MedicationNotifier(storageService);
    });

class MedicationNotifier extends StateNotifier<List<Medication>> {
  final LocalStorageService _storageService;

  MedicationNotifier(this._storageService) : super([]) {
    _loadMedications();
  }

  Future<void> _loadMedications() async {
    final medications = await _storageService.getMedications();
    state = medications;
  }

  Future<void> addMedication(Medication medication) async {
    state = [...state, medication];
    await _storageService.saveMedications(state);
  }

  Future<void> removeMedication(String id) async {
    state = state.where((m) => m.id != id).toList();
    await _storageService.saveMedications(state);
  }
}
