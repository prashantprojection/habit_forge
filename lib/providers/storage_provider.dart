import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_forge/services/local_storage_service.dart';

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});
