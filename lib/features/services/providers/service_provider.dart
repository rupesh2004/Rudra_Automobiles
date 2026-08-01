import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
// ✅ No legacy import – removed
import '../models/service_model.dart';
import '../repositories/service_repository.dart';

// ─── Repository provider ──────────────────────────────────────
final serviceRepositoryProvider = Provider<ServiceRepository>((ref) {
  return ServiceRepository();
});

// ─── Stream provider – listens to all services for a vehicle ──
final serviceListProvider = StreamProvider.family<List<Service>, String>(
      (ref, vehicleId) {
    final repo = ref.read(serviceRepositoryProvider);
    return repo.getServicesForVehicle(vehicleId);
  },
);

// ─── Cleanup provider – runs once and deletes old services ──
final serviceCleanupProvider = FutureProvider.family<void, String>(
      (ref, vehicleId) async {
    final repo = ref.read(serviceRepositoryProvider);
    final cutoff = DateTime.now().subtract(const Duration(days: 365));
    await repo.deleteOldServices(vehicleId, cutoff);
  },
);

// ─── Notifier: handles add / update / delete ──────────────────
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

// ─── Providers for each action ──────────────────────────────
final serviceAddProvider = StateNotifierProvider<ServiceNotifier, AsyncValue<void>>(
      (ref) {
    final repo = ref.read(serviceRepositoryProvider);
    return ServiceNotifier(repo);
  },
);

final serviceDeleteProvider = StateNotifierProvider<ServiceNotifier, AsyncValue<void>>(
      (ref) {
    final repo = ref.read(serviceRepositoryProvider);
    return ServiceNotifier(repo);
  },
);