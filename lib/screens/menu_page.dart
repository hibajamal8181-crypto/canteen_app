import 'package:flutter/material.dart';
import 'cart_page.dart';

class MenuPage extends StatelessWidget {
  final List<String> foodItems = [
    "Burger - ₹60",
    "Sandwich - ₹40",
    "Samosa - ₹15",
    "Tea - ₹10",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Canteen Menu")),
      body: ListView.builder(
        itemCount: foodItems.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(foodItems[index]),
            trailing: ElevatedButton(
              child: Text("Add"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CartPage()),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
