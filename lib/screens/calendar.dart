import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skedulus/screens/day.dart';
import 'package:skedulus/services/examservice.dart';
import 'package:skedulus/widgets/oval_painter.dart';

class CalendarPage extends StatefulWidget {
  @override
  _CalendarPageState createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  final int totalDays = 30; // Example month with 30 days
  final ExamDataService _examService = ExamDataService();
  List<DateTime> _examDates = [];
  DateTime _currentMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadExamData();
  }

  Future<void> _loadExamData() async {
    await _examService.loadExamData();
    setState(() {
      _examDates = _examService.getExamDates();
    });
  }

  Color _getDateColor(int day) {
    final displayDate = DateTime(_currentMonth.year, _currentMonth.month, day);
    final examCount = _examService.getExamCountForDate(displayDate);

    if (examCount > 0) {
      // Darker color based on number of exams
      final intensity = (examCount * 40).clamp(0, 255);
      return Color.fromARGB(255, 255 - intensity, 165 - (intensity ~/ 2), 0);
    }

    return Colors.orange.shade200;
  }

  double _getDateElevation(int day) {
    final displayDate = DateTime(_currentMonth.year, _currentMonth.month, day);
    final examCount = _examService.getExamCountForDate(displayDate);
    return examCount > 0 ? 8.0 : 3.0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 236, 168, 53),
      body: Stack(
        children: [
          // Background with abstract shapes
          SizedBox.expand(
            child: CustomPaint(
              painter: EdgeOvalsPainter(ovalWidth: 500, ovalHeight: 200),
            ),
          ),
          // Foreground content
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 50),
              // Title
              Text(
                "Calendar",
                style: GoogleFonts.caveatBrush(
                  textStyle: TextStyle(color: Colors.black, fontSize: 45),
                ),
              ),
              SizedBox(height: 20),
              // Month and Year
              Text(
                "${_getMonthName(_currentMonth.month)} ${_currentMonth.year}",
                style: GoogleFonts.caveatBrush(
                  textStyle: TextStyle(color: Colors.black, fontSize: 35),
                ),
              ),
              SizedBox(height: 20),
              // Month navigation
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back_ios),
                      onPressed: () {
                        setState(() {
                          _currentMonth = DateTime(
                            _currentMonth.year,
                            _currentMonth.month - 1,
                          );
                        });
                      },
                    ),
                    IconButton(
                      icon: Icon(Icons.arrow_forward_ios),
                      onPressed: () {
                        setState(() {
                          _currentMonth = DateTime(
                            _currentMonth.year,
                            _currentMonth.month + 1,
                          );
                        });
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: 10),
              // Days of the week row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: ["Sun", "Mon", "Tue", "Wed", "Thur", "Fri", "Sat"]
                      .map(
                        (day) => Text(
                          day,
                          style: GoogleFonts.caveatBrush(
                            textStyle: TextStyle(
                              color: Colors.black,
                              fontSize: 25,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              // Dates Grid
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7, // 7 days in a week
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: _getDaysInMonth(
                      _currentMonth.year,
                      _currentMonth.month,
                    ),
                    itemBuilder: (context, index) {
                      int day = index + 1;
                      final displayDate = DateTime(
                        _currentMonth.year,
                        _currentMonth.month,
                        day,
                      );
                      final examCount = _examService.getExamCountForDate(
                        displayDate,
                      );

                      return Stack(
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _getDateColor(day),
                              shape: CircleBorder(),
                              padding: EdgeInsets.all(8),
                              elevation: _getDateElevation(day),
                            ),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SimpleDailyTimetable(
                                    selectedDate: displayDate,
                                  ),
                                ),
                              );
                            },
                            child: Text(
                              "$day",
                              style: GoogleFonts.caveatBrush(
                                textStyle: TextStyle(
                                  color: examCount > 0
                                      ? Colors.white
                                      : Colors.black,
                                  fontSize: 25,
                                  fontWeight: examCount > 0
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                          if (examCount > 0)
                            Positioned(
                              top: 5,
                              right: 5,
                              child: Container(
                                padding: EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  examCount.toString(),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              // Footer text
              Padding(
                padding: const EdgeInsets.only(bottom: 150),
                child: Text(
                  "Click on the dates to view the schedule",
                  style: GoogleFonts.caveatBrush(
                    textStyle: TextStyle(color: Colors.black, fontSize: 25),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  int _getDaysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  String _getMonthName(int month) {
    switch (month) {
      case 1:
        return 'January';
      case 2:
        return 'February';
      case 3:
        return 'March';
      case 4:
        return 'April';
      case 5:
        return 'May';
      case 6:
        return 'June';
      case 7:
        return 'July';
      case 8:
        return 'August';
      case 9:
        return 'September';
      case 10:
        return 'October';
      case 11:
        return 'November';
      case 12:
        return 'December';
      default:
        return '';
    }
  }
}
