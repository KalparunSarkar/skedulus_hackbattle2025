import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const StudySetupApp());
}

class StudySetupApp extends StatelessWidget {
  const StudySetupApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primaryColor: Color.fromARGB(255, 236, 168, 53)),
      home: const StudySetupScreen(),
    );
  }
}

class StudySetupScreen extends StatefulWidget {
  const StudySetupScreen({super.key});

  @override
  State<StudySetupScreen> createState() => _StudySetupScreenState();
}

class _StudySetupScreenState extends State<StudySetupScreen> {
  int selectedHour = 8;
  int selectedMinute = 0;
  String selectedAmPm = 'AM';
  File? selectedFile;
  String? fileName;

  final List<String> amPmList = ['AM', 'PM'];

  Future<void> pickPdfFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.single.path != null) {
        setState(() {
          selectedFile = File(result.files.single.path!);
          fileName = result.files.single.name;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Timetable uploaded successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error picking file: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _confirmSetup() {
    if (selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please upload your timetable PDF'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Study time set for ${selectedHour.toString().padLeft(2, '0')}:${selectedMinute.toString().padLeft(2, '0')} $selectedAmPm',
        ),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ),
    );

    // Navigate to next screen or perform other actions
    // Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 236, 168, 53),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Title
                Text(
                  'Study Setup',
                  style: GoogleFonts.caveatBrush(
                    textStyle: TextStyle(
                      color: Colors.black,
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                SizedBox(height: 8),

                Text(
                  'Set your study preferences',
                  style: GoogleFonts.caveatBrush(
                    textStyle: TextStyle(color: Colors.black54, fontSize: 24),
                  ),
                ),

                SizedBox(height: 40),

                // Time Selection Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        '⏰ Study Start Time',
                        style: GoogleFonts.caveatBrush(
                          textStyle: TextStyle(
                            fontSize: 28,
                            color: Colors.black87,
                          ),
                        ),
                      ),

                      SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Hour Picker
                          _buildTimeDial(
                            title: "Hour",
                            itemCount: 12,
                            itemBuilder: (i) => Text(
                              '${i + 1}',
                              style: GoogleFonts.caveatBrush(
                                textStyle: TextStyle(fontSize: 22),
                              ),
                            ),
                            onSelectedItemChanged: (index) {
                              setState(() {
                                selectedHour = index + 1;
                              });
                            },
                          ),

                          // Minute Picker
                          _buildTimeDial(
                            title: "Minute",
                            itemCount: 60,
                            itemBuilder: (i) => Text(
                              i.toString().padLeft(2, '0'),
                              style: GoogleFonts.caveatBrush(
                                textStyle: TextStyle(fontSize: 22),
                              ),
                            ),
                            onSelectedItemChanged: (index) {
                              setState(() {
                                selectedMinute = index;
                              });
                            },
                          ),

                          // AM/PM Picker
                          _buildTimeDial(
                            title: "AM/PM",
                            itemCount: amPmList.length,
                            itemBuilder: (i) => Text(
                              amPmList[i],
                              style: GoogleFonts.caveatBrush(
                                textStyle: TextStyle(fontSize: 22),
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

                      SizedBox(height: 20),

                      // Selected Time Display
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Color.fromARGB(255, 255, 222, 99),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Text(
                          '${selectedHour.toString().padLeft(2, '0')}:${selectedMinute.toString().padLeft(2, '0')} $selectedAmPm',
                          style: GoogleFonts.caveatBrush(
                            textStyle: TextStyle(
                              fontSize: 24,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 30),

                // PDF Upload Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        '📅 Upload Timetable',
                        style: GoogleFonts.caveatBrush(
                          textStyle: TextStyle(
                            fontSize: 28,
                            color: Colors.black87,
                          ),
                        ),
                      ),

                      SizedBox(height: 20),

                      Container(
                        width: double.infinity,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(
                            color: Colors.grey[300]!,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.picture_as_pdf,
                              size: 40,
                              color: Colors.red,
                            ),
                            SizedBox(height: 10),

                            if (fileName != null)
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text(
                                    fileName!,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                            else
                              Text(
                                'No PDF selected',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                          ],
                        ),
                      ),

                      SizedBox(height: 20),

                      // Upload Button
                      Container(
                        width: double.infinity,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color.fromARGB(255, 236, 168, 53),
                              Color.fromARGB(255, 255, 222, 99),
                            ],
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                          ),
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.orange.withOpacity(0.3),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: TextButton(
                          onPressed: pickPdfFile,
                          style: TextButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.upload_file, color: Colors.black),
                              SizedBox(width: 10),
                              Text(
                                'Choose PDF File',
                                style: GoogleFonts.caveatBrush(
                                  textStyle: TextStyle(
                                    color: Colors.black,
                                    fontSize: 24,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 40),

                // Confirm Button
                Container(
                  width: double.infinity,
                  height: 70,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.deepPurple, Colors.purple],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurple.withOpacity(0.3),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextButton(
                    onPressed: _confirmSetup,
                    style: TextButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: Text(
                      'Complete Setup',
                      style: GoogleFonts.caveatBrush(
                        textStyle: TextStyle(color: Colors.white, fontSize: 28),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Custom Time Dial Widget
  Widget _buildTimeDial({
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
          style: GoogleFonts.caveatBrush(
            textStyle: TextStyle(fontSize: 20, color: Colors.black87),
          ),
        ),
        SizedBox(height: 8),
        Container(
          height: 120,
          width: 80,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: CupertinoPicker(
            scrollController: FixedExtentScrollController(
              initialItem: title == "Hour" ? 7 : 0,
            ),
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
