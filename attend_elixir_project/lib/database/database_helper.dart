import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DataBaseHelper {
  static final DataBaseHelper instance = DataBaseHelper._init();
  static Database? _database;

  DataBaseHelper._init();

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await initDB();
    return _database!;
  }

  Future<Database> initDB() async {


    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    // String path = join(await getDatabasesPath(), "attendance.db");
    String path = join(await getDatabasesPath(), "attendance_v2.db");
    return await openDatabase(
      path,
      version: 4,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys=ON');
      },
        onCreate: (db, version) async {
          // 1. Batch Table
          await db.execute('''
          CREATE TABLE batch(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            batch_name TEXT,
            course_name TEXT,
            start_date TEXT,
            end_date TEXT
          )
        ''');

          // 2. Student Table
          await db.execute('''
          CREATE TABLE student(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            phone TEXT,
            batch_id INTEGER,
            FOREIGN KEY (batch_id) REFERENCES batch (id) ON DELETE CASCADE
          )
        ''');

        //   // 3. Attendance Table
        //   await db.execute('''
        //   CREATE TABLE attendance(
        //     id INTEGER PRIMARY KEY AUTOINCREMENT,
        //     student_id INTEGER,
        //     date TEXT,
        //     status TEXT,
        //     FOREIGN KEY (student_id) REFERENCES student (id) ON DELETE CASCADE
        //   )
        // ''');


          await db.execute('''
  CREATE TABLE attendance(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    student_id INTEGER,
    date TEXT,
    status TEXT, 
    value REAL, -- 1.0 (Present), 0.5 (Half Day), 0.0 (Absent)
    FOREIGN KEY (student_id) REFERENCES student (id) ON DELETE CASCADE
  )
''');

await db.execute(
  '''
  CREATE TABLE admin(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT,
  password TEXT,
  email TEXT
  )
  
  '''
);


      }

    );
  }

  Future<bool> isDatabaseEmpty() async {
    final db = await instance.database;

    var count = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM admin')
    );

    return count == 0;
  }




  Future<int> insertBatch(Map<String, dynamic> row) async {
    Database db = await instance.database;

    return await db.insert(
      'batch',
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getAllBatches() async {
    Database db = await instance.database;
    return await db.query('batch');
  }
  Future<int> deleteBatch(int id) async {
    Database db = await instance.database;

    return await db.delete(
      'batch',
      where: 'id = ?',
      whereArgs: [id],
    );
  }


  Future<int> insertStudent(Map<String, dynamic> row) async {
    Database db = await instance.database;
    return await db.insert('student', row);
  }

  Future<int> deleteStudent(int id) async {
    Database db = await instance.database;

    return await db.delete(
      'student',
      where: 'id = ?', // ethu id
      whereArgs: [id], // user kodukkunna id
    );
  }


  //oro days attndnce
  Future<int> markAttendance(Map<String, dynamic> row) async {
    Database db = await instance.database;
    return await db.insert('attendance', row,
        conflictAlgorithm: ConflictAlgorithm.replace );// ഒരേ ഡേറ്റിൽ വീണ്ടും വന്നാൽ പഴയത് മാറ്റി പുതിയത് സേവ് ചെയ്യും);
  }

//   student wise attenttence
  Future<double> getAttendancePercentage(int studentId) async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> result = await db.rawQuery('''
    SELECT SUM(value) as total_present, COUNT(*) as total_days 
    FROM attendance WHERE student_id = ?
  ''', [studentId]);

    double totalPresent = result[0]['total_present'] ?? 0.0;
    int totalDays = result[0]['total_days'] ?? 0;

    if (totalDays == 0) return 0.0;
    return (totalPresent / totalDays) * 100;
  }

  // Future<List<Map<String, dynamic>>> searchAttendanceRecords(
  //     String studentName, String batchName, String courseName) async {
  //   final db = await instance.database;
  //
  //   return await db.rawQuery('''
  //   SELECT s.name as student_name, b.batch_name, b.course_name, a.date, a.status, a.value
  //   FROM attendance a
  //   JOIN student s ON a.student_id = s.id
  //   JOIN batch b ON s.batch_id = b.id
  //   WHERE s.name LIKE ?
  //   AND b.batch_name LIKE ?
  //   AND b.course_name LIKE ?
  //   ORDER BY a.date DESC
  // ''', ['%$studentName%', '%$batchName%', '%$courseName%']);
  // }




  Future<List<Map<String, dynamic>>> searchAttendanceRecords(
      String studentName, String batchName, String courseName) async {
    final db = await instance.database;

    return await db.rawQuery('''
    SELECT s.id as student_id, s.name as student_name, b.batch_name, b.course_name, a.date, a.status, a.value
    FROM attendance a
    JOIN student s ON a.student_id = s.id
    JOIN batch b ON s.batch_id = b.id
    WHERE s.name LIKE ? 
    AND b.batch_name LIKE ? 
    AND b.course_name LIKE ?
    ORDER BY a.date DESC
  ''', ['%$studentName%', '%$batchName%', '%$courseName%']);
  }




// limted timele list
  Future<List<Map<String, dynamic>>> getBatchAttendanceReport(int batchId, String startDate, String endDate) async {
    Database db = await instance.database;
    return await db.rawQuery('''
    SELECT s.name, a.date, a.status, a.value 
    FROM attendance a
    JOIN student s ON a.student_id = s.id
    WHERE s.batch_id = ? AND a.date BETWEEN ? AND ?
    ORDER BY a.date DESC
  ''', [batchId, startDate, endDate]);
  }



  Future<double> getAttendancePercentageByDate(int studentId, String startDate, String endDate) async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> result = await db.rawQuery('''
    SELECT SUM(value) as total_present, COUNT(*) as total_days 
    FROM attendance 
    WHERE student_id = ? AND date BETWEEN ? AND ?
  ''', [studentId, startDate, endDate]);

    if (result.isEmpty || result[0]['total_days'] == 0 || result[0]['total_present'] == null) return 0.0;

    double totalPresent = double.parse(result[0]['total_present'].toString());
    int totalDays = result[0]['total_days'];
    return (totalPresent / totalDays) * 100;
  }



  Future<List<Map<String, dynamic>>> getStudentsByBatch(int batchId) async {
    Database db = await instance.database;
    return await db.query(
      'student',
      where: 'batch_id = ?',
      whereArgs: [batchId],
    );
  }

// 2. സ്റ്റുഡന്റ് ഡാറ്റ അപ്‌ഡേറ്റ് ചെയ്യാൻ
  Future<int> updateStudent(Map<String, dynamic> row) async {
    Database db = await instance.database;
    int id = row['id'];
    return await db.update(
      'student',
      row,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  Future<int> insertAdmin(Map<String, dynamic> row) async {
    final db = await instance.database;
    return await db.insert(
      'admin',
      row,
      conflictAlgorithm: ConflictAlgorithm.replace, // duplicate vannal replace cheyyum
    );
  }

  Future<List<Map<String, dynamic>>> getAdmin() async {
    final db = await instance.database;

    return await db.query('admin');
  }
  // Change the return type to Future<int>
  Future<int> clearAdmin() async {
    final db = await instance.database;

    // db.delete returns the count of deleted rows
    return await db.delete('admin');
  }




  Future<void> exportToExcelFiltered(int batchId, String batchName, String startDate, String endDate) async {
    final db = await instance.database;

    // filter by date
    final List<Map<String, dynamic>> data = await db.rawQuery('''
      SELECT s.name, a.date, a.status, a.value 
      FROM attendance a
      JOIN student s ON a.student_id = s.id
      WHERE s.batch_id = ? AND a.date BETWEEN ? AND ?
      ORDER BY a.date DESC
    ''', [batchId, startDate, endDate]);

    var excel = Excel.createExcel();
    Sheet sheetObject = excel['Attendance Report'];

    sheetObject.appendRow([
      TextCellValue('Student Name'),
      TextCellValue('Date'),
      TextCellValue('Status'),
      TextCellValue('Weightage'),
    ]);

    for (var row in data) {
      sheetObject.appendRow([
        TextCellValue(row['name']?.toString() ?? ""),
        TextCellValue(row['date']?.toString() ?? ""),
        TextCellValue(row['status']?.toString() ?? ""),
        DoubleCellValue(double.tryParse(row['value'].toString()) ?? 0.0),
      ]);
    }

    var fileBytes = excel.save();
    if (fileBytes != null) {
      final directory = await getApplicationDocumentsDirectory();
      final filePath = "${directory.path}/Attendance_${batchName}_${startDate}_to_${endDate}.xlsx";
      final file = File(filePath);
      await file.writeAsBytes(fileBytes);
      await Share.shareXFiles([XFile(filePath)], text: 'Attendance Report ($startDate to $endDate)');
    }
  }



  }








