import 'package:flutter/material.dart';
import 'history_page.dart';
import '../services/api_service.dart';
import 'payment_service.dart';   // ← ADDED
import 'dart:async';

class UserHomePage extends StatefulWidget {

  final int userId;

  UserHomePage(this.userId);

  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {

  Map<int, int> cartQty = {};
  List menuItems = [];

  late Timer timer;

  @override
  void initState() {
    super.initState();
    loadMenu();

    timer = Timer.periodic(
      Duration(seconds: 3),
      (timer) => loadMenu(),
    );
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  void loadMenu() async {
    var data = await getProducts();
    setState(() {
      menuItems = data;
    });
  }

  // ---------------- CART ITEMS ----------------

  List<Map<String, dynamic>> get cartItems {

    List<Map<String, dynamic>> items = [];

    cartQty.forEach((index, qty) {
      if (qty > 0) {
        items.add({
          "name": menuItems[index]["name"],
          "price": menuItems[index]["price"],
          "qty": qty
        });
      }
    });

    return items;
  }

  @override
  Widget build(BuildContext context) {

    int totalItems = cartItems.fold(
        0, (sum, item) => sum + (item["qty"] as int));

    int totalPrice = cartItems.fold(
        0,
        (sum, item) =>
            sum + (item["price"] as int) * (item["qty"] as int));

    return Scaffold(

      appBar: AppBar(
        title: Text("QuickBite Menu"),
        backgroundColor: Colors.orange,

        actions: [

          IconButton(
            icon: Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => HistoryPage(widget.userId),
                ),
              );
            },
          ),

          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: Text("Logout"),
                  actions: [
                    TextButton(
                      child: Text("Cancel"),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                    TextButton(
                      child: Text("Logout"),
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                    )
                  ],
                ),
              );
            },
          ),

        ],
      ),

      // ---------------- MENU LIST ----------------

      body: ListView.builder(

        itemCount: menuItems.length,

        itemBuilder: (context, index) {

          var item = menuItems[index];
          int qty = cartQty[index] ?? 0;

          return Card(

            margin: EdgeInsets.all(10),

            child: ListTile(

              title: Text(
                item["name"],
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("₹ ${item["price"]}"),
                  Text(
                    "Available: ${item["quantity"]}",
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [

                  IconButton(
                    icon: Icon(Icons.remove),
                    onPressed: () {
                      if (qty > 0) {
                        setState(() {
                          cartQty[index] = qty - 1;
                        });
                      }
                    },
                  ),

                  Text(qty.toString()),

                  IconButton(
                    icon: Icon(Icons.add),
                    onPressed: () {
                      if (qty < item["quantity"]) {
                        setState(() {
                          cartQty[index] = qty + 1;
                        });
                      }
                    },
                  ),

                ],
              ),

            ),
          );
        },
      ),

      // ---------------- BOTTOM CART ----------------

      bottomNavigationBar: cartItems.isNotEmpty
          ? Container(

              padding: EdgeInsets.all(15),
              color: Colors.green,

              child: InkWell(

                onTap: () {

                  showDialog(

                    context: context,

                    builder: (_) => AlertDialog(

                      title: Text("Confirm Payment"),
                      content: Text("Total Amount: ₹$totalPrice"),

                      actions: [

                        TextButton(

                          child: Text("Pay"),

                          onPressed: () async {

                            Navigator.pop(context);

                            List<String> items = [];

                            cartItems.forEach((item) {
                              items.add(
                                  "${item["name"]} x ${item["qty"]}");
                            });

                            String itemsString = items.join(", ");

                            // ── STEP 1: Place order in Django ──
                            final order = await placeOrder(
                              widget.userId,
                              itemsString,
                              totalPrice,
                            );

                            // ── STEP 2: Open Razorpay ──
                            if (order != null && order['id'] != null) {
                              final paymentService = PaymentService();
                              await paymentService.startPayment(
                                amount: totalPrice.toDouble(),
                                orderId: order['id'],
                                userName: "User",
                                context: context,
                              );
                              paymentService.dispose();
                            }

                            cartQty.clear();
                            loadMenu();

                          },

                        )

                      ],

                    ),

                  );

                },

                child: Row(

                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [

                    Text(
                      "$totalItems Items",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),

                    Text(
                      "Pay ₹$totalPrice",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                  ],

                ),

              ),

            )
          : null,

    );

  }
}