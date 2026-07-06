import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class CustomerLedgerScreen extends StatelessWidget {
final String customerId;
final String customerName;

const CustomerLedgerScreen({
super.key,
required this.customerId,
required this.customerName,
});

@override
Widget build(BuildContext context) {
double totalAmount = 0;
double totalPaid = 0;
double totalDue = 0;

return Scaffold(
appBar: AppBar(
title: Text("$customerName Ledger"),
backgroundColor: Colors.blue,
foregroundColor: Colors.white,
),
body: StreamBuilder<QuerySnapshot>(
stream: FirebaseFirestore.instance
.collection("orders")
.where("customerId", isEqualTo: customerId)
.orderBy("date", descending: true)
.snapshots(),
builder: (context, snapshot) {
if (snapshot.hasError) {
return const Center(
child: Text("Something went wrong"),
);
}

if (!snapshot.hasData) {
return const Center(
child: CircularProgressIndicator(),
);
}

final orders = snapshot.data!.docs;

totalAmount = 0;
totalPaid = 0;
totalDue = 0;

for (var doc in orders) {
final data = doc.data() as Map<String, dynamic>;

totalAmount +=
(data["amount"] ?? 0).toDouble();

totalPaid +=
(data["paid"] ?? 0).toDouble();

totalDue +=
(data["due"] ?? 0).toDouble();
}

if (orders.isEmpty) {
return const Center(
child: Text("No Ledger Found"),
);
}

return ListView(
children: [

Card(
margin: const EdgeInsets.all(10),
elevation: 4,
child: Padding(
padding: const EdgeInsets.all(15),
child: Column(
crossAxisAlignment:
CrossAxisAlignment.start,
children: [

const Text(
"Customer Summary",
style: TextStyle(
fontSize: 20,
fontWeight: FontWeight.bold,
),
),

const Divider(),

Text(
"Total Order Amount : ₹${totalAmount.toStringAsFixed(2)}",
),

Text(
"Total Paid : ₹${totalPaid.toStringAsFixed(2)}",
),

Text(
"Total Due : ₹${totalDue.toStringAsFixed(2)}",
style: const TextStyle(
color: Colors.red,
fontWeight: FontWeight.bold,
),
),

Text(
"Total Orders : ${orders.length}",
),
],
),
),
),

ListView.builder(
shrinkWrap: true,
physics:
const NeverScrollableScrollPhysics(),
itemCount: orders.length,
itemBuilder: (context, index) {

final order =
orders[index].data()
as Map<String, dynamic>;
return Card(
  margin: const EdgeInsets.symmetric(
    horizontal: 10,
    vertical: 6,
  ),
  elevation: 3,
  child: Padding(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [

        Text(
          order["productName"] ?? "",
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        Text(
          "Quantity : ${order["quantity"]}",
        ),

        Text(
          "Rate : ₹${order["rate"]}",
        ),

        Text(
          "Amount : ₹${order["amount"]}",
        ),

        const Divider(),

        Text(
          "Paid : ₹${order["paid"] ?? 0}",
          style: const TextStyle(
            color: Colors.green,
            fontWeight: FontWeight.bold,
          ),
        ),

        Text(
          "Due : ₹${order["due"] ?? 0}",
          style: const TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),

        Text(
          "Payment Method : ${order["paymentMethod"] ?? "Cash"}",
        ),

        Text(
          "Status : ${order["status"]}",
          style: TextStyle(
            color: order["status"] ==
                "Delivered"
                ? Colors.green
                : Colors.orange,
            fontWeight:
            FontWeight.bold,
          ),
        ),

        if (order["date"] != null)
          Text(
            "Date : ${((order["date"] as Timestamp).toDate()).toString().substring(0, 16)}",
          ),
      ],
    ),
  ),
);
},
),
],
);
},
),
);
}
}