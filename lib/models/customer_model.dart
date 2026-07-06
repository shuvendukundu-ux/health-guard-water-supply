class Customer {
  final String id;
  final String name;
  final String phone;
  final String address;

  final double previousDue;

  // Product-wise Rate
  final double jar20Rate;
  final double bottle1Rate;
  final double bottle2Rate;
  final double bottle500Rate;
  final double dispenserRate;

  final int emptyJarBalance;

  Customer({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.previousDue,
    required this.jar20Rate,
    required this.bottle1Rate,
    required this.bottle2Rate,
    required this.bottle500Rate,
    required this.dispenserRate,
    required this.emptyJarBalance,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'phone': phone,
      'address': address,
      'previousDue': previousDue,
      'jar20Rate': jar20Rate,
      'bottle1Rate': bottle1Rate,
      'bottle2Rate': bottle2Rate,
      'bottle500Rate': bottle500Rate,
      'dispenserRate': dispenserRate,
      'emptyJarBalance': emptyJarBalance,
    };
  }

  factory Customer.fromMap(String id, Map<String, dynamic> map) {
    return Customer(
      id: id,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      previousDue: (map['previousDue'] ?? 0).toDouble(),

      jar20Rate: (map['jar20Rate'] ?? 50).toDouble(),
      bottle1Rate: (map['bottle1Rate'] ?? 20).toDouble(),
      bottle2Rate: (map['bottle2Rate'] ?? 35).toDouble(),
      bottle500Rate: (map['bottle500Rate'] ?? 10).toDouble(),
      dispenserRate: (map['dispenserRate'] ?? 0).toDouble(),

      emptyJarBalance: map['emptyJarBalance'] ?? 0,
    );
  }
}