class Vehicle {
  final String id;
  final String carNumber;
  final String ownerName;
  final String customerId;      // ensure non-null (default to '')
  final String? phone;
  final String? make;
  final String? model;
  final int? year;

  Vehicle({
    required this.id,
    required this.carNumber,
    required this.ownerName,
    required this.customerId,
    this.phone,
    this.make,
    this.model,
    this.year,
  });

  factory Vehicle.fromFirestore(Map<String, dynamic> data, String id) {
    return Vehicle(
      id: id,
      carNumber: data['carNumber'] ?? '',
      ownerName: data['ownerName'] ?? '',
      customerId: data['customerId'] ?? '',   // default to empty string
      phone: data['phone'],
      make: data['make'],
      model: data['model'],
      year: data['year'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'carNumber': carNumber,
      'ownerName': ownerName,
      'customerId': customerId,
      'phone': phone,
      'make': make,
      'model': model,
      'year': year,
    };
  }
}