import 'dart:async';
import 'package:flutter/material.dart';
import 'package:skedulus/widgets/oval_painter.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io' show Platform;

class FocusModeScreen extends StatefulWidget {
  const FocusModeScreen({super.key});

  @override
  State<FocusModeScreen> createState() => _FocusModeScreenState();
}

class _FocusModeScreenState extends State<FocusModeScreen>
    with WidgetsBindingObserver {
  int totalSeconds = 0;
  int remainingSeconds = 0;
  Timer? timer;
  bool isRunning = false;

  final TextEditingController hoursCtrl = TextEditingController();
  final TextEditingController minutesCtrl = TextEditingController();
  final TextEditingController secondsCtrl = TextEditingController();

  // 🎵 Audio player
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool isPlaying = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    timer?.cancel();
    _audioPlayer.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      // App went to background - pause timer?
      // Or keep it running depending on your needs
    }
  }

  void startTimer() {
    if (remainingSeconds == 0) return;
    if (timer != null && timer!.isActive) return;

    setState(() {
      isRunning = true;
    });

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (remainingSeconds > 0) {
        setState(() => remainingSeconds--);
      } else {
        t.cancel();
        setState(() {
          isRunning = false;
        });
        // Timer completed - show popup
        _showTimerCompletePopup();
      }
    });
  }

  void _showTimerCompletePopup() {
    // Use a slight delay to ensure the UI updates before showing the dialog
    Future.delayed(const Duration(milliseconds: 100), () {
      showDialog(
        context: context,
        barrierDismissible: false, // User must tap button to close
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text("Time's Up! ⏰"),
            content: const Text(
              "Your focus session has ended. Great job!",
              style: TextStyle(fontSize: 16),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    });
  }

  void pauseTimer() {
    timer?.cancel();
    setState(() {
      isRunning = false;
    });
  }

  void resetTimer() {
    timer?.cancel();
    setState(() {
      remainingSeconds = totalSeconds;
      isRunning = false;
    });
  }

  void setTimerFromInput() {
    int h = int.tryParse(hoursCtrl.text) ?? 0;
    int m = int.tryParse(minutesCtrl.text) ?? 0;
    int s = int.tryParse(secondsCtrl.text) ?? 0;

    // Validate input
    if (h < 0 || m < 0 || s < 0 || m >= 60 || s >= 60) {
      _showErrorDialog(
        "Please enter valid time values:\n- Hours: 0+\n- Minutes: 0-59\n- Seconds: 0-59",
      );
      return;
    }

    totalSeconds = (h * 3600) + (m * 60) + s;

    if (totalSeconds == 0) {
      _showErrorDialog("Please set a timer greater than 0 seconds");
      return;
    }

    setState(() {
      remainingSeconds = totalSeconds;
      isRunning = false;
    });

    // Auto-stop music when setting new timer
    if (isPlaying) {
      toggleMusic();
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Invalid Input"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  String formatTime(int seconds) {
    int hours = seconds ~/ 3600;
    int minutes = (seconds % 3600) ~/ 60;
    int secs = seconds % 60;

    if (hours > 0) {
      return "${hours.toString().padLeft(2, '0')}:"
          "${minutes.toString().padLeft(2, '0')}:"
          "${secs.toString().padLeft(2, '0')}";
    } else {
      return "${minutes.toString().padLeft(2, '0')}:"
          "${secs.toString().padLeft(2, '0')}";
    }
  }

  // 🎵 Play / Pause loop music
  Future<void> toggleMusic() async {
    try {
      if (isPlaying) {
        await _audioPlayer.stop();
      } else {
        await _audioPlayer.setReleaseMode(ReleaseMode.loop);
        await _audioPlayer.play(AssetSource("music.mp3"));
      }
      setState(() {
        isPlaying = !isPlaying;
      });
    } catch (e) {
      _showErrorDialog("Could not play music: $e");
    }
  }

  // 🔕 Enable Focus Mode (DND) - Platform-specific implementation
  Future<void> enableFocusMode() async {
    if (Platform.isAndroid) {
      await _enableDNDAndroid();
    } else if (Platform.isIOS) {
      await _enableDNDiOS();
    } else {
      _showErrorDialog("Focus mode not supported on this platform");
    }
  }

  // Android implementation
  Future<void> _enableDNDAndroid() async {
    try {
      // Check if notification permission is granted
      var status = await Permission.notification.status;
      if (!status.isGranted) {
        status = await Permission.notification.request();
        if (!status.isGranted) {
          _showErrorDialog(
            "Notification permission is required for DND features",
          );
          return;
        }
      }

      // Launch Android Do Not Disturb settings
      final intent = AndroidIntent(
        action: 'android.settings.ZEN_MODE_SETTINGS',
      );
      await intent.launch();

      _showDNDInstructions(true);
    } catch (e) {
      _showErrorDialog("Could not open DND settings: $e");
    }
  }

  // iOS implementation
  Future<void> _enableDNDiOS() async {
    try {
      // For iOS, we can only open the Settings app or Focus settings deep link
      const url =
          'App-Prefs:root=DO_NOT_DISTURB'; // iOS Focus settings deep link
      const fallbackUrl = 'app-settings:'; // General settings fallback

      if (await canLaunchUrl(Uri.parse(url))) {
        await launchUrl(Uri.parse(url));
      } else if (await canLaunchUrl(Uri.parse(fallbackUrl))) {
        await launchUrl(Uri.parse(fallbackUrl));
      } else {
        // Final fallback - show instructions
        _showDNDInstructions(false);
        return;
      }

      _showDNDInstructions(false);
    } catch (e) {
      _showErrorDialog("Could not open Focus settings: $e");
    }
  }

  void _showDNDInstructions(bool isAndroid) {
    String title = isAndroid ? "Enable Do Not Disturb" : "Enable Focus Mode";
    String instructions = isAndroid
        ? "Please enable Do Not Disturb mode in the system settings:\n\n"
              "1. Turn on DND\n"
              "2. Set duration if needed\n"
              "3. Return to the app\n\n"
              "This will help minimize distractions during your focus session."
        : "Please enable Focus Mode on your iPhone:\n\n"
              "1. Open Control Center (swipe down from top-right)\n"
              "2. Tap the Focus button\n"
              "3. Choose a Focus mode or create a new one\n"
              "4. Return to the app\n\n"
              "This will help minimize distractions during your focus session.";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(instructions),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double progress = totalSeconds > 0 ? (remainingSeconds / totalSeconds) : 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF4A323),
      body: SafeArea(
        child: Stack(
          children: [
            // Top yellow blob
            SizedBox.expand(
              child: CustomPaint(
                painter: EdgeOvalsPainter(ovalWidth: 500, ovalHeight: 200),
              ),
            ),

            // Main content
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Focus Mode",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      fontFamily: "ComicNeue",
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Timer progress bar
                  SizedBox(
                    height: 280,
                    width: 280,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 12,
                          backgroundColor: const Color(0xFFFFD35A),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.black,
                          ),
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              formatTime(remainingSeconds),
                              style: const TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                fontFamily: "ComicNeue",
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              isRunning ? "Running..." : "Ready",
                              style: const TextStyle(
                                fontSize: 16,
                                fontFamily: "ComicNeue",
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Input fields
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: hoursCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Hours",
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: minutesCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Minutes",
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: secondsCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: "Seconds",
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),

                  // Timer control buttons
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: setTimerFromInput,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        child: const Text("Set Timer"),
                      ),

                      if (!isRunning)
                        ElevatedButton(
                          onPressed: startTimer,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                          ),
                          child: const Text("Start"),
                        )
                      else
                        ElevatedButton(
                          onPressed: pauseTimer,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                          ),
                          child: const Text("Pause"),
                        ),

                      ElevatedButton(
                        onPressed: resetTimer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        child: const Text("Reset"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),

                  // Feature buttons - Stacked for better mobile layout
                  Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: toggleMusic,
                          icon: Icon(isPlaying ? Icons.stop : Icons.music_note),
                          label: Text(
                            isPlaying
                                ? "Stop Background Music"
                                : "Play Background Music",
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: enableFocusMode,
                          icon: const Icon(Icons.notifications_off),
                          label: Text(
                            Platform.isIOS
                                ? "Enable Focus Mode"
                                : "Enable Do Not Disturb",
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueGrey,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                        ),
                      ),
                    ],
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
