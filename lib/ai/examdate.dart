import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Exam Date Tracker', home: ExamTrackerPage());
  }
}

class ExamTrackerPage extends StatefulWidget {
  @override
  _ExamTrackerPageState createState() => _ExamTrackerPageState();
}

class _ExamTrackerPageState extends State<ExamTrackerPage> {
  final TextEditingController _subjectController = TextEditingController();
  DateTime? _selectedDate;
  double _priority = 1;

  Map<String, Map<String, dynamic>> _examMap = {};

  @override
  void initState() {
    super.initState();
    _loadExamData();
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

  Future<void> _pickDate() async {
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
        "priority": _priority.toInt(),
      };
    });
    _saveExamData();

    _subjectController.clear();
    _selectedDate = null;
    _priority = 1;
  }

  void _editExam(String subject) {
    _subjectController.text = subject;
    _selectedDate = DateTime.parse(_examMap[subject]!['date']);
    _priority = (_examMap[subject]!['priority'] as int).toDouble();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Exam'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _subjectController,
              decoration: InputDecoration(labelText: 'Subject'),
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Text(
                  _selectedDate == null
                      ? 'No date selected'
                      : 'Date: ${_selectedDate!.day}-${_selectedDate!.month}-${_selectedDate!.year}',
                ),
                Spacer(),
                ElevatedButton(
                  onPressed: _pickDate,
                  child: Text('Select Date'),
                ),
              ],
            ),
            SizedBox(height: 20),
            Text('Priority: ${_priority.toInt()}'),
            Slider(
              value: _priority,
              min: 1,
              max: 5,
              divisions: 4,
              label: _priority.toInt().toString(),
              onChanged: (value) {
                setState(() {
                  _priority = value;
                });
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              _addOrUpdateExam(oldSubject: subject);
              Navigator.pop(context);
            },
            child: Text('Save'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _deleteExam(String subject) {
    setState(() {
      _examMap.remove(subject);
    });
    _saveExamData();
  }

  String _formatDate(String isoDate) {
    final date = DateTime.parse(isoDate);
    return "${date.day}-${date.month}-${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Exam Date Tracker')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _subjectController,
              decoration: InputDecoration(labelText: 'Subject'),
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Text(
                  _selectedDate == null
                      ? 'No date selected'
                      : 'Date: ${_selectedDate!.day}-${_selectedDate!.month}-${_selectedDate!.year}',
                ),
                Spacer(),
                ElevatedButton(
                  onPressed: _pickDate,
                  child: Text('Select Date'),
                ),
              ],
            ),
            SizedBox(height: 20),
            Text('Priority: ${_priority.toInt()}'),
            Slider(
              value: _priority,
              min: 1,
              max: 5,
              divisions: 4,
              label: _priority.toInt().toString(),
              onChanged: (value) {
                setState(() {
                  _priority = value;
                });
              },
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _addOrUpdateExam,
              child: Text('Add Exam'),
            ),
            SizedBox(height: 20),
            Expanded(
              child: _examMap.isEmpty
                  ? Center(child: Text('No exams added yet.'))
                  : ListView(
                      children: _examMap.entries.map((entry) {
                        return ListTile(
                          title: Text(entry.key),
                          subtitle: Text(
                            'Exam Date: ${_formatDate(entry.value['date'])}, Priority: ${entry.value['priority']}',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit),
                                onPressed: () => _editExam(entry.key),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete),
                                onPressed: () => _deleteExam(entry.key),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
