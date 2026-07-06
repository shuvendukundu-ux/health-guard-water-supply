class Product {
  final String id;
  final String name;
  final double rate;
  final int stock;
  final bool returnable;

  Product({
    required this.id,
    required this.name,
    required this.rate,
    required this.stock,
    required this.returnable,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'rate': rate,
      'stock': stock,
      'returnable': returnable,
    };
  }

  factory Product.fromMap(String id, Map<String, dynamic> map) {
    return Product(
      id: id,
      name: map['name'] ?? '',
      rate: (map['rate'] ?? 0).toDouble(),
      stock: map['stock'] ?? 0,
      returnable: map['returnable'] ?? false,
    );
  }
}