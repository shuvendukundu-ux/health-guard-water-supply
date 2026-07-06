import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DeliveryBoyScreen extends StatefulWidget {
  const DeliveryBoyScreen({super.key});

  @override
  State<DeliveryBoyScreen> createState() => _DeliveryBoyScreenState();
}

class _DeliveryBoyScreenState extends State<DeliveryBoyScreen> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  bool loading = false;

  Future<void> saveDeliveryBoy() async {
    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Name and Phone are required"),
        ),
      );
      return;
    }

    setState(() {
      loading = true;
    });

    await firestore.collection("delivery_boys").add({
      "name": nameController.text.trim(),
      "phone": phoneController.text.trim(),
      "address": addressController.text.trim(),
      "active": true,
      "createdAt": FieldValue.serverTimestamp(),
    });

    nameController.clear();
    phoneController.clear();
    addressController.clear();

    setState(() {
      loading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Delivery Boy Added Successfully"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Delivery Boys"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
body: Padding(
padding: const EdgeInsets.all(16),
child: Column(
children: [
TextField(
controller: nameController,
decoration: const InputDecoration(
labelText: "Name",
border: OutlineInputBorder(),
),
),

const SizedBox(height: 10),

TextField(
controller: phoneController,
keyboardType: TextInputType.phone,
decoration: const InputDecoration(
labelText: "Phone",
border: OutlineInputBorder(),
),
),

const SizedBox(height: 10),

TextField(
controller: addressController,
decoration: const InputDecoration(
labelText: "Address",
border: OutlineInputBorder(),
),
),

const SizedBox(height: 15),

SizedBox(
width: double.infinity,
height: 50,
child: ElevatedButton(
onPressed: loading ? null : saveDeliveryBoy,
child: loading
? const CircularProgressIndicator()
: const Text("SAVE DELIVERY BOY"),
),
),

const SizedBox(height: 20),

const Divider(),

const Text(
"Delivery Boy List",
style: TextStyle(
fontSize: 18,
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 10),

Expanded(
child: StreamBuilder<QuerySnapshot>(
stream: firestore.collection("delivery_boys").snapshots(),
builder: (context, snapshot) {
if (snapshot.hasError) {
return const Center(child: Text("Something went wrong"));
}

if (!snapshot.hasData) {
return const Center(
child: CircularProgressIndicator(),
);
}

final docs = snapshot.data!.docs;

if (docs.isEmpty) {
return const Center(
child: Text("No Delivery Boy Found"),
);
}

return ListView.builder(
itemCount: docs.length,
itemBuilder: (context, index) {
final data =
docs[index].data() as Map<String, dynamic>;

return Card(
child: ListTile(
leading: const CircleAvatar(
child: Icon(Icons.delivery_dining),
),
title: Text(data["name"] ?? ""),
subtitle: Text(data["phone"] ?? ""),
),
);
},
);
},
),
),
],
),
),