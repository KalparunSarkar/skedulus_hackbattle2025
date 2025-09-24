import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';
import 'package:skedulus/ai/examschedule.dart';
import 'package:skedulus/screens/calendar.dart';
import 'package:skedulus/screens/focus_mode.dart';
import 'package:skedulus/screens/get_started.dart';
import 'package:skedulus/screens/login.dart';
import 'package:skedulus/screens/setup.dart';
import 'package:skedulus/screens/study.dart';
import 'package:skedulus/screens/study2.dart';
import 'package:skedulus/screens/welcome.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Skedulus',
      theme: ThemeData(
        scaffoldBackgroundColor: Color.fromARGB(255, 236, 168, 53),
      ),
      debugShowCheckedModeBanner: false,
      home: SubjectEntryForm(),
      routes: {
        '/welcome': (context) => WelcomeScreen(),
        '/getstarted': (context) => GetStarted(),
        '/login': (context) => LoginScreen(),
        '/setup': (context) => SetUp(),
        '/focus': (context) => FocusModeScreen(),
        '/calendar': (context) => CalendarPage(),
        '/study2': (context) => StudySetupApp(),
        '/study1': (context) => SubjectEntryForm(),
      },
    );
  }
}

class SubjectEntryForm extends StatefulWidget {
  const SubjectEntryForm({super.key});

  @override
  State<SubjectEntryForm> createState() => _SubjectEntryFormState();
}

class _SubjectEntryFormState extends State<SubjectEntryForm> {
  final TextEditingController _subjectController = TextEditingController();
  DateTime? _selectedDate;

  double _priorityValue = 1.0; // 1: Low, 2: Medium, 3: High
  Map<String, Map<String, dynamic>> _examMap = {};

  @override
  void initState() {
    super.initState();
    _loadExamData();
  }

  @override
  void dispose() {
    _subjectController.dispose();
    super.dispose();
  }

  Future<void> _loadExamData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? storedData = prefs.getString('examMap');
    if (storedData != null) {
      setState(() {
        _examMap = Map<String, Map<String, dynamic>>.from(
          (json.decode(storedData) as Map).map(
            (key, value) => MapEntry(key, Map<String, dynamic>.from(value)),
          ),
        );
      });
    }
  }

  Future<void> _saveExamData() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('examMap', json.encode(_examMap));
  }

  // Function to show the date picker
  Future<void> _pickDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _addOrUpdateExam({String? oldSubject}) {
    final subject = _subjectController.text.trim();
    if (subject.isEmpty || _selectedDate == null) return;

    setState(() {
      if (oldSubject != null && oldSubject != subject) {
        _examMap.remove(oldSubject);
      }
      _examMap[subject] = {
        "date": _selectedDate!.toIso8601String(),
        "priority": _priorityValue.toInt(),
      };
    });
    _saveExamData();

    _subjectController.clear();
    _selectedDate = null;
    _priorityValue = 1.0;
  }

  void _editExam(String subject) {
    _subjectController.text = subject;
    _selectedDate = DateTime.parse(_examMap[subject]!['date']);
    _priorityValue = (_examMap[subject]!['priority'] as int).toDouble();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color.fromARGB(255, 255, 222, 99),
        title: Text('Edit Exam', style: TextStyle(color: Colors.black)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: TextField(
                  controller: _subjectController,
                  decoration: InputDecoration(
                    hintText: 'Enter subject name',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                padding: EdgeInsets.all(8),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, color: Colors.deepPurple),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _selectedDate == null
                            ? 'No date selected'
                            : 'Exam Date: ${_formatDate(_selectedDate!)}',
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          color: _selectedDate == null
                              ? Colors.grey
                              : Colors.black,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => _pickDate(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color.fromARGB(255, 75, 57, 129),
                        foregroundColor: Colors.white,
                      ),
                      child: Text('Select Date'),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Priority Level',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Slider(
                value: _priorityValue,
                min: 1.0,
                max: 3.0,
                divisions: 2,
                label: _getPriorityText(_priorityValue),
                activeColor: _getPriorityColor(_priorityValue),
                onChanged: (value) {
                  setState(() {
                    _priorityValue = value;
                  });
                },
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  color: _getPriorityColor(_priorityValue).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: _getPriorityColor(_priorityValue)),
                ),
                child: Text(
                  _getPriorityText(_priorityValue),
                  style: TextStyle(
                    color: _getPriorityColor(_priorityValue),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () {
              _addOrUpdateExam(oldSubject: subject);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Color.fromARGB(255, 75, 57, 129),
            ),
            child: Text('Save'),
          ),
        ],
      ),
    );
  }

  void _deleteExam(String subject) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color.fromARGB(255, 255, 222, 99),
        title: Text('Delete Exam?', style: TextStyle(color: Colors.black)),
        content: Text('Are you sure you want to delete $subject?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _examMap.remove(subject);
              });
              _saveExamData();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text('Delete'),
          ),
        ],
      ),
    );
  }

  String _getPriorityText(double value) {
    if (value <= 1.5) return 'Low Priority';
    if (value <= 2.5) return 'Medium Priority';
    return 'High Priority';
  }

  Color _getPriorityColor(double value) {
    if (value <= 1.5) return const Color.fromARGB(255, 35, 87, 37);
    if (value <= 2.5) return const Color.fromARGB(255, 25, 59, 118);
    return Colors.red;
  }

  String _formatDate(DateTime date) {
    return '${date.day}-${date.month}-${date.year}';
  }

  String _formatDateFromISO(String isoDate) {
    final date = DateTime.parse(isoDate);
    return "${date.day}-${date.month}-${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 236, 168, 53),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                'Add New Subject',
                style: GoogleFonts.caveatBrush(
                  textStyle: const TextStyle(color: Colors.black, fontSize: 64),
                ),
              ),
              SizedBox(height: 20),

              // Rounded Rectangle Form for Subject Name
              Container(
                decoration: BoxDecoration(
                  color: Color.fromARGB(255, 255, 222, 99),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _subjectController,
                  decoration: InputDecoration(
                    hintText: 'Enter subject name',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),
                    prefixIcon: Icon(Icons.school, color: Colors.black),
                  ),
                  style: TextStyle(fontSize: 16),
                ),
              ),
              SizedBox(height: 20),

              // Exam Date Text
              Text(
                'When is your exam?',
                style: GoogleFonts.caveatBrush(
                  textStyle: const TextStyle(
                    color: Color.fromARGB(96, 45, 40, 40),
                    fontSize: 26,
                  ),
                ),
              ),
              SizedBox(height: 10),

              // Date Picker Section
              Container(
                decoration: BoxDecoration(
                  color: Color.fromARGB(255, 255, 222, 99),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 5,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, color: Colors.deepPurple),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _selectedDate == null
                            ? 'No date selected'
                            : 'Exam Date: ${_formatDate(_selectedDate!)}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: _selectedDate == null
                              ? Colors.grey
                              : Colors.black,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => _pickDate(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color.fromARGB(255, 75, 57, 129),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text('Select Date'),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),

              // Priority Slider Section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Priority Level',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: 15),

                  // Priority Indicator
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Low',
                          style: TextStyle(
                            color: Color.fromARGB(255, 35, 87, 37),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'Medium',
                          style: TextStyle(
                            color: Color.fromARGB(255, 25, 59, 118),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          'High',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Slider
                  Container(
                    decoration: BoxDecoration(
                      color: Color.fromARGB(255, 255, 222, 99),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 5,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Slider(
                      value: _priorityValue,
                      min: 1.0,
                      max: 3.0,
                      divisions: 2,
                      label: _getPriorityText(_priorityValue),
                      activeColor: _getPriorityColor(_priorityValue),
                      inactiveColor: Colors.grey[300],
                      onChanged: (value) {
                        setState(() {
                          _priorityValue = value;
                        });
                      },
                    ),
                  ),

                  // Current Priority Display
                  Center(
                    child: Container(
                      margin: EdgeInsets.only(top: 10),
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: _getPriorityColor(
                          _priorityValue,
                        ).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _getPriorityColor(_priorityValue),
                        ),
                      ),
                      child: Text(
                        _getPriorityText(_priorityValue),
                        style: TextStyle(
                          color: _getPriorityColor(_priorityValue),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),

              // Add Exam Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_subjectController.text.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Please enter a subject name'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    if (_selectedDate == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Please select an exam date'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    _addOrUpdateExam();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Exam added successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromARGB(255, 75, 57, 129),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Add Exam',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Exams List Title
              if (_examMap.isNotEmpty) ...[
                Text(
                  'Your Exams (${_examMap.length})',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 10),
              ],

              // Exams List
              _examMap.isEmpty
                  ? Container(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.assignment_outlined,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            SizedBox(height: 10),
                            Text(
                              'No exams added yet.',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[600],
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Add your first exam above!',
                              style: TextStyle(color: Colors.grey[500]),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: _examMap.entries.map((entry) {
                        return Card(
                          margin: EdgeInsets.only(bottom: 12),
                          color: Color.fromARGB(255, 255, 222, 99),
                          elevation: 2,
                          child: ListTile(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            leading: Icon(
                              Icons.school,
                              color: Colors.deepPurple,
                              size: 28,
                            ),
                            title: Text(
                              entry.key,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Text(
                              'Date: ${_formatDateFromISO(entry.value['date'])} • ${_getPriorityText(entry.value['priority'].toDouble())}',
                              style: TextStyle(fontSize: 14),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => _editExam(entry.key),
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteExam(entry.key),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),

              // Next Page Button
              Container(
                margin: EdgeInsets.only(top: 20, bottom: 10),
                child: Center(
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/calendar');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        color: const Color.fromARGB(255, 255, 222, 99),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 5,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Move to next page ->",
                            style: GoogleFonts.caveatBrush(
                              fontSize: 22,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
