import 'package:attend_elixir_project/Screens/home_screen.dart';
import 'package:attend_elixir_project/Screens/students_screen.dart';
import 'package:attend_elixir_project/database/database_helper.dart';
import 'package:flutter/material.dart';
import 'package:attend_elixir_project/database/database_helper.dart';

class CreateAdminScreen extends StatefulWidget {
  const CreateAdminScreen({super.key});

  @override
  State<CreateAdminScreen> createState() => _CreateAdminScreenState();
}

class _CreateAdminScreenState extends State<CreateAdminScreen> {

  final TextEditingController _userController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passController = TextEditingController();


  void _saveAdmin() async {
    if (_userController.text.isNotEmpty && _passController.text.isNotEmpty) {

      Map<String, dynamic> adminData = {
        'name': _userController.text,
        'email': _emailController.text,
        'password': _passController.text,

      };
      

      await DataBaseHelper.instance.insertAdmin(adminData);


      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("fill all required fields!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: (){
          Navigator.pushReplacement(context, MaterialPageRoute(builder:(context) => HomeScreen(), ));
        }, icon:Icon(Icons.arrow_back,color: Colors.white),),
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF021126),

                  Color(0xFF780F80),

                  Color(0xFF460B81),
                  // Color(0xFFC03A7D),
                ],

              ),


            ),
          ),

          title: Center(child: Text("Create Admin Account", style: TextStyle(color: Colors.white),
          ),
          ),),

      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF021126),
              Color(0xFF460B81),
              Color(0xFF780F80),
              Color(0xFFC03A7D),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

         child:  

      Padding(

        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: _userController, style: const TextStyle(color: Colors.white),decoration: const InputDecoration(labelText: "Username",labelStyle: TextStyle(color: Colors.white),),),
            TextField(controller: _emailController,style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Email",labelStyle: TextStyle(color: Colors.white))),
            TextField(controller: _passController,style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: "Password",labelStyle: TextStyle(color: Colors.white)), obscureText: true),

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveAdmin,
              child: const Text("Create Admin & Continue"),
            ),

          ],
        ),
      ),
      ),
    );
  }
}