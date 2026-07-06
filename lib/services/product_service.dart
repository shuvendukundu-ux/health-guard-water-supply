import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ProductService {
final CollectionReference _productRef =
FirebaseFirestore.instance.collection('products');

Stream<List<Product>> getProducts() {
return _productRef.snapshots().map((snapshot) {
return snapshot.docs.map((doc) {
return Product.fromMap(
doc.id,
doc.data() as Map<String, dynamic>,
);
}).toList();
});
}

Future<void> addProduct(Product product) async {
await _productRef.add(product.toMap());
}

Future<void> updateProduct(Product product) async {
await _productRef.doc(product.id).update(product.toMap());
}
Future<void> deleteProduct(String id) async {
  await _productRef.doc(id).delete();
}

Future<void> addDefaultProducts() async {
  final snapshot = await _productRef.get();

  if (snapshot.docs.isNotEmpty) return;

  final products = [
    Product(
      id: '',
      name: '20L Jar',
      rate: 50,
      stock: 200,
      returnable: true,
    ),
    Product(
      id: '',
      name: '1L Bottle',
      rate: 20,
      stock: 500,
      returnable: false,
    ),
    Product(
      id: '',
      name: '2L Bottle',
      rate: 35,
      stock: 300,
      returnable: false,
    ),
    Product(
      id: '',
      name: '500ml Bottle',
      rate: 10,
      stock: 1000,
      returnable: false,
    ),
    Product(
      id: '',
      name: 'Dispenser',
      rate: 1200,
      stock: 15,
      returnable: true,
    ),
  ];

  for (final product in products) {
    await _productRef.add(product.toMap());
  }
}
}