import 'package:attend_elixir_project/Screens/home_screen.dart';
import 'package:attend_elixir_project/Screens/students_screen.dart';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class BatchCourseList extends StatefulWidget {
  const BatchCourseList({super.key,});

  @override
  State<BatchCourseList> createState() => _BatchCourseListState();
}

class _BatchCourseListState extends State<BatchCourseList> {
  final _formkey = GlobalKey<FormState>();


  final TextEditingController _studentNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _batchController = TextEditingController();
  final TextEditingController _courseController = TextEditingController();
final TextEditingController _startDateController = TextEditingController();
final TextEditingController _endDateController = TextEditingController();


  List<Map<String, dynamic>> _allCourses = [
  ];



  void _saveStudents() async {
    if (_studentNameController.text.isNotEmpty &&
        _phoneController.text.isNotEmpty) {
      Map<String, dynamic> studentData = {
        'name': _studentNameController.text,
        'phone': _phoneController.text,
        // 'email': _emailController.text,
        // 'password': _passController.text,
        //
      };
    }
  }


  Future<void> _pickDateRange(BuildContext context) async {
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        // YYYY-MM-DD format-il save cheyyunnu
        _startDateController.text = picked.start.toString().split(' ')[0];
        _endDateController.text = picked.end.toString().split(' ')[0];
      });
    }
  }

  _deletebatch(int id) async {
    await DataBaseHelper.instance.deleteBatch(id);
    _loadCourses();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Batch Deleted!")),

    );
  }

      _loadCourses() async {
        final data = await DataBaseHelper.instance.getAllBatches();
        setState(() {
          _allCourses = data;
        });
      }


      @override
      void initState() {
        // super.initState();
        _loadCourses();
        // _loadStudents();
      }


      @override
      void dispose() {
        _studentNameController.dispose(); // memmory save
        super.dispose();
      }

      @override
      Widget build(BuildContext context) {
        return Scaffold(
          appBar: AppBar(leading: IconButton(onPressed: (){
            Navigator.pushReplacement(context, MaterialPageRoute(builder:(context) => HomeScreen(), ));
          }, icon:Icon(Icons.arrow_back,color: Colors.white),),
            title: Center(child: Text('Batch and Course List', style: TextStyle(color: Colors.white)),),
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
          ),
          body:
          SafeArea(
            child: Container(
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
              child: Form(
                key: _formkey,
                child: Column(
                  children: [
            
            
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: Text("Add Batch Details"),
                              content: SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    TextField(
                                      controller: _batchController,
                                      decoration: InputDecoration(labelText: "Batch Name"),
                                    ),
                                    TextField(
                                      controller: _courseController,
                                      decoration: InputDecoration(labelText: "Course Name"),
                                    ),
                                    TextField(
                                      controller: _startDateController,
                                      decoration: InputDecoration(labelText: "Start Date"),
                                      onTap: () async {
                                        await _pickDateRange(context);
                                        _loadCourses();
                                        setState(() {}); // Dialog UI refresh cheyyan
                                      },
                                      // readOnly: true,
                                    ),
                                    TextField(
                                      controller: _endDateController,
                                      decoration: InputDecoration(labelText: "End Date"),
                                      onTap: () async {
                                        await _pickDateRange(context);
                                        setState(() {}); // Dialog UI refresh cheyyan
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: Text("Cancel"),
                                ),
            
                                ElevatedButton(
                                  onPressed: () async {

                                    await DataBaseHelper.instance.insertBatch({
                                      'batch_name': _batchController.text,
                                      'course_name': _courseController.text,
                                      'start_date': _startDateController.text,
                                      'end_date': _endDateController.text,
                                    });
            
                                    if (context.mounted) {
                                      _loadCourses();
                                      Navigator.of(context).pop();
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text("Batch Added Successfully!")),
                                      );
                                    }
                                  },
                                  child: Text("Save"),
                                ),
                              ],
                            );
                          },
                        );
                      },
                      child: Text('Add Batch Details'),
                    ),
            
            
            
                    const SizedBox(height: 10),
            
            
            
            
            
                        Expanded(
                          child: ListView.builder(
                              itemCount: _allCourses.length,
                              shrinkWrap: true,
                              itemBuilder: (context, index) {
                                return Card(
                                  child: ListTile(
            
                                    title: Text(
                                        _allCourses[index]['batch_name'] ?? ""),
                                    subtitle: Text(
                                        _allCourses[index]['course_name'] ?? ""),
                                    leading: InkWell(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                StudentsScreen(
                                                  batchId: _allCourses[index]['id'] ??
                                                      0,
                                                  batchName: _allCourses[index]['batch_name'] ??
                                                      'unknown',
                                                ),
                                          ),
                                        );
                                        _loadCourses();
                                      },
                                      child: Column(
                                        // mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Image.network(
                                            'https://img.icons8.com/?size=100&id=11808&format=png&color=000000',
                                            width: 25,
                                          ),
                                          const SizedBox(height: 4),
                                          const Text(
                                            "Details",
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.blueGrey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    trailing:
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
            
                                    InkWell(
                                      onTap: () {
                                        int bId = _allCourses[index]['id'] ?? 0;
                                        showDialog(
                                          context: context,
                                          builder: (context) =>
                                              AlertDialog(
                                                title: const Text("Add New Student"),
                                                content:
                                                Column(
                                                  children: [
                                                    TextField(
                                                      controller: _studentNameController,
                                                      decoration: const InputDecoration(
                                                          hintText: "Student Name"),
                                                    ),
                                                    const SizedBox(height: 10),
                                                    TextField(
                                                      controller: _phoneController,
                                                      decoration: const InputDecoration(
                                                          hintText: "Phone Number"),
                                                    ),
            
            
                                                  ],
                                                ),
                                                actions: [
                                                  TextButton(
                                                    onPressed: () =>
                                                        Navigator.pop(context),
                                                    child: const Text("Cancel"),
                                                  ),
                                                  ElevatedButton(
                                                    onPressed: () async {
                                                      String name = _studentNameController
                                                          .text;
                                                      String phone = _phoneController.text;
                                                      if (name.isNotEmpty) {
                                                        await DataBaseHelper.instance
                                                            .insertStudent({
                                                          'name': name,
                                                        'phone': phone,
            
                                                          'batch_id': bId
                                                        });
                                                        _studentNameController
                                                            .clear();
                                                        Navigator.pop(context);
                                                        ScaffoldMessenger
                                                            .of(context)
                                                            .showSnackBar(
                                                          const SnackBar(
                                                              content: Text(
                                                                  "Student Added!")),
                                                        );
                                                      }
                                                    },
                                                    child: const Text("Save"),
                                                  ),
                                                ],
                                              ),
                                        );
                                      },
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Image.network(
                                            'https://img.icons8.com/?size=100&id=zYodAzNimYVT&format=png&color=000000',
                                            width: 25,
                                          ),
                                          const SizedBox(height: 4),
                                          const Text(
                                            "Add Students",
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.blueGrey,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
            
                                 IconButton(
                                   tooltip:  'Delete Batch',
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () async {
                                      await _deletebatch(_allCourses[index]['id']);
                                      _loadCourses();
                                      // Navigator.pop(context);
            
                                    }
                                 ),
            
                                    ],
                                  ),
            
            
            
                                  ),
                                );
                              },),
                        ),
            
                      ],
                    ),
            
            
                ),
              ),
          ),

        );
      }
    }


