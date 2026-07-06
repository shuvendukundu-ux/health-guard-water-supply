import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'invoice_screen.dart';

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
final FirebaseFirestore firestore = FirebaseFirestore.instance;

List<QueryDocumentSnapshot> customers = [];
List<QueryDocumentSnapshot> pendingOrders = [];

String? selectedCustomerId;
String? selectedOrderId;

String customerName = "";

double currentDue = 0;
double todayCollection = 0;
double totalCollection = 0;

final amountController = TextEditingController();
final noteController = TextEditingController();

final searchController = TextEditingController();

String paymentMethod = "Cash";

bool loading = false;

@override
void initState() {
super.initState();

loadCustomers();
loadSummary();
}

Future<void> loadCustomers() async {
final snapshot =
await firestore.collection("customers").get();

setState(() {
customers = snapshot.docs;
});
}

Future<void> loadSummary() async {
final paymentSnapshot =
await firestore.collection("payments").get();

double total = 0;
double today = 0;

final now = DateTime.now();

for (var doc in paymentSnapshot.docs) {
final data = doc.data();

total +=
(data["amount"] ?? 0).toDouble();

if (data["date"] != null) {
final d =
(data["date"] as Timestamp).toDate();

if (d.year == now.year &&
d.month == now.month &&
d.day == now.day) {
today +=
(data["amount"] ?? 0).toDouble();
}
}
}

setState(() {
totalCollection = total;
todayCollection = today;
});
}

Future<void> selectCustomer(String? id) async {
if (id == null) return;

final customer =
customers.firstWhere((e) => e.id == id);

final data =
customer.data() as Map<String, dynamic>;

selectedCustomerId = id;

customerName =
data["name"] ?? "";

currentDue =
(data["previousDue"] ?? 0).toDouble();

final orders = await firestore
.collection("orders")
.where("customerId", isEqualTo: id)
.where("status", isEqualTo: "Pending")
.get();

setState(() {
pendingOrders = orders.docs;
selectedOrderId = null;
});
}

@override
void dispose() {
amountController.dispose();
noteController.dispose();
searchController.dispose();
super.dispose();
}

@override
Widget build(BuildContext context) {

return Scaffold(

appBar: AppBar(
title: const Text(
"Payment Collection",
),
backgroundColor: Colors.blue,
foregroundColor: Colors.white,
),

body: Padding(

padding: const EdgeInsets.all(16),

child: ListView(

children: [

Card(
elevation: 5,
child: Padding(
padding:
const EdgeInsets.all(15),

child: Column(

children: [

Row(

mainAxisAlignment:
MainAxisAlignment.spaceBetween,

children: [

Column(
children: [

const Text(
"Today's Collection",
),

Text(
"₹${todayCollection.toStringAsFixed(2)}",
style:
const TextStyle(
fontSize: 20,
fontWeight:
FontWeight.bold,
color: Colors.green,
),
),

],
),

Column(

children: [

const Text(
"Total Collection",
),

Text(
"₹${totalCollection.toStringAsFixed(2)}",
style:
const TextStyle(
fontSize: 20,
fontWeight:
FontWeight.bold,
color: Colors.blue,
),
),

],
),

],
),

],
),
),
),

const SizedBox(height: 20),

DropdownButtonFormField<String>(

value: selectedCustomerId,

decoration:
const InputDecoration(

labelText:
"Select Customer",

border:
OutlineInputBorder(),
),

items:
customers.map((customer) {

final data = customer.data()
as Map<String, dynamic>;

return DropdownMenuItem(

value: customer.id,

child: Text(
data["name"] ?? "",
),
);

}).toList(),

onChanged: selectCustomer,
),

const SizedBox(height: 20),

DropdownButtonFormField<String>(

value: selectedOrderId,

decoration:
const InputDecoration(

labelText:
"Select Pending Order",

border:
OutlineInputBorder(),
),

items:
pendingOrders.map((order) {

final data = order.data()
as Map<String, dynamic>;

return DropdownMenuItem(

value: order.id,

child: Text(
"${data["productName"]}  |  ₹${data["amount"]}",
),
);

}).toList(),

onChanged: (value) {

setState(() {

selectedOrderId = value;

});

},

),

const SizedBox(height: 20),

Card(

color: Colors.orange.shade100,

child: Padding(

padding:
const EdgeInsets.all(15),

child: Text(

"Current Due : ₹${currentDue.toStringAsFixed(2)}",

style: const TextStyle(

fontSize: 22,

fontWeight:
FontWeight.bold,

),
),
),
),

const SizedBox(height: 20),
TextField(
controller: amountController,
keyboardType: TextInputType.number,
decoration: const InputDecoration(
labelText: "Amount Received",
border: OutlineInputBorder(),
prefixIcon: Icon(Icons.currency_rupee),
),
),

const SizedBox(height: 20),

DropdownButtonFormField<String>(
value: paymentMethod,
decoration: const InputDecoration(
labelText: "Payment Method",
border: OutlineInputBorder(),
prefixIcon: Icon(Icons.payments),
),
items: const [
DropdownMenuItem(
value: "Cash",
child: Text("Cash"),
),
DropdownMenuItem(
value: "UPI",
child: Text("UPI"),
),
DropdownMenuItem(
value: "Bank",
child: Text("Bank Transfer"),
),
],
onChanged: (value) {
setState(() {
paymentMethod = value!;
});
},
),

const SizedBox(height: 20),

TextField(
controller: noteController,
maxLines: 3,
decoration: const InputDecoration(
labelText: "Note (Optional)",
border: OutlineInputBorder(),
prefixIcon: Icon(Icons.note),
),
),

const SizedBox(height: 30),

SizedBox(
height: 55,
child: ElevatedButton.icon(
icon: const Icon(Icons.save),
label: loading
? const Text("Saving...")
: const Text(
"SAVE PAYMENT",
style: TextStyle(fontSize: 18),
),
onPressed: loading
? null
: () async {
if (selectedCustomerId == null) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content:
Text("Please select customer"),
),
);
return;
}

if (selectedOrderId == null) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
content: Text(
"Please select pending order"),
),
);
return;
}

final amount =
double.tryParse(
amountController.text) ??
0;

if (amount <= 0) {
ScaffoldMessenger.of(context)
.showSnackBar(
const SnackBar(
content: Text(
"Enter valid amount"),
),
);
return;
}

setState(() {
loading = true;
});

await firestore
.collection("payments")
.add({
"orderId": selectedOrderId,
"customerId":
selectedCustomerId,
"customerName":
customerName,
"amount": amount,
"paymentMethod":
paymentMethod,
"note": noteController.text
.trim(),
"date":
Timestamp.now(),
"collectedBy":
"Admin",
});

double newDue =
currentDue - amount;

if (newDue < 0) {
newDue = 0;
}

await firestore
.collection("customers")
.doc(selectedCustomerId)
.update({
"previousDue": newDue,
});

setState(() {
loading = false;
currentDue = newDue;

amountController.clear();
noteController.clear();
});

await loadSummary();

if (!context.mounted) return;

ScaffoldMessenger.of(context)
.showSnackBar(
const SnackBar(
content: Text(
"Payment Saved Successfully",
),
),
);
},
),
),

const SizedBox(height: 30),

const Divider(),

const SizedBox(height: 10),

const Text(
"Payment History",
style: TextStyle(
fontSize: 20,
fontWeight: FontWeight.bold,
),
),

const SizedBox(height: 10),
StreamBuilder<QuerySnapshot>(
stream: firestore
.collection("payments")
.orderBy("date", descending: true)
.snapshots(),
builder: (context, snapshot) {
if (!snapshot.hasData) {
return const Center(
child: CircularProgressIndicator(),
);
}

var payments = snapshot.data!.docs;

if (searchController.text.isNotEmpty) {
payments = payments.where((doc) {
final data =
doc.data() as Map<String, dynamic>;

final name =
(data["customerName"] ?? "")
.toString()
.toLowerCase();

return name.contains(
searchController.text.toLowerCase(),
);
}).toList();
}

if (payments.isEmpty) {
return const Padding(
padding: EdgeInsets.all(20),
child: Center(
child: Text("No Payments Found"),
),
);
}

return ListView.builder(
shrinkWrap: true,
physics:
const NeverScrollableScrollPhysics(),
itemCount: payments.length,
itemBuilder: (context, index) {
final payment =
payments[index].data()
as Map<String, dynamic>;

return Card(
margin: const EdgeInsets.symmetric(
vertical: 6,
),
child: ListTile(
leading: const CircleAvatar(
child: Icon(Icons.payments),
),
title: Text(
payment["customerName"] ?? "",
),
subtitle: Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [
Text(
"Amount : ₹${payment["amount"]}"),
Text(
"Method : ${payment["paymentMethod"]}"),
Text(
"Collected By : ${payment["collectedBy"] ?? "Admin"}"),
],
),