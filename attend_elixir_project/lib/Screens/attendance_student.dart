//
//
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import 'home_screen.dart';

class AttendanceStudent extends StatefulWidget {
  const AttendanceStudent({super.key});

  @override
  State<AttendanceStudent> createState() => _AttendanceStudentState();
}

final _formkey = GlobalKey<FormState>();





class _AttendanceStudentState extends State<AttendanceStudent> {


  final _studentNameController = TextEditingController();
  final _courseController = TextEditingController();
final _batchController = TextEditingController();
  final TextEditingController _startDateController = TextEditingController();
  final TextEditingController _endDateController = TextEditingController();

  //
  // initstate(){
  //   super.initState();
  //   _testDatabaseData();
  // }


  List<Map<String, dynamic>> _searchResults = []; // റിസൾട്ട് സൂക്ഷിക്കാൻ
  void _search() async {
    final results = await DataBaseHelper.instance.searchAttendanceRecords(
      _studentNameController.text,
      _batchController.text,   // ✅ correct
      _courseController.text,  // ✅ correct
    );
    setState(() {
      _searchResults = results;
    });
  }

  double _attendencePercentage = 0;


  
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
  //
  // _testDatabaseData() async {
  //   int testStudentId = 1; // നിങ്ങളുടെ ഏതെങ്കിലും ഒരു സ്റ്റുഡന്റ് ഐഡി നൽകുക
  //
  //   // കഴിഞ്ഞ 3 ദിവസത്തെ ഡാറ്റ മാനുവൽ ആയി നൽകുന്നു
  //   List<Map<String, dynamic>> testData = [
  //     {'student_id': testStudentId, 'date': '2026-03-20', 'status': 'Present', 'value': 1.0},
  //     {'student_id': testStudentId, 'date': '2026-03-21', 'status': 'Absent', 'value': 0.0},
  //     {'student_id': testStudentId, 'date': '2026-03-22', 'status': 'Present', 'value': 1.0},
  //   ];
  //
  //   for (var data in testData) {
  //     await DataBaseHelper.instance.markAttendance(data);
  //   }
  //
  //   // ഇപ്പോൾ ആകെ 3 ദിവസമുണ്ട്, 2 ദിവസം പ്രെസെന്റ് (2/3 * 100 = 66.7%) വരണം
  //   setState(() {});
  // }



  _showAttendancePercentage(int studentId) async {

    final data = await DataBaseHelper.instance.getAttendancePercentageByDate(studentId, _startDateController.text, _endDateController.text);
    print("Attendance Percentage: $data");
();
    setState(() {
      _attendencePercentage = data;
    });
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: Text('Batch: ${widget.batchName}'),
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Icons.file_download),
      //       onPressed: () async {
      //         // എക്സൽ ഫംഗ്ഷൻ ഇവിടെ വിളിക്കുന്നു
      //         await DataBaseHelper.instance.exportToExcel(widget.batchId, widget.batchName);
      //       },
      //     ),
      //   ],
      //   leading: IconButton(onPressed: (){
      //     Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder:(context) => HomeScreen(), ), (route) => false);
      //   }, icon:Icon(Icons.arrow_back),),
      //   title: Center(child: Text("Attendance")),
      // ),

      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const HomeScreen()),
                  (route) => false,
            );
          },
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const Text("Attendance Reports", style: TextStyle(color: Colors.white)),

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

                          TextField(
                            controller: _studentNameController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: "Student Name",
                              labelStyle: TextStyle(color: Colors.white70),
                            ),
                          ),
                          TextField(
                            controller: _batchController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: "Batch name",
                              labelStyle: TextStyle(color: Colors.white70),
                            ),
                          ),
                          TextField(
                            controller: _courseController,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              labelText: "Course Name",
                              labelStyle: TextStyle(color: Colors.white70),
                            ),
                          ),

                         const SizedBox(height: 10),
                         ElevatedButton(
                           onPressed: () async {

_search();

print('search pressed');
                           },
                           child: Text('Search'),
                         ),



                  // search result
                  Expanded(
                    child: _searchResults.isEmpty
                        ? const Center(child: Text("No Records Found", style: TextStyle(color: Colors.white)))
                        : ListView.builder(
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final record = _searchResults[index];
                        return Card(
                          color: Colors.white10,
                          margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                          child: ListTile(

                            leading: IconButton(
                              icon: const Icon(Icons.analytics, color: Colors.white),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (context) {
                                    return StatefulBuilder( // dilg  UI  refresh
                                      builder: (context, setDialogState) {
                                        return AlertDialog(
                                          title: Text("Attendance Report: ${record['student_name']}"),
                                          content: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              TextField(
                                                controller: _startDateController,
                                                decoration: const InputDecoration(labelText: "Start Date"),
                                                readOnly: true,
                                                onTap: () async {
                                                  await _pickDateRange(context);
                                                  double p = await DataBaseHelper.instance.getAttendancePercentageByDate(
                                                      record['student_id'], _startDateController.text, _endDateController.text);
                                                  setDialogState(() { _attendencePercentage = p; });
                                                },
                                              ),
                                              TextField(
                                                controller: _endDateController,
                                                decoration: const InputDecoration(labelText: "End Date"),
                                                readOnly: true,
                                                onTap: () async {
                                                  await _pickDateRange(context);
                                                  double p = await DataBaseHelper.instance.getAttendancePercentageByDate(
                                                      record['student_id'], _startDateController.text, _endDateController.text);
                                                  setDialogState(() { _attendencePercentage = p; });
                                                },
                                              ),
                                              const SizedBox(height: 20),
                                              Text(
                                                "Percentage: ${_attendencePercentage.toStringAsFixed(1)}%",
                                                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                              ),
                                            ],
                                          ),
                                          actions: [
                                            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close"))
                                          ],
                                        );
                                      },
                                    );
                                  },
                                );
                              },
                            ),











                            title: Text(record['student_name'], style: const TextStyle(color: Colors.white)),
                            subtitle: Text("${record['batch_name']} | ${record['date']}",
                                style: const TextStyle(color: Colors.white70)),
                            trailing: Text(
                              record['status'],
                              style: TextStyle(
                                color: record['status'] == 'Present' ? Colors.greenAccent : Colors.redAccent,
                                fontWeight: FontWeight.bold,
                              ),

                            ),
                          ),
                        );
                      },






                    ),
                  ),
],
                    ),
                ),
            ),
        ),

    );
  }
}



