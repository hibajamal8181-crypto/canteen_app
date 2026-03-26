import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AddStaffPage extends StatefulWidget {
  @override
  _AddStaffPageState createState() => _AddStaffPageState();
}

class _AddStaffPageState extends State<AddStaffPage> {

  TextEditingController nameController = TextEditingController();
  TextEditingController registerIdController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

void addStaff() async {

  var response = await addStaffUser(
    nameController.text,
    registerIdController.text,
    passwordController.text,
  );

  if(response["success"] == true){

    ScaffoldMessenger.of(context).showSnackBar(

      SnackBar(
        content: Text(response["message"]),
        backgroundColor: Colors.green,
      ),

    );

    Navigator.pop(context, true);

  }

  else{

    ScaffoldMessenger.of(context).showSnackBar(

      SnackBar(
        content: Text(response["message"]),
        backgroundColor: Colors.red,
      ),

    );

  }

}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add Staff"),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Staff Name",
              ),
            ),

            SizedBox(height: 15),

            TextField(
              controller: registerIdController,
              decoration: InputDecoration(
                labelText: "Register ID",
              ),
            ),

            SizedBox(height: 15),

            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "Password",
              ),
            ),

            SizedBox(height: 25),

            ElevatedButton(
              onPressed: addStaff,
              child: Text("Add Staff"),
            )

          ],
        ),
      ),
    );
  }
}