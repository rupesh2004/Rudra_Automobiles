import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/vehicle_model.dart';
import '../repositories/vehicle_repository.dart';

final vehicleRepositoryProvider = Provider<VehicleRepository>((ref) {
  return VehicleRepository();
});

final vehicleListProvider = StreamProvider<List<Vehicle>>((ref) {
  final repo = ref.read(vehicleRepositoryProvider);
  return repo.getVehiclesStream();
});

class VehicleNotifier extends StateNotifier<AsyncValue<void>> {
  final VehicleRepository _repository;

  VehicleNotifier(this._repository) : super(const AsyncValue.data(null));

  Future<void> addVehicle({
    required Vehicle vehicle,
    required String address,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _repository.addVehicle(vehicle: vehicle, address: address);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteVehicle(String id) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteVehicle(id);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final vehicleAddProvider =
    StateNotifierProvider<VehicleNotifier, AsyncValue<void>>((ref) {
  final repo = ref.read(vehicleRepositoryProvider);
  return VehicleNotifier(repo);
});

// Provider to fetch customer details by ID
final customerByIdProvider =
    FutureProvider.family<Map<String, dynamic>?, String>((ref, customerId) async {
  if (customerId.isEmpty) return null;
  final firestore = FirebaseFirestore.instance;
  final doc = await firestore.collection('customers').doc(customerId).get();
  if (doc.exists) {
    return doc.data();
  } else {
    return null;
  }
});

final vehicleByIdProvider = FutureProvider.family<Vehicle?, String>((ref, vehicleId) async {
  if (vehicleId.isEmpty) return null;
  final firestore = FirebaseFirestore.instance;
  final doc = await firestore.collection('vehicles').doc(vehicleId).get();
  if (doc.exists) {
    return Vehicle.fromFirestore(doc.data()!, doc.id);
  }
  return null;
});
