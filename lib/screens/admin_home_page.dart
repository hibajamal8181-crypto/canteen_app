import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'add_staff_page.dart';
import 'user_orders_page.dart';

class AdminHomePage extends StatefulWidget {
  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage>
    with SingleTickerProviderStateMixin {

  late TabController _tabController;

  List users = [];
  List menuItems = [];
  List orders = [];
  List staff = [];

  List summary = [];

@override
void initState() {
  super.initState();

  _tabController = TabController(length: 4, vsync: this);

  // ADD THIS
  _tabController.addListener(() {
    setState(() {});
  });

  loadUsers();
  loadMenu();
  loadOrders();
  loadStaff();
  loadSummary();
}
  

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ---------------- LOAD USERS ----------------

  void loadUsers() async {
    var data = await getUsers();
    setState(() {
      users = data;
    });
  }

  // ---------------- LOAD MENU ----------------

  void loadMenu() async {
    var data = await getProducts();
    setState(() {
      menuItems = data;
    });
  }

  // ---------------- LOAD ORDERS ----------------

  void loadOrders() async {
    var data = await getOrders();
    setState(() {
      orders = data;
    });
  }

  // ---------------- LOAD STAFF ----------------

  void loadStaff() async {
    var data = await getStaff();
    setState(() {
      staff = data;
    });
  }

  void loadSummary() async {

  var data = await getAdminSummary();

  setState(() {
    summary = data;
  });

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
            child: Text("Cancel"),
            onPressed: (){
              Navigator.pop(context);
            },
          ),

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

  // ---------------- USERS UI ----------------

  Widget usersUI() {

  return ListView.builder(
    itemCount: users.length,

    itemBuilder: (context, index) {

      var user = users[index];

      return Card(
        margin: EdgeInsets.all(10),

        child: ListTile(

          leading: Icon(Icons.person),

          title: Text(user["name"]),

          subtitle: Text(
            "Register ID: ${user["register_id"]}"
          ),

          onTap: () {

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                UserOrdersPage(user),
              ),
            );

          },

        ),
      );
    },
  );
}


  // ---------------- STAFF UI ----------------

Widget staffUI() {

  return Column(
    children: [

      Padding(
        padding: EdgeInsets.all(12),
        child: Text(
          "Total Staff : ${staff.length}",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      Expanded(
        child: ListView.builder(
          itemCount: staff.length,

          itemBuilder: (context,index){

            return Card(

              margin: EdgeInsets.all(10),

              child: ListTile(

                leading: Icon(Icons.badge),

                title: Text(
                    staff[index]["name"]
                ),

                subtitle: Text(
                    "Register ID: ${staff[index]["register_id"]}"
                ),

                trailing: IconButton(

                  icon: Icon(
                    Icons.delete,
                    color: Colors.red,
                  ),

                  onPressed: () async {

                    await deleteStaff(
                        staff[index]["id"]
                    );

                    loadStaff();

                  },
                ),
              ),
            );
          },
        ),
      ),

    ],
  );
}


  // ---------------- MENU UI ----------------

  Widget menuUI(){

    return ListView.builder(

      itemCount: menuItems.length,

      itemBuilder: (context,index){

        return Card(

          margin: EdgeInsets.all(10),

          child: ListTile(

            title: Text(
                menuItems[index]["name"]
            ),

            subtitle: Column(

              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [

                Text(
                    "Price: ₹${menuItems[index]["price"]}"
                ),

                Text(
                    "Quantity: ${menuItems[index]["quantity"]}"
                ),

              ],
            ),

            trailing: IconButton(

              icon: Icon(
                Icons.delete,
                color: Colors.red,
              ),

              onPressed: () async {

                await deleteProduct(
                    menuItems[index]["id"]
                );

                loadMenu();

              },
            ),
          ),
        );
      },
    );
  }


Widget summaryUI(){

  return Column(

    children: summary.map<Widget>((day){

      return Card(

        margin: EdgeInsets.all(10),

        child: ListTile(

          title: Text(
            "Date : ${day["date"]}"
          ),

          subtitle: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [

              Text(
                "Orders : ${day["total_orders"]}"
              ),

              Text(
                "Items : ${day["total_items"]}"
              ),

              Text(
                "Amount : ₹${day["total_amount"]}"
              ),

            ],
          ),
        ),
      );

    }).toList(),

  );
}


  // ---------------- ORDER HISTORY ----------------
Widget historyUI(){

  return ListView(

    children: [

      summaryUI(),

      ...orders.map((order){

        return Card(

          margin: EdgeInsets.all(10),

          child: ListTile(

            title: Text(
              order["user_name"]
            ),

            subtitle: Text(
              order["items"]
            ),

            trailing: Text(
              "₹${order["total_amount"]}"
            ),

          ),
        );

      }).toList(),

    ],

  );
}


  @override
  Widget build(BuildContext context){

    return Scaffold(

      appBar: AppBar(

        title: Text("Admin Dashboard"),
        backgroundColor: Colors.orange,

        actions: [

          // ADD STAFF
IconButton(
  icon: Icon(Icons.person_add),
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddStaffPage(),
      ),
    ).then((value) {

      if(value == true){
        loadStaff();   // refresh staff list
      }

    });
  },
),

          // LOGOUT
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: (){

              showDialog(
                context: context,
                builder: (_) => AlertDialog(

                  title: Text("Logout"),

                  content: Text(
                      "Are you sure?"
                  ),

                  actions: [

                    TextButton(
                      child: Text("Cancel"),
                      onPressed: (){
                        Navigator.pop(context);
                      },
                    ),

                    TextButton(
                      child: Text("Logout"),
                      onPressed: (){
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

        bottom: TabBar(
          controller: _tabController,
          tabs: const [

            Tab(text:"Users"),
            Tab(text:"Order History"),
            Tab(text:"Menu"),
            Tab(text:"Staff"),

          ],
        ),
      ),

      floatingActionButton:
      _tabController.index == 2
          ? FloatingActionButton(

        backgroundColor: Colors.orange,

        child: Icon(Icons.add),

        onPressed: addMenuItem,
      )
          : null,

      body: TabBarView(
        controller: _tabController,

        children: [

          usersUI(),
          historyUI(),
          menuUI(),
          staffUI(),

        ],
      ),
    );
  }
}