


import 'package:flutter/material.dart';
import '../database/database_helper.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key, required this.batchId, required this.batchName});
  final int batchId;
  final String batchName;

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  // Controller-ukal ingane declare cheyyunnathaanu nallath
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();


  Widget _attendanceButton(String label, Color color, VoidCallback onTap) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        minimumSize: const Size(45, 30), // ബട്ടണിന്റെ വലിപ്പം
        padding: const EdgeInsets.symmetric(horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: onTap,
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }



  List<Map<String, dynamic>> _allStudents = [];

  // StudentsScreen-നുള്ളിൽ അറ്റൻഡൻസ് മാർക്ക് ചെയ്യാനുള്ള ഫംഗ്ഷൻ
  Future<void> _markAttendance(int studentId, String status, double value) async {
    String today = DateTime.now().toString().split(' ')[0]; // YYYY-MM-DD format

    await DataBaseHelper.instance.markAttendance({
      'student_id': studentId,
      'date': today,
      'status': status,
      'value': value,
    });
setState(() {

});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("$status Marked for Today!")),
    );
  }


  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  _loadStudents() async {
    final data = await DataBaseHelper.instance.getStudentsByBatch(widget.batchId);
    print("Students Data: $data");
    setState(() {
      _allStudents = data;
    });
  }

  _deleteStudent(int id) async {
    await DataBaseHelper.instance.deleteStudent(id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Student Deleted!")),
    );
  }

  // Edit Dialog logic ivide nalkunnu
 Future< void> _showEditDialog(Map<String, dynamic> student) async{
    _nameController.text = student['name'] ?? "";
    _phoneController.text = student['phone'] ?? "";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Student Details"),
        content: Column(
          mainAxisSize: MainAxisSize.min, // Dialog content size fix cheyyaan
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(labelText: "Phone"),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              await DataBaseHelper.instance.updateStudent({
                'id': student['id'],
                'name': _nameController.text,
                'phone': _phoneController.text,
                'batch_id': widget.batchId,
              });
              if (mounted) {
                Navigator.pop(context);
                _loadStudents(); // List refresh aakaan
              }
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: Text('Batch Time :${widget.batchName}', style: const TextStyle(color: Colors.white)),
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
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: Colors.white),
            tooltip: 'Download Excel Report',
            onPressed: () async {

              DateTimeRange? pickedRange = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2024),
                lastDate: DateTime.now(),
                builder: (context, child) {
                  return Theme(
                    data: Theme.of(context).copyWith(
                      colorScheme: const ColorScheme.dark(
                        primary: Color(0xFFC03A7D),
                        onPrimary: Colors.black87,
                        surface: Color(0xFF021126),
                        onSurface: Colors.black87,
                      ),
                    ),
                    child: child!,
                  );
                },
              );


              if (pickedRange != null) {
                // date ne ddyymm formatil change cheyyunnu
                String start = pickedRange.start.toString().split(' ')[0];
                String end = pickedRange.end.toString().split(' ')[0];

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Preparing Excel Report from $start to $end...")),
                );


                await DataBaseHelper.instance.exportToExcelFiltered(
                    widget.batchId,
                    widget.batchName,
                    start,
                    end
                );
              }
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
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
        child: _allStudents.isEmpty
            ? const Center(
            child: Text("No Students Found",
                style: TextStyle(color: Colors.white, fontSize: 18)))
            : ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: _allStudents.length,
          itemBuilder: (context, index) {
            final student = _allStudents[index];
            return Card(
              color: Colors.white10, // Glassy look
              child: ListTile(
                title:
                // Text(student['name'] ?? "",
                //
                //     style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(student['name'] ?? "",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  FutureBuilder<double>(
                    future: DataBaseHelper.instance.getAttendancePercentage(student['id']),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return Text(
                          "${snapshot.data!.toStringAsFixed(1)}%",
                          style: TextStyle(
                            color: snapshot.data! < 75 ? Colors.redAccent : Colors.greenAccent,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
                ],
              ),





                subtitle:
                // Text
                //   (
                //     // student['phone'] ?? ""
                //     (student['phone'] != null && student['phone'].toString().isNotEmpty)
                //         ? student['phone'].toString()
                //         : "No Phone Number",
                //
                //     style: const TextStyle(color: Colors.white70)),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(student['phone'] ?? "No Phone", style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _attendanceButton("P", Colors.green, () => _markAttendance(student['id'], 'Present', 1.0)),
                        _attendanceButton("HD", Colors.orange, () => _markAttendance(student['id'], 'Half Day', 0.5)),
                        _attendanceButton("A", Colors.red, () => _markAttendance(student['id'], 'Absent', 0.0)),
                      ],
                    ),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.edit, color: Colors.white),
                  tooltip: 'Edit Student',
                  onPressed: () async {
                    await _showEditDialog(student);
                    _loadStudents();
                  }

                ),
                leading: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.white),
                  onPressed: () async {
                    await _deleteStudent(student['id']);
                    _loadStudents();
                    // Navigator.pop(context);
                  }
                ),

              ),
            );
          },

        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}