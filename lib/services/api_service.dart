import 'package:http/http.dart' as http;
import 'dart:convert';

String baseUrl = "http://localhost:8001";


// ---------------- GET PRODUCTS ----------------

Future getProducts() async {

  try {

    var response = await http.get(
        Uri.parse("$baseUrl/api/products/")
    );

    if(response.statusCode == 200){
      return jsonDecode(response.body);
    }

  } catch(e){
    print("Error fetching products: $e");
  }

  return [];
}


// ---------------- ADD PRODUCT ----------------

Future addProduct(String name, int price, int quantity) async {

  var response = await http.post(
    Uri.parse("$baseUrl/api/products/add/"),
    headers: {
      "Content-Type": "application/json",
    },
    body: jsonEncode({
      "name": name,
      "price": price,
      "quantity": quantity
    }),
  );

  print(response.statusCode);
  print(response.body);

  if(response.statusCode == 200 || response.statusCode == 201){
    return jsonDecode(response.body);
  }

  return null;
}



// ---------------- DELETE PRODUCT ----------------

Future deleteProduct(id) async {

  try {

    await http.delete(
      Uri.parse("$baseUrl/api/products/$id/")
    );

  } catch(e){
    print("Delete Product Error: $e");
  }
}



// ---------------- LOGIN ----------------

Future loginUser(
    String registerId,
    String password,
    String role
) async {

  try {

    var response = await http.post(
      Uri.parse("$baseUrl/api/login/"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "register_id": registerId,
        "password": password,
        "role": role,
      }),
    );

    print("LOGIN STATUS: ${response.statusCode}");
    print("LOGIN BODY: ${response.body}");

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

  } catch (e) {
    print("Login Error: $e");
  }

  return null;
}



// ---------------- REGISTER USER ----------------

Future registerUser(
  String name,
  String registerId,
  String password
) async {

  try {

    var response = await http.post(
      Uri.parse("$baseUrl/api/register/"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "name": name,
        "register_id": registerId,
        "password": password,
        "role": "User"
      }),
    );

    print("REGISTER STATUS: ${response.statusCode}");
    print("REGISTER BODY: ${response.body}");

    // Always return response body
    return jsonDecode(response.body);

  } catch (e) {
    print("Register Error: $e");
  }

  return {
    "success": false,
    "message": "Server error"
  };
}



// ---------------- GET USERS ----------------

Future getUsers() async {

  try {

    var response = await http.get(
        Uri.parse("$baseUrl/api/users/")
    );

    if(response.statusCode == 200){
      return jsonDecode(response.body);
    }

  } catch(e){
    print("Get Users Error: $e");
  }

  return [];
}



// ---------------- DELETE USER ----------------

Future deleteUser(id) async {

  try {

    await http.delete(
      Uri.parse("$baseUrl/api/users/$id/")
    );

  } catch(e){
    print("Delete User Error: $e");
  }
}



// ---------------- GET STAFF ----------------

Future getStaff() async {

  try {

    var response = await http.get(
        Uri.parse("$baseUrl/api/staff/")
    );

    if(response.statusCode == 200){
      return jsonDecode(response.body);
    }

  } catch(e){
    print("Get Staff Error: $e");
  }

  return [];
}



// ---------------- ADD STAFF ----------------

Future addStaffUser(
  String name,
  String registerId,
  String password
) async {

  try {

    var response = await http.post(
      Uri.parse("$baseUrl/api/add_staff/"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "name": name,
        "register_id": registerId,
        "password": password
      }),
    );

    print("ADD STAFF STATUS: ${response.statusCode}");
    print("ADD STAFF BODY: ${response.body}");

    // Always return backend response
    return jsonDecode(response.body);

  } catch(e){
    print("Add Staff Error: $e");
  }

  return {
    "success": false,
    "message": "Server Error"
  };
}



// ---------------- DELETE STAFF ----------------

Future deleteStaff(id) async {

  try {

    await http.delete(
      Uri.parse("$baseUrl/api/staff/$id/")
    );

  } catch(e){
    print("Delete Staff Error: $e");
  }
}



// ---------------- GET ORDERS ----------------

Future getOrders() async {

  try {

    var response = await http.get(
        Uri.parse("$baseUrl/api/orders/")
    );

    if(response.statusCode == 200){
      return jsonDecode(response.body);
    }

  } catch(e){
    print("Get Orders Error: $e");
  }

  return [];
}

// ---------------- PLACE ORDER ----------------

Future placeOrder(
    int userId,
    String items,
    int totalAmount
) async {

  try {

    var response = await http.post(
      Uri.parse("$baseUrl/api/orders/place/"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "user": userId,
        "items": items,
        "total_amount": totalAmount
      }),
    );

    print("PLACE ORDER STATUS: ${response.statusCode}");
    print("PLACE ORDER BODY: ${response.body}");

    if(response.statusCode == 200 || response.statusCode == 201){
      return jsonDecode(response.body);
    }

  } catch(e){
    print("Place Order Error: $e");
  }

  return null;
}

// ---------------- UPDATE PRODUCT ----------------

Future updateProduct(id, String name, int price, int quantity) async {

  try {

    var response = await http.put(
      Uri.parse("$baseUrl/api/products/$id/"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "name": name,
        "price": price,
        "quantity": quantity
      }),
    );

    if(response.statusCode == 200){
      return jsonDecode(response.body);
    }

  } catch(e){
    print("Update Product Error: $e");
  }

  return null;
}



// ---------------- UPDATE ORDER STATUS ----------------

Future updateOrderStatus(id, status) async {

  try {

    var response = await http.patch(
      Uri.parse("$baseUrl/api/orders/update/$id/"),
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "status": status
      }),
    );

    print("UPDATE STATUS: ${response.statusCode}");

    if(response.statusCode == 200){
      return jsonDecode(response.body);
    }

  } catch(e){
    print("Update Order Error: $e");
  }

  return null;
}

// ---------------- USER ORDERS ----------------

Future getUserOrders(int userId) async {

  try {

    var response = await http.get(
      Uri.parse("$baseUrl/api/orders/user/$userId/")
    );

    if(response.statusCode == 200){
      return jsonDecode(response.body);
    }

  } catch(e){
    print("User Orders Error: $e");
  }

  return [];
}

Future getAdminSummary() async {

  try {

    var response = await http.get(
      Uri.parse("$baseUrl/api/admin/summary/")
    );

    if(response.statusCode == 200){
      return jsonDecode(response.body);
    }

  } catch(e){
    print("Admin Summary Error: $e");
  }

  return {};
}