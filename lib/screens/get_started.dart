import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skedulus/widgets/oval_painter.dart';
import 'package:skedulus/widgets/rounded_rect.dart';

class GetStarted extends StatefulWidget {
  const GetStarted({super.key});

  @override
  State<GetStarted> createState() => _GetStartedState();
}

class _GetStartedState extends State<GetStarted> {
  double iconSize = 28.0;

  Widget _buildSection(String title, String subtitle, IconData icon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: GoogleFonts.caveatBrush(
            textStyle: const TextStyle(color: Colors.black, fontSize: 36),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: GoogleFonts.roboto(
            textStyle: const TextStyle(color: Colors.black87, fontSize: 16),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Container(
          height: 65,
          width: 220,
          child: Stack(
            children: [
              CustomPaint(
                size: const Size(220, 65),
                painter: RoundedRectanglePainter(
                  Paint()..color = Color.fromARGB(255, 255, 222, 99),
                  borderRadius: 15,
                ),
              ),
              Positioned.fill(
                child: Align(
                  alignment: Alignment.center,
                  child: Icon(icon, color: Colors.black, size: iconSize),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Scaffold(
        backgroundColor: const Color.fromARGB(255, 236, 168, 53),
        body: SafeArea(
          child: Stack(
            children: [
              // Background ovals
              SizedBox.expand(
                child: CustomPaint(
                  painter: EdgeOvalsPainter(ovalWidth: 350, ovalHeight: 120),
                ),
              ),

              // Main content
              Column(
                children: [
                  const SizedBox(height: 20),
                  Text(
                    "Let's get started!",
                    style: GoogleFonts.caveatBrush(
                      textStyle: const TextStyle(
                        color: Colors.black,
                        fontSize: 42,
                      ),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "This app will help you accomplish 4 tasks:",
                    style: GoogleFonts.caveatBrush(
                      textStyle: const TextStyle(
                        color: Colors.black,
                        fontSize: 24,
                      ),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),

                  // Centered info items
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildSection(
                            'Study',
                            'Focus better and learn effectively',
                            Icons.library_books,
                          ),
                          const SizedBox(height: 24),
                          _buildSection(
                            'Stay Healthy',
                            'Track habits & stay fit',
                            Icons.favorite,
                          ),
                          const SizedBox(height: 24),
                          _buildSection(
                            'Schedule',
                            'Organize your daily tasks',
                            Icons.schedule,
                          ),
                          const SizedBox(height: 24),
                          _buildSection(
                            'Relax',
                            'Take breaks and recharge',
                            Icons.spa,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Button at bottom
                  Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: TextButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/setup');
                      },
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          color: const Color.fromARGB(255, 255, 222, 99),
                        ),
                        child: Text(
                          "Move to next page ->",
                          style: GoogleFonts.caveatBrush(
                            fontSize: 22,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}


//code for vertical info boxes