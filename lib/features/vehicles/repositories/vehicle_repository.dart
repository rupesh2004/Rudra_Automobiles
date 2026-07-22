import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/vehicle_model.dart';

class VehicleRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Vehicle>> getVehiclesStream() {
    return _firestore
        .collection('vehicles')
        // .orderBy('createdAt', descending: true) // disabled to avoid missing createdAt
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Vehicle.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<void> addVehicle({
    required Vehicle vehicle,
    required String address,
  }) async {
    // 1. Create customer
    final customerRef = _firestore.collection('customers').doc();
    await customerRef.set({
      'name': vehicle.ownerName,
      'phone': vehicle.phone ?? '',
      'address': address,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 2. Create vehicle with customerId
    final vehicleData = vehicle.toFirestore();
    vehicleData['customerId'] = customerRef.id;
    vehicleData['createdAt'] = FieldValue.serverTimestamp();
    await _firestore.collection('vehicles').add(vehicleData);
  }

  Future<void> updateVehicle(Vehicle vehicle) async {
    await _firestore
        .collection('vehicles')
        .doc(vehicle.id)
        .update(vehicle.toFirestore());
  }

  Future<void> deleteVehicle(String id) async {
    await _firestore.collection('vehicles').doc(id).delete();
  }
}