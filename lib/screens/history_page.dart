import 'package:flutter/material.dart';
import '../services/api_service.dart';

class HistoryPage extends StatefulWidget {

  final int userId;

  HistoryPage(this.userId);

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {

  List orders = [];

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  void loadOrders() async {

    var data = await getUserOrders(widget.userId);

    setState(() {
      orders = data;
    });

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text("Order History"),
        backgroundColor: Colors.orange,
      ),

      body: orders.isEmpty
          ? Center(
              child: Text(
                "No Orders Yet",
                style: TextStyle(fontSize: 18),
              ),
            )

          : ListView.builder(

              itemCount: orders.length,

              itemBuilder: (context, index) {

                var order = orders[index];

                return Card(

                  margin: EdgeInsets.all(10),

                  child: Padding(

                    padding: EdgeInsets.all(12),

                    child: Column(

                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [

                        Text(
                          "Order ID : ${order["id"]}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                        SizedBox(height: 5),

                        Text(
                          "Items : ${order["items"]}",
                        ),

                        SizedBox(height: 5),

                        Text(
                          "Total : ₹${order["total_amount"]}",
                          style: TextStyle(
                            fontWeight: FontWeight.bold
                          ),
                        ),

                        SizedBox(height: 5),

                        Text(
                          "Status : ${order["status"]}",
                          style: TextStyle(
                            color: order["status"] == "Taken"
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: 5),

                        Text(
                          "Date : ${order["date"]}",
                          style: TextStyle(
                            color: Colors.grey,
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