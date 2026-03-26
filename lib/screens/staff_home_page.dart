import 'package:flutter/material.dart';
import '../services/api_service.dart';

class StaffHomePage extends StatefulWidget {
  @override
  State<StaffHomePage> createState() => _StaffHomePageState();
}

class _StaffHomePageState extends State<StaffHomePage>
    with SingleTickerProviderStateMixin {

  late TabController _tabController;

  List orders = [];
  List menuItems = [];

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 2, vsync: this);

    _tabController.addListener(() {
      setState(() {});
    });

    loadOrders();
    loadMenu();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ---------------- LOAD ORDERS ----------------

  void loadOrders() async {
    var data = await getOrders();

    setState(() {
      orders = data;
    });
  }

  // ---------------- LOAD MENU ----------------

  void loadMenu() async {
    var data = await getProducts();

    setState(() {
      menuItems = data;
    });
  }

  // ---------------- MARK TAKEN ----------------

  void markTaken(order) async {

    await updateOrderStatus(
      order["id"],
      "Taken",
    );

    loadOrders();
  }

  





  // ---------------- ADD MENU ----------------

  void addMenuItem() {

    TextEditingController name = TextEditingController();
    TextEditingController price = TextEditingController();
    TextEditingController quantity = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Add Item"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            TextField(
              controller: name,
              decoration: InputDecoration(labelText: "Item Name"),
            ),

            TextField(
              controller: price,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "Price"),
            ),

            TextField(
              controller: quantity,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "Quantity"),
            ),

          ],
        ),

        actions: [

          TextButton(
            child: Text("Add"),
            onPressed: () async {

              await addProduct(
                name.text,
                int.parse(price.text),
                int.parse(quantity.text),
              );

              loadMenu();

              Navigator.pop(context);
            },
          )

        ],
      ),
    );
  }

  // ---------------- EDIT MENU ----------------

  void editMenu(item) {

    TextEditingController name =
        TextEditingController(text: item["name"]);

    TextEditingController price =
        TextEditingController(text: item["price"].toString());

    TextEditingController quantity =
        TextEditingController(text: item["quantity"].toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(

        title: Text("Edit Item"),

        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            TextField(
              controller: name,
              decoration: InputDecoration(labelText: "Name"),
            ),

            TextField(
              controller: price,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "Price"),
            ),

            TextField(
              controller: quantity,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "Quantity"),
            ),

          ],
        ),

        actions: [

          TextButton(
            child: Text("Update"),
            onPressed: () async {

              await updateProduct(
                item["id"],
                name.text,
                int.parse(price.text),
                int.parse(quantity.text),
              );

              loadMenu();

              Navigator.pop(context);
            },
          )

        ],
      ),
    );
  }




  // ---------------- DELETE MENU ----------------

  void deleteMenu(int id) async {

    await deleteProduct(id);

    loadMenu();
  }


  @override
  Widget build(BuildContext context) {

    int totalOrders = orders.length;

    int totalAmount = orders.fold(
      0,
      (sum, item) =>
          sum + ((item["total_amount"] ?? 0) as int),
    );

    return Scaffold(

      appBar: AppBar(
        title: Text("Staff Dashboard"),
        backgroundColor: Colors.orange,

        bottom: TabBar(
          controller: _tabController,
          tabs: const [

            Tab(text: "Orders"),
            Tab(text: "Menu"),

          ],
        ),
      ),

      // FIXED "+" BUTTON
      floatingActionButton:
      _tabController.index == 1
          ? FloatingActionButton(
              backgroundColor: Colors.orange,
              child: Icon(Icons.add),
              onPressed: addMenuItem,
            )
          : null,

      body: TabBarView(
        controller: _tabController,
        children: [

          ordersUI(totalOrders, totalAmount),
          menuUI(),

        ],
      ),
    );
  }

  // ---------------- ORDERS UI ----------------

  Widget ordersUI(totalOrders, totalAmount) {

    return ListView(

      children: [

        Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            "Orders",
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold),
          ),
        ),

        ...orders.map((order) => orderCard(order)),

        SizedBox(height: 20),

        Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            "Today's Summary",
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold),
          ),
        ),

        Card(
          margin: EdgeInsets.all(10),
          child: ListTile(
            title: Text("Total Orders"),
            trailing: Text("$totalOrders"),
          ),
        ),

        Card(
          margin: EdgeInsets.all(10),
          child: ListTile(
            title: Text("Total Amount"),
            trailing: Text("₹$totalAmount"),
          ),
        ),

      ],
    );
  }

  // ---------------- ORDER CARD ----------------

  Widget orderCard(order) {

    bool taken = order["status"] == "Taken";

    return Card(
      margin: EdgeInsets.all(10),

      child: ListTile(

        title: Text(
          order["user_name"] ?? "User"
        ),

        subtitle: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [

            Text(order["items"]),

            Text(
              "Status : ${order["status"]}",
              style: TextStyle(
                color: taken
                    ? Colors.green
                    : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),

          ],
        ),

        trailing: !taken
            ? ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                ),
                child: Text("Taken"),
                onPressed: () async {

                  await updateOrderStatus(
                    order["id"],
                    "Taken",
                  );

                  loadOrders();
                },
              )
            : Icon(
                Icons.check_circle,
                color: Colors.green,
              ),
      ),
    );
  }

  // ---------------- MENU UI ----------------

  Widget menuUI() {

    return ListView.builder(

      itemCount: menuItems.length,

      itemBuilder: (context, index) {

        var item = menuItems[index];

        return Card(

          margin: EdgeInsets.all(10),

          child: ListTile(

            title: Text(item["name"]),

            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text("Price: ₹${item["price"]}"),
                Text("Available: ${item["quantity"]}")

              ],
            ),

            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [

                IconButton(
                  icon: Icon(Icons.edit,
                      color: Colors.blue),
                  onPressed: () => editMenu(item),
                ),

                IconButton(
                  icon: Icon(Icons.delete,
                      color: Colors.red),
                  onPressed: () => deleteMenu(item["id"]),
                ),

              ],
            ),

          ),
        );
      },
    );
  }
}