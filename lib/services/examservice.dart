// exam_data_service.dart
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class ExamDataService {
  static final ExamDataService _instance = ExamDataService._internal();
  factory ExamDataService() => _instance;
  ExamDataService._internal();

  Map<String, Map<String, dynamic>> _examMap = {};
  Map<DateTime, List<Map<String, dynamic>>> _dailyEvents = {};

  // Load exam data from SharedPreferences
  Future<void> loadExamData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? storedData = prefs.getString('examMap');
    if (storedData != null) {
      _examMap = Map<String, Map<String, dynamic>>.from(
        (json.decode(storedData) as Map).map(
          (key, value) => MapEntry(key, Map<String, dynamic>.from(value)),
        ),
      );
      _processDailyEvents();
    }
  }

  // Process exams into daily events
  void _processDailyEvents() {
    _dailyEvents.clear();
    _examMap.forEach((subject, data) {
      final date = DateTime.parse(data['date']);
      final dayKey = DateTime(date.year, date.month, date.day);

      if (!_dailyEvents.containsKey(dayKey)) {
        _dailyEvents[dayKey] = [];
      }

      _dailyEvents[dayKey]!.add({
        'subject': subject,
        'priority': data['priority'],
        'time': 'Exam Day', // You can customize this
      });
    });
  }

  // Get events for a specific date
  List<Map<String, dynamic>> getEventsForDate(DateTime date) {
    final dayKey = DateTime(date.year, date.month, date.day);
    return _dailyEvents[dayKey] ?? [];
  }

  // Get all exam dates
  List<DateTime> getExamDates() {
    return _dailyEvents.keys.toList();
  }

  // Get exam count for a date (for circle darkness)
  int getExamCountForDate(DateTime date) {
    final dayKey = DateTime(date.year, date.month, date.day);
    return _dailyEvents[dayKey]?.length ?? 0;
  }

  // Get all exams for the schedule page
  Map<String, Map<String, dynamic>> getAllExams() {
    return Map.from(_examMap);
  }
}
