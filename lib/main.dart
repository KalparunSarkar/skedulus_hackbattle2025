import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:skedulus/ai/examschedule.dart';
import 'package:skedulus/screens/calendar.dart';
import 'package:skedulus/screens/focus_mode.dart';
import 'package:skedulus/screens/get_started.dart';
import 'package:skedulus/screens/login.dart';
import 'package:skedulus/screens/setup.dart';
import 'package:skedulus/screens/study.dart';
import 'package:skedulus/screens/study2.dart';
import 'package:skedulus/screens/welcome.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Skedulus',
      theme: ThemeData(
        scaffoldBackgroundColor: Color.fromARGB(255, 236, 168, 53),
      ),
      debugShowCheckedModeBanner: false,
      home: FocusModeScreen(),
      routes: {
        '/welcome': (context) => WelcomeScreen(),
        '/getstarted': (context) => GetStarted(),
        '/login': (context) => LoginScreen(),
        '/setup': (context) => SetUp(),
        '/focus': (context) => FocusModeScreen(),
        '/calendar': (context) => CalendarPage(),
        '/study2': (context) => StudySetupApp(),
        '/study1': (context) => SubjectEntryForm(),
      },
    );
  }
}
