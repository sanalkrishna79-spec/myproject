import 'package:attend_elixir_project/Screens/admin_screen.dart';
import 'package:attend_elixir_project/Screens/attendance_student.dart';
import 'package:attend_elixir_project/Screens/batch_course_list.dart';
import 'package:attend_elixir_project/database/database_helper.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';



class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

List<Map<String, dynamic>> _adminDetails = [];


@override
  void initState() {
   _admindata();
    super.initState();
  }

  _admindata() async {

    final data = await DataBaseHelper.instance.getAdmin();
    setState(() {
      _adminDetails = data;
    });
  }






  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // leading: Icon(Icons.menu, color: Colors.white),
        title: Text("Dashboard", style: TextStyle(color: Colors.white)),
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
        elevation: 0,
        iconTheme:IconThemeData(color: Colors.white) ,
      ),

      drawer: Drawer(


        child: ListView(

          children: [

            SizedBox(

              height: 100,
              child:
              DrawerHeader(
                margin: EdgeInsets.zero,
decoration: BoxDecoration(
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


                child: Text(
                  "Menu",
                  style: TextStyle(color: Colors.white, fontSize: 30),
                ),



              ),
            ),
            SizedBox(height: 170,
              child:     UserAccountsDrawerHeader(
                margin: EdgeInsets.zero,
                accountName: Text(_adminDetails.isNotEmpty ? _adminDetails[0]['name'] : "Admin Name",
                style: const TextStyle(fontWeight: FontWeight.bold),),
                accountEmail: Text(_adminDetails.isNotEmpty ? _adminDetails[0]['email'] : "admin@email.com",),
                currentAccountPicture: Center(child: CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 40,
                  child: Text(_adminDetails.isNotEmpty ? _adminDetails[0]['name'][0].toUpperCase() : "A",
                    style: const TextStyle(fontSize: 30, color: Colors.blue),
                  ),

                ),),
                // decoration: BoxDecoration(
                //   color: Colors.blue,

                decoration: BoxDecoration(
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
              ),

            SizedBox(height: 20,),
            ListTile(
              leading:Image.network('https://img.icons8.com/?size=160&id=nXduhA13SMUu&format=png'),
              // Icon(Icons.person_rounded,size: 30,color: Colors.blue,) ,
              title:Text("Students"),
              onTap: (){
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) {

                  return AttendanceStudent();
                  // Navigator.pop(context)

                },));
              },

            ),
            SizedBox(height: 20,),
            ListTile(
              leading:Image.network('https://img.icons8.com/?size=200&id=pb9OgJeV5LAm&format=png'),
              // Icon(Icons.settings,size: 30,color: Colors.blue,) ,
              title: Text("Settings"),
              onTap: (){
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>CreateAdminScreen(),),);

              },

            ),
            SizedBox(height: 20,),
            ListTile(
              leading:Image.network('https://img.icons8.com/?size=96&id=UJsUjL1uUZkp&format=png'),
              // Icon(Icons.analytics,size: 30,color: Colors.blue,) ,
              title: Text("Courses"),
              onTap: (){
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>BatchCourseList(),),);
              },

            ),
            SizedBox(height: 20,),
            ListTile(
              leading:Image.network('https://img.icons8.com/?size=100&id=3U2UjBX_nP9w&format=png&color=000000'),
              // Icon(Icons.message,size: 30,color: Colors.blue,) ,
              title: Text("Messages"),
              onTap: (){
                Navigator.pop(context);
              },

            ),
            SizedBox(height: 20,),
            ListTile(
              leading:Image.network('https://img.icons8.com/?size=100&id=0jVKJX19V7Pe&format=png&color=000000'),
              // Icon(Icons.notification_important,size: 30,color: Colors.blue,) ,
              title: Text("Notification"),
              onTap: (){
                Navigator.pop(context);
              },

            ),
            SizedBox(height: 20,),
            ListTile(
              leading:Icon(Icons.help_center,size: 30,color: Colors.blue,) ,
              title: Text("Help & Support"),
              onTap: (){
                Navigator.pop(context);
              },

            ),
            SizedBox(height: 20,),
            ListTile(
              leading:Image.network('https://img.icons8.com/?size=100&id=LYzWbTKzKcac&format=png&color=000000'),
              // Icon(Icons.logout,size: 30,color: Colors.blue,) ,
              title: Text("Logout"),
              onTap: () async {
                await DataBaseHelper.instance.clearAdmin();
                if (mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const CreateAdminScreen()),
                        (route) => false, // pazhaya ella screens-um remove cheyyaan
                  );
                }
              },

            ),

          ],
        ),

      ),
body: Container(
  width: double.infinity,
  height: double.infinity,
child: Image.asset('assets/images/b520fddf-6d11-460f-b701-02b897451a6c.png',fit: BoxFit.cover,),
),
    );
  }
}
