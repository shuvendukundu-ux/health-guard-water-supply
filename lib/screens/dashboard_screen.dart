import 'package:flutter/material.dart';

import 'customer_screen.dart';
import 'order_screen.dart';
import 'delivery_login_screen.dart';
import 'collection_screen.dart';
import 'product_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> menuItems = [
      {"title": "Customers", "icon": Icons.people},
      {"title": "Orders", "icon": Icons.shopping_cart},
      {"title": "Delivery", "icon": Icons.local_shipping},
      {"title": "Products", "icon": Icons.inventory_2},
      {"title": "Due Customers", "icon": Icons.money_off},
      {"title": "Collections", "icon": Icons.payments},
      {"title": "Reports", "icon": Icons.bar_chart},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Health Guard Water Supply"),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: menuItems.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemBuilder: (context, index) {
          return Card(
            elevation: 5,
            child: InkWell(
              onTap: () {
                switch (menuItems[index]["title"]) {
                  case "Customers":
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CustomerScreen(),
                      ),
                    );
                    break;

                  case "Orders":
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const OrderScreen(),
                      ),
                    );
                    break;

                  case "Delivery":
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DeliveryLoginScreen(),
                      ),
                    );
                    break;

                  case "Collections":
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CollectionScreen(),
                      ),
                    );
                    break;

                  case "Products":
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProductScreen(),
                      ),
                    );
                    break;

                  default:
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "${menuItems[index]["title"]} feature coming soon",
                        ),
                      ),
                    );
                }
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    menuItems[index]["icon"] as IconData,
                    size: 50,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    menuItems[index]["title"] as String,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}