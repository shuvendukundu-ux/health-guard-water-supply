import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../services/product_service.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
final FirebaseFirestore firestore = FirebaseFirestore.instance;

final ProductService productService = ProductService();

List<QueryDocumentSnapshot> customers = [];
List<QueryDocumentSnapshot> deliveryBoys = [];
List<Product> products = [];

String? selectedCustomerId;
String? selectedDeliveryBoyId;

Product? selectedProduct;

String customerName = "";
String deliveryBoyName = "";

final TextEditingController quantityController =
TextEditingController(text: "1");

final TextEditingController rateController =
TextEditingController();

double emptyJarBalance = 0;

bool loading = false;

@override
void initState() {
super.initState();

loadCustomers();
loadDeliveryBoys();
loadProducts();
}

Future<void> loadCustomers() async {
final snapshot =
await firestore.collection("customers").get();

setState(() {
customers = snapshot.docs;
});
}

Future<void> loadDeliveryBoys() async {
final snapshot =
await firestore.collection("delivery_boys").get();

setState(() {
deliveryBoys = snapshot.docs;
});
}

Future<void> loadProducts() async {
productService.getProducts().listen((list) {
setState(() {
products = list;

if (products.isNotEmpty &&
selectedProduct == null) {
selectedProduct = products.firstWhere(
(e) => e.name == "20L Jar",
orElse: () => products.first,
);
}
});
});
}

void updateRate(
Map<String, dynamic> customerData) {
if (selectedProduct == null) return;

switch (selectedProduct!.name) {
case "20L Jar":
rateController.text =
(customerData["jar20Rate"] ?? 50)
.toString();
break;

case "1L Bottle":
rateController.text =
(customerData["bottle1Rate"] ?? 20)
.toString();
break;

case "2L Bottle":
rateController.text =
(customerData["bottle2Rate"] ?? 35)
.toString();
break;

case "500ml Bottle":
rateController.text =
(customerData["bottle500Rate"] ?? 10)
.toString();
break;

case "Dispenser":
rateController.text =
(customerData["dispenserRate"] ?? 0)
.toString();
break;
}

setState(() {});
}

Future<void> selectCustomer(
String? customerId) async {
if (customerId == null) return;

final customer =
customers.firstWhere((e) => e.id == customerId);

final data =
customer.data() as Map<String, dynamic>;

selectedCustomerId = customerId;

customerName = data["name"] ?? "";

emptyJarBalance =
(data["emptyJarBalance"] ?? 0)
.toDouble();

updateRate(data);

setState(() {});
}
double get totalAmount {
final qty =
int.tryParse(quantityController.text) ?? 0;

final rate =
double.tryParse(rateController.text) ?? 0;

return qty * rate;
}

@override
void dispose() {
quantityController.dispose();
rateController.dispose();
super.dispose();
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(
title: const Text("New Order"),
backgroundColor: Colors.blue,
foregroundColor: Colors.white,
),
body: Padding(
padding: const EdgeInsets.all(16),
child: ListView(
children: [

DropdownButtonFormField<String>(
value: selectedCustomerId,
decoration: const InputDecoration(
labelText: "Select Customer",
border: OutlineInputBorder(),
),
items: customers.map((customer) {
final data =
customer.data() as Map<String, dynamic>;

return DropdownMenuItem(
value: customer.id,
child: Text(data["name"] ?? ""),
);
}).toList(),
onChanged: selectCustomer,
),

const SizedBox(height: 16),

DropdownButtonFormField<Product>(
value: selectedProduct,
decoration: const InputDecoration(
labelText: "Select Product",
border: OutlineInputBorder(),
),
items: products.map((product) {
return DropdownMenuItem<Product>(
value: product,
child: Text(product.name),
);
}).toList(),
onChanged: (product) {
if (product == null) return;

selectedProduct = product;

if (selectedCustomerId != null) {
final customer = customers.firstWhere(
(e) => e.id == selectedCustomerId,
);

updateRate(
customer.data()
as Map<String, dynamic>,
);
}

setState(() {});
},
),

const SizedBox(height: 16),

TextField(
controller: rateController,
keyboardType: TextInputType.number,
decoration: const InputDecoration(
labelText: "Rate",
border: OutlineInputBorder(),
),
onChanged: (_) => setState(() {}),
),

const SizedBox(height: 16),

Text(
"Empty Jar Balance : ${emptyJarBalance.toInt()}",
style: const TextStyle(
fontSize: 18,
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 16),

TextField(
controller: quantityController,
keyboardType: TextInputType.number,
decoration: const InputDecoration(
labelText: "Quantity",
border: OutlineInputBorder(),
),
onChanged: (_) => setState(() {}),
),

const SizedBox(height: 20),
  DropdownButtonFormField<String>(
    value: selectedDeliveryBoyId,
    decoration: const InputDecoration(
      labelText: "Assign Delivery Boy",
      border: OutlineInputBorder(),
    ),
    items: deliveryBoys.map((boy) {
      final data =
      boy.data() as Map<String, dynamic>;

      return DropdownMenuItem<String>(
        value: boy.id,
        child: Text(data["name"] ?? ""),
      );
    }).toList(),
    onChanged: (value) {
      selectedDeliveryBoyId = value;

      if (value != null) {
        final boy = deliveryBoys.firstWhere(
              (e) => e.id == value,
        );

        deliveryBoyName =
            (boy.data() as Map<String, dynamic>)["name"] ?? "";
      }

      setState(() {});
    },
  ),

  const SizedBox(height: 25),

  Text(
    "Total Amount : ₹${totalAmount.toStringAsFixed(2)}",
    style: const TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.bold,
      color: Colors.green,
    ),
  ),

  const SizedBox(height: 30),

  SizedBox(
    height: 55,
    child: ElevatedButton(
      onPressed: loading
          ? null
          : () async {
        if (selectedCustomerId == null ||
            selectedProduct == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "Please select customer and product",
              ),
            ),
          );
          return;
        }

        setState(() {
          loading = true;
        });

        final qty = int.tryParse(
            quantityController.text) ??
            0;

        final rate = double.tryParse(
            rateController.text) ??
            0;

        await firestore
            .collection("orders")
            .add({
          "customerId":
          selectedCustomerId,
          "customerName":
          customerName,
          "productId":
          selectedProduct!.id,
          "productName":
          selectedProduct!.name,
          "quantity": qty,
          "rate": rate,
          "amount": qty * rate,

          "returnable": selectedProduct!.returnable,
          "emptyJar": selectedProduct!.name == "20L Jar" ? qty : 0,

          "deliveryBoyId":
          selectedDeliveryBoyId ?? "",
          "deliveryBoyName":
          deliveryBoyName,
          "status": "Pending",
          "paid": 0,
          "due": qty * rate,
          "date": Timestamp.now(),
        });

        ScaffoldMessenger.of(context)
            .showSnackBar(
          const SnackBar(
            content: Text(
                "Order Saved Successfully"),
          ),
        );

        setState(() {
          loading = false;

          selectedCustomerId = null;
          selectedDeliveryBoyId = null;

          customerName = "";
          deliveryBoyName = "";

          quantityController.text = "1";
          rateController.clear();

          emptyJarBalance = 0;

          if (products.isNotEmpty) {
            selectedProduct = products.firstWhere(
                  (e) => e.name == "20L Jar",
              orElse: () => products.first,
            );
          }
        });
      },
      child: loading
          ? const CircularProgressIndicator(
        color: Colors.white,
      )
          : const Text(
        "SAVE ORDER",
        style: TextStyle(
          fontSize: 18,
        ),
      ),
    ),
  ),
],
),
),
);
}
}