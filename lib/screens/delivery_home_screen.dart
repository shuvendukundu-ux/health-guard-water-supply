import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class DeliveryHomeScreen extends StatefulWidget {
  final String deliveryBoyId;
  final String deliveryBoyName;

  const DeliveryHomeScreen({
    Key? key,
    required this.deliveryBoyId,
    required this.deliveryBoyName,
  }) : super(key: key);

  @override
  State<DeliveryHomeScreen> createState() => _DeliveryHomeScreenState();
}

class _DeliveryHomeScreenState extends State<DeliveryHomeScreen> {

  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  final TextEditingController paymentController =
  TextEditingController(text: "0");

  String paymentMethod = "Cash";

  @override
  void dispose() {
    paymentController.dispose();
    super.dispose();
  }

  Future<void> showPaymentDialog({
    required String orderId,
    required String customerId,
    required int amount,
    required int emptyJar,
  }) async {

    paymentController.text = "0";
    paymentMethod = "Cash";

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {

        return StatefulBuilder(
          builder: (context, setDialogState) {

            return AlertDialog(

              title: const Text("Payment Collection"),

              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [

                    Text(
                      "Bill Amount : ₹$amount",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),

                    const SizedBox(height: 20),

                    TextField(
                      controller: paymentController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Collected Amount",
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 15),

                    DropdownButtonFormField<String>(
                      value: paymentMethod,
                      decoration: const InputDecoration(
                        labelText: "Payment Method",
                        border: OutlineInputBorder(),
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
                          child: Text("Bank"),
                        ),

                      ],
                      onChanged: (value) {
                        setDialogState(() {
                          paymentMethod = value!;
                        });
                      },
                    ),

                    const SizedBox(height: 20),
                    Row(
                      children: [

                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: const Text("Cancel"),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {

                              final paid = int.tryParse(
                                  paymentController.text) ??
                                  0;

                              final due = amount - paid;

                              final customerRef = firestore
                                  .collection("customers")
                                  .doc(customerId);

                              final customer =
                              await customerRef.get();

                              if (customer.exists) {

                                final data = customer.data()!;

                                final previousDue =
                                (data["previousDue"] ?? 0);

                                final jarBalance =
                                (data["emptyJarBalance"] ?? 0);

                                await customerRef.update({

                                  "previousDue":
                                  previousDue + due,

                                  "emptyJarBalance":
                                  jarBalance + emptyJar,

                                });
                              }

                              if (paid > 0) {

                                await firestore
                                    .collection("payments")
                                    .add({

                                  "customerId": customerId,

                                  "orderId": orderId,

                                  "amount": paid,

                                  "paymentMethod":
                                  paymentMethod,

                                  "date":
                                  Timestamp.now(),

                                  "collectedBy":
                                  widget.deliveryBoyName,

                                });
                              }

                              await firestore
                                  .collection("orders")
                                  .doc(orderId)
                                  .update({

                                "status": "Delivered",

                                "paid": paid,

                                "due": due,

                                "paymentMethod":
                                paymentMethod,

                                "deliveredAt":
                                Timestamp.now(),

                              });

                              if (!mounted) return;

                              Navigator.pop(context);

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(

                                const SnackBar(
                                  content: Text(
                                    "Order Delivered Successfully",
                                  ),
                                ),
                              );
                            },
                            child: const Text("SAVE"),
                          ),
                        ),
                      ],
                    ),

                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Welcome ${widget.deliveryBoyName}"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: firestore
            .collection("orders")
            .where(
          "deliveryBoyId",
          isEqualTo: widget.deliveryBoyId,
        )
            .where(
          "status",
          isEqualTo: "Pending",
        )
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

          if (orders.isEmpty) {
            return const Center(
              child: Text(
                "No Pending Orders",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {

              final order = orders[index];

              return Card(
                margin: const EdgeInsets.all(10),
                elevation: 5,

                child: Padding(
                  padding: const EdgeInsets.all(15),

                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [

                      Text(
                        order["customerName"] ?? "",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      Text(
                        "Product : ${order["productName"]}",
                      ),

                      Text(
                        "Quantity : ${order["quantity"]}",
                      ),

                      Text(
                        "Rate : ₹${order["rate"]}",
                      ),

                      Text(
                        "Amount : ₹${order["amount"]}",
                      ),

                      Text(
                        "Due : ₹${order["due"]}",
                      ),

                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.check_circle),
                          label: const Text(
                            "MARK AS DELIVERED",
                            style: TextStyle(fontSize: 16),
                          ),
                          onPressed: () {

                            showPaymentDialog(
                              orderId: order.id,
                              customerId: order["customerId"],
                              amount:
                              (order["amount"] as num).toInt(),
                              emptyJar:
                              (order["emptyJar"] ?? 0) as int,
                            );

                          },
                        ),
                      ),

                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}