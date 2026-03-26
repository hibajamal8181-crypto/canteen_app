
import 'package:flutter/material.dart';
import 'register_page.dart';
import 'user_home_page.dart';
import 'staff_home_page.dart';
import 'admin_home_page.dart';
import '../services/api_service.dart';

class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  TextEditingController registerIdController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  String selectedRole = "User";

  void handleLogin() async {

  var response = await loginUser(
    registerIdController.text,
    passwordController.text,
    selectedRole,
  );

  if (response != null) {

    // LOGIN SUCCESS
    if(response["success"] == true){

      String role = response["role"];

      if (role == "User") {

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                UserHomePage(response["id"]),
          ),
        );

      }

      else if (role == "Staff") {

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                StaffHomePage(),
          ),
        );

      }

      else if (role == "Admin") {

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                AdminHomePage(),
          ),
        );

      }

    }

    // LOGIN FAILED
    else {

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(
          content: Text(
            response["message"] ?? "Invalid Credentials"
          ),
          backgroundColor: Colors.red,
        ),

      );

    }

  }

}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      body: Center(
        child: SingleChildScrollView(
          child: Card(
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            margin: const EdgeInsets.all(20),
            child: Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  Icon(
                    Icons.fastfood,
                    size: 80,
                    color: Colors.orange,
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "QuickBite",
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.3,
                      color: Colors.orange.shade700,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    "Fast Canteen Ordering App",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),

                  const SizedBox(height: 30),

                  DropdownButtonFormField<String>(
                    value: selectedRole,
                    decoration: InputDecoration(
                      labelText: "Select Role",
                      prefixIcon: Icon(Icons.person),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: ["User", "Staff", "Admin"]
                        .map((role) => DropdownMenuItem(
                              value: role,
                              child: Text(role),
                            ))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedRole = value!;
                      });
                    },
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: registerIdController,
                    decoration: InputDecoration(
                      labelText: "Register ID",
                      prefixIcon: Icon(Icons.badge),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: "Password",
                      prefixIcon: Icon(Icons.lock),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        "Login",
                        style: TextStyle(fontSize: 16),
                      ),
                      onPressed: handleLogin,
                    ),
                  ),

                  const SizedBox(height: 15),

                  selectedRole == "User"
                      ? TextButton(
                          child: const Text("New user? Register"),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) => RegisterPage()),
                            );
                          },
                        )
                      : SizedBox(),

                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

