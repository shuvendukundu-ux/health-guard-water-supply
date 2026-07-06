class DeliveryBoy {
  final String id;
  final String name;
  final String phone;
  final String address;
  final bool active;

  DeliveryBoy({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    this.active = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'address': address,
      'active': active,
    };
  }

  factory DeliveryBoy.fromMap(String id, Map<String, dynamic> map) {
    return DeliveryBoy(
      id: id,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      active: map['active'] ?? true,
    );
  }
}