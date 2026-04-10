import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'payment_service.dart';  // ← ADD THIS

class CartPage extends StatefulWidget {

  final List<Map<String, dynamic>> cartItems;
  final int userId;
  final String userName;  // ← ADD THIS

  CartPage(this.cartItems, this.userId, this.userName);  // ← ADD userName

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {

  late PaymentService _paymentService;  // ← ADD THIS

  @override
  void initState() {
    super.initState();
    _paymentService = PaymentService();  // ← ADD THIS
  }

  @override
  void dispose() {
    _paymentService.dispose();  // ← ADD THIS
    super.dispose();
  }

  int getTotal() {
    int total = 0;
    for (var item in widget.cartItems) {
      total += (item["price"] as int) * (item["qty"] as int);
    }
    return total;
  }

  String getItemsString() {
    List<String> items = [];
    for (var item in widget.cartItems) {
      items.add("${item["name"]} x ${item["qty"]}");
    }
    return items.join(", ");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: Text("Your Cart"),
        backgroundColor: Colors.orange,
      ),

      body: widget.cartItems.isEmpty
          ? Center(child: Text("Cart is Empty"))
          : ListView.builder(
              itemCount: widget.cartItems.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(widget.cartItems[index]["name"]),
                  subtitle: Text(
                    "₹${widget.cartItems[index]["price"]} x ${widget.cartItems[index]["qty"]}",
                  ),
                  trailing: Text(
                    "₹${widget.cartItems[index]["price"] * widget.cartItems[index]["qty"]}",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                );
              },
            ),

      bottomNavigationBar: widget.cartItems.isNotEmpty
          ? Container(
              padding: EdgeInsets.all(15),
              color: Colors.green,
              child: InkWell(
                onTap: () async {

                  // ── STEP 1: Place order in Django first ──
                  final order = await placeOrder(
                    widget.userId,
                    getItemsString(),
                    getTotal(),
                  );

                  // ── STEP 2: Open Razorpay payment ──
                  await _paymentService.startPayment(
                    amount: getTotal().toDouble(),
                    orderId: order['id'],       // Django order ID
                    userName: widget.userName,
                    context: context,
                  );

                  Future.delayed(Duration(seconds: 2), () {
                    Navigator.pop(context, true);
                  });

                },

                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [

                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "₹${getTotal()}",
                          style: TextStyle(
                            fontSize: 22,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "TOTAL",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),

                    Row(
                      children: [
                        Text(
                          "Place Order",
                          style: TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 5),
                        Icon(Icons.arrow_forward_ios, color: Colors.white),
                      ],
                    ),

                  ],
                ),
              ),
            )
          : null,
    );
  }
}