import 'package:flutter/material.dart';
import '../models/customer_model.dart';

class LedgerScreen extends StatelessWidget {
  final Customer customer;

  const LedgerScreen({
    super.key,
    required this.customer,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${customer.name} Ledger"),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: Text(
                customer.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              subtitle: Text(
                "${customer.phone}\n${customer.address}",
              ),
            ),
          ),

          const SizedBox(height: 15),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.currency_rupee),
                  title: const Text("Previous Due"),
                  trailing: Text(
                    "₹${customer.previousDue.toStringAsFixed(2)}",
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.local_drink),
                  title: const Text("Empty Jar Balance"),
                  trailing: Text(
                    customer.emptyJarBalance.toString(),
                    style: const TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.water_drop),
                  title: const Text("20L Jar Rate"),
                  trailing: Text(
                    "₹${customer.jar20Rate.toStringAsFixed(2)}",
                  ),
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.local_drink),
                  title: const Text("1L Bottle Rate"),
                  trailing: Text(
                    "₹${customer.bottle1Rate.toStringAsFixed(2)}",
                  ),
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.local_drink),
                  title: const Text("2L Bottle Rate"),
                  trailing: Text(
                    "₹${customer.bottle2Rate.toStringAsFixed(2)}",
                  ),
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.local_drink),
                  title: const Text("500ml Bottle Rate"),
                  trailing: Text(
                    "₹${customer.bottle500Rate.toStringAsFixed(2)}",
                  ),
                ),

                const Divider(height: 1),

                ListTile(
                  leading: const Icon(Icons.water),
                  title: const Text("Dispenser Rate"),
                  trailing: Text(
                    "₹${customer.dispenserRate.toStringAsFixed(2)}",
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            "Transaction History",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Card(
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(Icons.shopping_cart),
                  title: Text("Orders"),
                  subtitle: Text("No Orders Yet"),
                  trailing: Text("₹0"),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.payments),
                  title: Text("Collections"),
                  subtitle: Text("No Collections Yet"),
                  trailing: Text("₹0"),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.local_shipping),
                  title: Text("Jar Movement"),
                  subtitle: Text("No Jar Transactions"),
                  trailing: Text("0"),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Card(
            color: Colors.blue.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    "Current Summary",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    "Current Due : ₹${customer.previousDue.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "Empty Jar Balance : ${customer.emptyJarBalance}",
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}