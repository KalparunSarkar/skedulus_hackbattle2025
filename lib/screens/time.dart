import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TimeDialApp extends StatelessWidget {
  const TimeDialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const TimeDialScreen(),
    );
  }
}

class TimeDialScreen extends StatefulWidget {
  const TimeDialScreen({super.key});

  @override
  State<TimeDialScreen> createState() => _TimeDialScreenState();
}

class _TimeDialScreenState extends State<TimeDialScreen> {
  int selectedHour = 1;
  int selectedMinute = 0;
  String selectedAmPm = 'AM';

  final List<String> amPmList = ['AM', 'PM'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 236, 168, 53),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Select Time",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Hour Picker
              _buildDial(
                title: "Hour",
                itemCount: 12,
                itemBuilder: (i) => Text(
                  '${i + 1}',
                  style: GoogleFonts.caveatBrush(
                    textStyle: TextStyle(color: Colors.black, fontSize: 28),
                  ),
                ),
                onSelectedItemChanged: (index) {
                  setState(() {
                    selectedHour = index + 1;
                  });
                },
              ),

              // Minute Picker
              _buildDial(
                title: "Minute",
                itemCount: 60,
                itemBuilder: (i) => Text(
                  '$i',
                  style: GoogleFonts.caveatBrush(
                    textStyle: TextStyle(color: Colors.black, fontSize: 28),
                  ),
                ),
                onSelectedItemChanged: (index) {
                  setState(() {
                    selectedMinute = index;
                  });
                },
              ),

              // AM/PM Picker
              _buildDial(
                title: "AM/PM",
                itemCount: amPmList.length,
                itemBuilder: (i) => Text(
                  amPmList[i],
                  style: GoogleFonts.caveatBrush(
                    textStyle: TextStyle(color: Colors.black, fontSize: 28),
                  ),
                ),
                onSelectedItemChanged: (index) {
                  setState(() {
                    selectedAmPm = amPmList[index];
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 40),

          // Display Selected Time
          Text(
            "Selected Time: ${selectedHour.toString().padLeft(2, '0')}:${selectedMinute.toString().padLeft(2, '0')} $selectedAmPm",
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    "Time Set: ${selectedHour.toString().padLeft(2, '0')}:${selectedMinute.toString().padLeft(2, '0')} $selectedAmPm",
                  ),
                ),
              );
            },
            child: const Text("Confirm Time"),
          ),
        ],
      ),
    );
  }

  /// Helper Widget for each dial
  Widget _buildDial({
    required String title,
    required int itemCount,
    required Widget Function(int) itemBuilder,
    required ValueChanged<int> onSelectedItemChanged,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        SizedBox(
          height: 150,
          width: 80,
          child: CupertinoPicker(
            scrollController: FixedExtentScrollController(initialItem: 0),
            itemExtent: 40,
            onSelectedItemChanged: onSelectedItemChanged,
            children: List.generate(
              itemCount,
              (index) => Center(child: itemBuilder(index)),
            ),
          ),
        ),
      ],
    );
  }
}
