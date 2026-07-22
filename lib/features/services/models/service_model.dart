import 'package:cloud_firestore/cloud_firestore.dart';

class Service {
  final String id;
  final String vehicleId;
  final DateTime dateArrival;
  final DateTime? dateDeparture;
  final String workDone;
  final List<Part> parts;
  final double labourCharges;
  final double total;
  final String? remarks;
  final List<String> imageUrls;

  Service({
    required this.id,
    required this.vehicleId,
    required this.dateArrival,
    this.dateDeparture,
    required this.workDone,
    required this.parts,
    required this.labourCharges,
    required this.total,
    this.remarks,
    this.imageUrls = const [],
  });

  factory Service.fromFirestore(Map<String, dynamic> data, String id) {
    return Service(
      id: id,
      vehicleId: data['vehicleId'] ?? '',
      dateArrival: (data['dateArrival'] as Timestamp).toDate(),
      dateDeparture: (data['dateDeparture'] as Timestamp?)?.toDate(),
      workDone: data['workDone'] ?? '',
      parts: (data['parts'] as List<dynamic>?)
              ?.map((p) => Part.fromMap(p as Map<String, dynamic>))
              .toList() ??
          [],
      labourCharges: (data['labourCharges'] ?? 0.0).toDouble(),
      total: (data['total'] ?? 0.0).toDouble(),
      remarks: data['remarks'],
      imageUrls: (data['imageUrls'] as List<dynamic>?)?.cast<String>() ?? [],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'vehicleId': vehicleId,
      'dateArrival': Timestamp.fromDate(dateArrival),
      'dateDeparture': dateDeparture != null ? Timestamp.fromDate(dateDeparture!) : null,
      'workDone': workDone,
      'parts': parts.map((p) => p.toMap()).toList(),
      'labourCharges': labourCharges,
      'total': total,
      'remarks': remarks,
      'imageUrls': imageUrls,
    };
  }
}

class Part {
  final String name;
  final int quantity;
  final double price;

  Part({required this.name, required this.quantity, required this.price});

  factory Part.fromMap(Map<String, dynamic> map) {
    return Part(
      name: map['name'] ?? '',
      quantity: (map['quantity'] ?? 0).toInt(),
      price: (map['price'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'price': price,
    };
  }
}