



import 'package:attend_elixir_project/Screens/admin_screen.dart';
import 'package:attend_elixir_project/Screens/home_screen.dart';
import 'package:attend_elixir_project/database/database_helper.dart';
import 'package:flutter/material.dart';

void main() {
  // Ensure Flutter bindings are initialized before DB calls
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Fixed the colorScheme syntax
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // Use a FutureBuilder to decide the home screen
      home: FutureBuilder<bool>(
        future: DataBaseHelper.instance.isDatabaseEmpty(),
        builder: (context, snapshot) {
          // While waiting for the database, show a loading splash
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // If database is empty, go to Admin Create, else Home
          if (snapshot.data == true) {
            return const CreateAdminScreen();
          } else {
            return const HomeScreen();
          }
        },
      ),
    );
  }
}