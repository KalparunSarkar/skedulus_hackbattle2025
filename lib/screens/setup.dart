import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skedulus/widgets/oval_painter.dart';
import 'package:skedulus/widgets/rounded_rect.dart';

class SetUp extends StatefulWidget {
  const SetUp({super.key});

  @override
  State<SetUp> createState() => _SetUpState();
}

class _SetUpState extends State<SetUp> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 236, 168, 53),
      body: Stack(
        children: [
          // Background ovals
          SizedBox.expand(
            child: CustomPaint(
              painter: EdgeOvalsPainter(ovalWidth: 500, ovalHeight: 200),
            ),
          ),

          // Main content
          Center(
            child: Column(
              children: [
                SizedBox(height: 120),
                Text(
                  'Set Up',
                  style: GoogleFonts.caveatBrush(
                    textStyle: const TextStyle(
                      color: Colors.black,
                      fontSize: 64,
                    ),
                  ),
                ),
                SizedBox(height: 40),
                SizedBox(
                  height: 100,
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Center(
                            child: CustomPaint(
                              size: Size(
                                MediaQuery.of(context).size.width * 0.8,
                                70,
                              ),
                              painter: RoundedRectanglePainter(
                                Paint()
                                  ..color = const Color.fromARGB(
                                    255,
                                    255,
                                    222,
                                    99,
                                  ),
                                borderRadius: 15,
                              ),
                            ),
                          ),
                        ),
                        Center(
                          child: TextButton(
                            onPressed: () {
                              Navigator.pushNamed(context, '/focus');
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.all(8),
                              minimumSize: Size(
                                MediaQuery.of(context).size.width * 0.8,
                                70,
                              ),
                            ),
                            child: Text(
                              'Focus Mode',
                              style: GoogleFonts.caveatBrush(
                                textStyle: const TextStyle(
                                  fontSize: 40,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),
                SizedBox(
                  height: 100,
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.7,
                    child: Stack(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Center(
                            child: CustomPaint(
                              size: Size(
                                MediaQuery.of(context).size.width * 0.8,
                                70,
                              ),
                              painter: RoundedRectanglePainter(
                                Paint()
                                  ..color = const Color.fromARGB(
                                    255,
                                    255,
                                    222,
                                    99,
                                  ),
                                borderRadius: 15,
                              ),
                            ),
                          ),
                        ),
                        Center(
                          child: TextButton(
                            onPressed: () {
                              Navigator.pushNamed(context, '/calendar');
                            },
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.all(8),
                              minimumSize: Size(
                                MediaQuery.of(context).size.width * 0.8,
                                70,
                              ),
                            ),
                            child: Text(
                              'Schedule Planner',
                              style: GoogleFonts.caveatBrush(
                                textStyle: const TextStyle(
                                  fontSize: 40,
                                  color: Colors.black,
                                ),
                              ),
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
        ],
      ),
    );
  }
}
