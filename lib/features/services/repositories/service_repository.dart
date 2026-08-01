import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/service_model.dart';

class ServiceRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<List<Service>> getServicesForVehicle(String vehicleId) {
    return _firestore
        .collection('services')
        .where('vehicleId', isEqualTo: vehicleId)
        .orderBy('dateArrival', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Service.fromFirestore(doc.data(), doc.id))
          .toList();
    });
  }

  Future<void> addService(Service service) async {
    await _firestore.collection('services').add(service.toFirestore());
  }

  // ✅ Update service
  Future<void> updateService(Service service) async {
    await _firestore
        .collection('services')
        .doc(service.id)
        .update(service.toFirestore());
  }

  Future<void> deleteService(String id) async {
    await _firestore.collection('services').doc(id).delete();
  }
  // ─── Delete all services older than 1 year for a specific vehicle ───
  Future<void> deleteOldServices(String vehicleId, DateTime cutoff) async {
    final query = await _firestore
        .collection('services')
        .where('vehicleId', isEqualTo: vehicleId)
        .where('dateArrival', isLessThan: cutoff)
        .get();

    final batch = _firestore.batch();
    for (var doc in query.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }
}