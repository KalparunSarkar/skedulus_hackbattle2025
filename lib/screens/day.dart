import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skedulus/widgets/custom_app_bar.dart';
import 'package:skedulus/widgets/oval_painter.dart';
import 'package:skedulus/widgets/rounded_rect.dart';

class SimpleDailyTimetable extends StatefulWidget {
  final DateTime selectedDate;
  const SimpleDailyTimetable({Key? key, required this.selectedDate})
    : super(key: key);
  @override
  State<SimpleDailyTimetable> createState() => _SimpleDailyTimetableState();
}

class _SimpleDailyTimetableState extends State<SimpleDailyTimetable> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 236, 168, 53),
      body: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.only(top: 60.0, bottom: 20.0),
            child: Text(
              "Today's Classes",
              style: GoogleFonts.caveatBrush(
                textStyle: TextStyle(
                  fontSize: 40,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          // Timetable
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 20),
              children: [
                _buildTimetableItem("8:00 AM", "Mathematics"),
                _buildTimetableItem("9:00 AM", "Physics"),
                _buildTimetableItem("10:00 AM", "Chemistry"),
                _buildBreakItem("10:45 AM", "Short Break", Colors.redAccent),
                _buildTimetableItem("11:00 AM", "Biology"),
                _buildBreakItem("12:00 PM", "Lunch Break", Colors.green),
                _buildTimetableItem("1:00 PM", "Computer Science"),
                _buildTimetableItem("2:00 PM", "English"),
                _buildBreakItem("2:45 PM", "Break", Colors.blue),
                _buildTimetableItem("3:00 PM", "Physical Education"),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimetableItem(String time, String subject) {
    return Container(
      height: 80,
      margin: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          // Time - Smaller column
          Container(
            width: 100,
            child: Stack(
              children: [
                CustomPaint(
                  size: Size(double.infinity, double.infinity),
                  painter: RoundedRectanglePainter(
                    Paint()..color = Color.fromARGB(255, 255, 222, 99),
                    borderRadius: 15,
                  ),
                ),
                Center(
                  child: Text(
                    time,
                    style: GoogleFonts.caveatBrush(
                      textStyle: TextStyle(
                        fontSize: 16,
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          // Subject - Larger column
          Expanded(
            child: Stack(
              children: [
                CustomPaint(
                  size: Size(double.infinity, double.infinity),
                  painter: RoundedRectanglePainter(
                    Paint()..color = Color.fromARGB(255, 255, 222, 99),
                    borderRadius: 15,
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Text(
                      subject,
                      style: GoogleFonts.caveatBrush(
                        textStyle: TextStyle(
                          fontSize: 20,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakItem(String time, String breakType, Color breakColor) {
    return Container(
      height: 80,
      margin: EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          // Time - Smaller column
          Container(
            width: 100,
            child: Stack(
              children: [
                CustomPaint(
                  size: Size(double.infinity, double.infinity),
                  painter: RoundedRectanglePainter(
                    Paint()..color = breakColor.withOpacity(0.8),
                    borderRadius: 20, // More rounded for break items
                  ),
                ),
                Center(
                  child: Text(
                    time,
                    style: GoogleFonts.caveatBrush(
                      textStyle: TextStyle(
                        fontSize: 16,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          // Break Type - Larger column with different style
          Expanded(
            child: Stack(
              children: [
                CustomPaint(
                  size: Size(double.infinity, double.infinity),
                  painter: RoundedRectanglePainter(
                    Paint()..color = breakColor,
                    borderRadius: 25, // More circular for break items
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _getBreakIcon(breakType),
                          color: Colors.white,
                          size: 24,
                        ),
                        SizedBox(height: 4),
                        Text(
                          breakType,
                          style: GoogleFonts.caveatBrush(
                            textStyle: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getBreakIcon(String breakType) {
    switch (breakType.toLowerCase()) {
      case 'lunch break':
        return Icons.restaurant;
      case 'short break':
        return Icons.coffee;
      case 'break':
      default:
        return Icons.free_breakfast;
    }
  }
}
