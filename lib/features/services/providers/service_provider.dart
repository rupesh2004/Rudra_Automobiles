import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/service_model.dart';
import '../repositories/service_repository.dart';

final serviceRepositoryProvider = Provider<ServiceRepository>((ref) {
  return ServiceRepository();
});

final serviceListProvider = StreamProvider.family<List<Service>, String>((ref, vehicleId) {
  final repo = ref.read(serviceRepositoryProvider);
  return repo.getServicesForVehicle(vehicleId);
});

class ServiceNotifier extends StateNotifier<AsyncValue<void>> {
  final ServiceRepository _repository;

  ServiceNotifier(this._repository) : super(const AsyncValue.data(null));

  Future<void> addService(Service service) async {
    state = const AsyncValue.loading();
    try {
      await _repository.addService(service);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  // ✅ Update service
  Future<void> updateService(Service service) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updateService(service);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteService(String id) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteService(id);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final serviceAddProvider =
    StateNotifierProvider<ServiceNotifier, AsyncValue<void>>((ref) {
  final repo = ref.read(serviceRepositoryProvider);
  return ServiceNotifier(repo);
});