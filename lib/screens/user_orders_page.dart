import 'package:flutter/material.dart';
import '../services/api_service.dart';

class UserOrdersPage extends StatefulWidget {

  final user;

  UserOrdersPage(this.user);

  @override
  State<UserOrdersPage> createState() =>
      _UserOrdersPageState();
}

class _UserOrdersPageState
    extends State<UserOrdersPage> {

  List orders = [];

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  void loadOrders() async {

    var data = await getUserOrders(
      widget.user["id"]
    );

    setState(() {
      orders = data;
    });

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text(
          "${widget.user["name"]} Orders"
        ),
        backgroundColor: Colors.orange,
      ),

      body: ListView.builder(

        itemCount: orders.length,

        itemBuilder: (context,index){

          var order = orders[index];

          return Card(

            margin: EdgeInsets.all(10),

            child: ListTile(

              title: Text(order["items"]),

              subtitle: Text(
                "Status: ${order["status"]}"
              ),

              trailing: Text(
                "₹${order["total_amount"]}"
              ),
            ),
          );
        },
      ),
    );
  }
}