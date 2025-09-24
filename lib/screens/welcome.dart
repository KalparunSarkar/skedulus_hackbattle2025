import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skedulus/widgets/oval_painter.dart';
import 'package:skedulus/widgets/rounded_rect.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Material(
      child: Scaffold(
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
                    'Welcome!',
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
                                Navigator.pushNamed(context, '/login');
                              },
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.all(8),
                                minimumSize: Size(
                                  MediaQuery.of(context).size.width * 0.8,
                                  70,
                                ),
                              ),
                              child: Text(
                                'Login',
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
                                //Navigator.pushNamed(context, '/customer');
                              },
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.all(8),
                                minimumSize: Size(
                                  MediaQuery.of(context).size.width * 0.8,
                                  70,
                                ),
                              ),
                              child: Text(
                                'Sign up',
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
                  SizedBox(
                    height: 180,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        '"The journey of a thousand miles begins with a single step."',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.caveatBrush(
                          textStyle: TextStyle(
                            color: Color.fromARGB(255, 17, 63, 103),
                            fontSize: 32,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
