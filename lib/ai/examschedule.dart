import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ExamScheduleScreen extends StatefulWidget {
  final Map<String, String> examSchedule;

  const ExamScheduleScreen({Key? key, required this.examSchedule})
    : super(key: key);

  @override
  State<ExamScheduleScreen> createState() => _ExamScheduleScreenState();
}

class _ExamScheduleScreenState extends State<ExamScheduleScreen> {
  // Store priority levels for each subject (1-10 scale)
  Map<String, double> subjectPriorities = {};

  @override
  void initState() {
    super.initState();
    // Initialize all priorities to medium (5/10)
    for (var subject in widget.examSchedule.keys) {
      subjectPriorities[subject] = 5.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exam Schedule'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        elevation: 4,
        actions: [
          IconButton(icon: const Icon(Icons.sort), onPressed: _showSortOptions),
        ],
      ),
      body: widget.examSchedule.isEmpty
          ? _buildEmptyState()
          : _buildScheduleList(),
      floatingActionButton: FloatingActionButton(
        onPressed: _generateTimetable,
        child: const Icon(Icons.schedule),
        tooltip: 'Generate Study Timetable',
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 20),
          Text(
            'No Exam Schedule Found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Upload a PDF with your exam dates',
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleList() {
    final entries = widget.examSchedule.entries.toList();

    // Sort by date (ascending)
    entries.sort((a, b) => a.value.compareTo(b.value));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final subject = entries[index].key;
        final date = entries[index].value;
        final priority = subjectPriorities[subject] ?? 5.0;

        return _buildExamCard(subject, date, priority, index);
      },
    );
  }

  Widget _buildExamCard(
    String subject,
    String date,
    double priority,
    int index,
  ) {
    final daysUntilExam = _calculateDaysUntil(date);
    final priorityColor = _getPriorityColor(priority);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Subject and Date Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    subject,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getDateColor(daysUntilExam),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _formatDisplayDate(date),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Days until exam
            Text(
              _getDaysUntilText(daysUntilExam),
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),

            const SizedBox(height: 16),

            // Priority Slider
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Priority Level: ${priority.toInt()}/10',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    Icon(
                      _getPriorityIcon(priority),
                      color: priorityColor,
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Slider(
                  value: priority,
                  min: 1,
                  max: 10,
                  divisions: 9,
                  label: priority.toInt().toString(),
                  activeColor: priorityColor,
                  inactiveColor: Colors.grey[300],
                  onChanged: (value) {
                    setState(() {
                      subjectPriorities[subject] = value;
                    });
                  },
                ),

                // Priority description
                Text(
                  _getPriorityDescription(priority),
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper Methods
  int _calculateDaysUntil(String dateStr) {
    try {
      final examDate = DateTime.parse(dateStr);
      final now = DateTime.now();
      final difference = examDate.difference(now);
      return difference.inDays;
    } catch (e) {
      return 999; // Far future if parsing fails
    }
  }

  String _formatDisplayDate(String isoDate) {
    try {
      final date = DateTime.parse(isoDate);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return isoDate;
    }
  }

  Color _getDateColor(int daysUntil) {
    if (daysUntil < 7) return Colors.red; // Less than 1 week
    if (daysUntil < 14) return Colors.orange; // Less than 2 weeks
    if (daysUntil < 30) return Colors.amber; // Less than 1 month
    return Colors.green; // More than 1 month
  }

  Color _getPriorityColor(double priority) {
    if (priority >= 8) return Colors.red;
    if (priority >= 6) return Colors.orange;
    if (priority >= 4) return Colors.amber;
    return Colors.green;
  }

  IconData _getPriorityIcon(double priority) {
    if (priority >= 8) return Icons.warning;
    if (priority >= 6) return Icons.error_outline;
    if (priority >= 4) return Icons.info_outline;
    return Icons.check_circle_outline;
  }

  String _getDaysUntilText(int daysUntil) {
    if (daysUntil < 0) return 'Exam passed';
    if (daysUntil == 0) return 'Exam today!';
    if (daysUntil == 1) return '1 day until exam';
    if (daysUntil < 30) return '$daysUntil days until exam';
    final months = (daysUntil / 30).floor();
    return '$months month${months > 1 ? 's' : ''} until exam';
  }

  String _getPriorityDescription(double priority) {
    if (priority >= 9) return 'Critical - Focus immediately';
    if (priority >= 7) return 'High - Needs significant attention';
    if (priority >= 5) return 'Medium - Regular study needed';
    if (priority >= 3) return 'Low - Can be scheduled later';
    return 'Very low - Minimal focus required';
  }

  void _showSortOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Sort Exams By',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.date_range),
                title: const Text('Date (Earliest First)'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {});
                },
              ),
              ListTile(
                leading: const Icon(Icons.priority_high),
                title: const Text('Priority (High First)'),
                onTap: () {
                  // Implement priority-based sorting
                  Navigator.pop(context);
                  setState(() {});
                },
              ),
              ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text('Days Until Exam'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {});
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _generateTimetable() {
    // Prepare data for AI timetable generation
    final scheduleWithPriority = {
      for (var entry in widget.examSchedule.entries)
        entry.key: {
          'date': entry.value,
          'priority': subjectPriorities[entry.key] ?? 5.0,
          'days_until': _calculateDaysUntil(entry.value),
        },
    };

    // Show loading dialog and call your AI function
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Generating Timetable'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Creating study plan for ${scheduleWithPriority.length} exams...',
            ),
          ],
        ),
      ),
    );

    // Call your existing generateTimetable function
    // generateTimetable(scheduleWithPriority).then((timetable) {
    //   Navigator.pop(context); // Close loading dialog
    //   // Navigate to timetable screen
    // });
  }
}
