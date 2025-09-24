import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:skedulus/ai/examschedule.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:file_picker/file_picker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Exam Schedule App',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const PdfUploadScreen(),
    );
  }
}

class PdfUploadScreen extends StatefulWidget {
  const PdfUploadScreen({Key? key}) : super(key: key);

  @override
  State<PdfUploadScreen> createState() => _PdfUploadScreenState();
}

class _PdfUploadScreenState extends State<PdfUploadScreen> {
  Map<String, String> _examSchedule = {};
  bool _isLoading = false;
  String _statusMessage = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exam Schedule Extractor'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Upload Section
            _buildUploadSection(),

            const SizedBox(height: 30),

            // Status Message
            if (_statusMessage.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _isLoading
                      ? Colors.blue[50]
                      : _examSchedule.isNotEmpty
                      ? Colors.green[50]
                      : Colors.red[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      _isLoading
                          ? Icons.hourglass_empty
                          : _examSchedule.isNotEmpty
                          ? Icons.check_circle
                          : Icons.error,
                      color: _isLoading
                          ? Colors.blue
                          : _examSchedule.isNotEmpty
                          ? Colors.green
                          : Colors.red,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _statusMessage,
                        style: TextStyle(
                          color: _isLoading
                              ? Colors.blue[800]
                              : _examSchedule.isNotEmpty
                              ? Colors.green[800]
                              : Colors.red[800],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Open Schedule Button (only visible when schedule is loaded)
            if (_examSchedule.isNotEmpty) ...[
              _buildOpenScheduleButton(),
              const SizedBox(height: 20),
              _buildSchedulePreview(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUploadSection() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Icon(Icons.picture_as_pdf, size: 64, color: Colors.red[700]),
            const SizedBox(height: 16),
            const Text(
              'Upload Exam Schedule PDF',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Upload a PDF containing your exam dates and subjects',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _isLoading ? null : _pickPdfFile,
              icon: const Icon(Icons.upload_file),
              label: const Text('Select PDF File'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOpenScheduleButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          // Navigate to Exam Schedule Screen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  ExamScheduleScreen(examSchedule: _examSchedule),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green[600],
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_today, color: Colors.white),
            SizedBox(width: 10),
            Text(
              'View Exam Schedule',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSchedulePreview() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Extracted Schedule Preview:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            ..._examSchedule.entries
                .take(3)
                .map(
                  (entry) => ListTile(
                    leading: const Icon(Icons.subject, color: Colors.blue),
                    title: Text(entry.key),
                    subtitle: Text('Date: ${_formatDisplayDate(entry.value)}'),
                    dense: true,
                  ),
                ),
            if (_examSchedule.length > 3) ...[
              const Divider(),
              Center(
                child: Text(
                  '+ ${_examSchedule.length - 3} more exams...',
                  style: const TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _pickPdfFile() async {
    try {
      setState(() {
        _isLoading = true;
        _statusMessage = 'Selecting PDF file...';
      });

      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final filePath = result.files.single.path!;
        _statusMessage = 'Processing PDF file...';

        // Extract exam schedule from PDF using the improved function
        final schedule = await extractPdfTable(filePath);

        setState(() {
          _examSchedule = schedule;
          _isLoading = false;
          _statusMessage = schedule.isNotEmpty
              ? '✅ Successfully extracted ${schedule.length} exams!'
              : '❌ No exam schedule found in the PDF';
        });
      } else {
        setState(() {
          _isLoading = false;
          _statusMessage = 'No file selected';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _statusMessage = 'Error: ${e.toString()}';
      });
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
}

// ========== IMPROVED PDF EXTRACTION FUNCTIONS ==========

/// Enhanced PDF table extraction with better error handling
/// Improved PDF extraction specifically for markdown-style tables
Future<Map<String, String>> extractPdfTable(String pdfPath) async {
  try {
    final file = File(pdfPath);
    if (!await file.exists()) {
      print("PDF not found at $pdfPath");
      return {};
    }

    final bytes = await file.readAsBytes();
    final document = PdfDocument(inputBytes: bytes);
    final Map<String, String> tableData = {};

    String fullText = '';
    for (int i = 0; i < document.pages.count; i++) {
      // CORRECTED: Use PdfTextExtractor properly
      final text = PdfTextExtractor(
        document,
      ).extractText(startPageIndex: i, endPageIndex: i);
      fullText += text + '\n';
    }

    print("=== FULL EXTRACTED TEXT ===");
    print(fullText);
    print("=== END TEXT ===");

    // Parse markdown-style table
    final lines = fullText.split('\n');
    bool inTableSection = false;

    for (var line in lines) {
      line = line.trim();

      // Look for table start (header row or separator line)
      if (line.contains('Subject') && line.contains('Date')) {
        inTableSection = true;
        print("📋 Found table header: $line");
        continue;
      }

      // Look for table separator line (|---|)
      if (line.contains(RegExp(r'\|-+\|')) || line.contains('|---')) {
        inTableSection = true;
        print("📋 Found table separator: $line");
        continue;
      }

      // Look for Exam-Schedule title
      if (line.contains('Exam-Schedule')) {
        inTableSection = true;
        print("📋 Found Exam-Schedule title");
        continue;
      }

      if (inTableSection) {
        // Skip empty lines and separator lines
        if (line.isEmpty ||
            line.contains(RegExp(r'\|-+\|')) ||
            line.contains('===') ||
            line.contains('Exam-Schedule') ||
            (line.contains('Subject') && line.contains('Date'))) {
          continue;
        }

        // Parse table row with pipe separators
        if (line.contains('|')) {
          final rowData = _parseTableRow(line);
          if (rowData != null) {
            tableData[rowData['subject']!] = rowData['date']!;
            print("✅ Extracted: ${rowData['subject']} -> ${rowData['date']}");
          }
        }
        // Parse table row without pipes (space-separated)
        else if (line.contains(RegExp(r'\s{2,}'))) {
          final rowData = _parseSpaceSeparatedRow(line);
          if (rowData != null) {
            tableData[rowData['subject']!] = rowData['date']!;
            print("✅ Extracted: ${rowData['subject']} -> ${rowData['date']}");
          }
        }
        // Try to parse as simple subject-date pair
        else if (line.isNotEmpty) {
          final rowData = _parseSimpleLine(line);
          if (rowData != null) {
            tableData[rowData['subject']!] = rowData['date']!;
            print("✅ Extracted: ${rowData['subject']} -> ${rowData['date']}");
          }
        }
      }
    }

    document.dispose();

    if (tableData.isEmpty) {
      print("❌ No table data found. Trying alternative parsing...");
      return _tryAlternativeTableParsing(fullText);
    }

    print("🎉 Successfully extracted ${tableData.length} exams");
    return tableData;
  } catch (e) {
    print("Error extracting PDF: $e");
    return {};
  }
}

/// Parse markdown table row with pipe separators: | Subject | Date |
Map<String, String>? _parseTableRow(String line) {
  try {
    print("🔍 Parsing table row: $line");

    // Remove leading/trailing pipes and trim
    line = line.replaceAll(RegExp(r'^\||\|$'), '').trim();

    // Split by pipe and filter out empty parts
    final parts = line
        .split('|')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.length >= 2) {
      final subject = parts[0];
      final date = parts[1];

      // Skip header row
      if (subject.toLowerCase() == 'subject' || date.toLowerCase() == 'date') {
        return null;
      }

      if (_isValidSubject(subject) && _isValidDate(date)) {
        final isoDate = convertToISODate(date);
        if (isoDate.isNotEmpty) {
          return {'subject': subject, 'date': isoDate};
        }
      }
    }
  } catch (e) {
    print("Error parsing table row: $e");
  }
  return null;
}

/// Parse space-separated table row: Subject    Date
Map<String, String>? _parseSpaceSeparatedRow(String line) {
  try {
    print("🔍 Parsing space-separated row: $line");

    // Split by multiple spaces
    final parts = line
        .split(RegExp(r'\s{2,}'))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.length >= 2) {
      final subject = parts[0];
      final date = parts[1];

      // Skip header row
      if (subject.toLowerCase() == 'subject' || date.toLowerCase() == 'date') {
        return null;
      }

      if (_isValidSubject(subject) && _isValidDate(date)) {
        final isoDate = convertToISODate(date);
        if (isoDate.isNotEmpty) {
          return {'subject': subject, 'date': isoDate};
        }
      }
    }
  } catch (e) {
    print("Error parsing space-separated row: $e");
  }
  return null;
}

/// Parse simple line that might contain subject and date
Map<String, String>? _parseSimpleLine(String line) {
  try {
    print("🔍 Parsing simple line: $line");

    // Look for date pattern in the line
    final datePattern = RegExp(
      r'(\d{1,2}(st|nd|rd|th)?\s+(October|Oct))',
      caseSensitive: false,
    );
    final dateMatch = datePattern.firstMatch(line);

    if (dateMatch != null) {
      final date = dateMatch.group(0)!;
      final subject = line.substring(0, dateMatch.start).trim();

      if (_isValidSubject(subject) && _isValidDate(date)) {
        final isoDate = convertToISODate(date);
        if (isoDate.isNotEmpty) {
          return {'subject': subject, 'date': isoDate};
        }
      }
    }
  } catch (e) {
    print("Error parsing simple line: $e");
  }
  return null;
}

/// Alternative parsing for different table formats
Map<String, String> _tryAlternativeTableParsing(String fullText) {
  final Map<String, String> tableData = {};
  final lines = fullText.split('\n');

  String? currentSubject;

  for (var line in lines) {
    line = line.trim();

    if (line.isEmpty) continue;

    // Skip header and title lines
    if (line.contains('Subject') ||
        line.contains('Date') ||
        line.contains('Exam-Schedule') ||
        line.contains('===')) {
      currentSubject = null;
      continue;
    }

    // Look for date patterns
    final datePattern = RegExp(
      r'(\d{1,2}(st|nd|rd|th)?\s+(October|Oct))',
      caseSensitive: false,
    );
    final dateMatch = datePattern.firstMatch(line);

    if (dateMatch != null) {
      final date = dateMatch.group(0)!;

      if (currentSubject != null) {
        // We have a subject from previous line and date in current line
        final isoDate = convertToISODate(date);
        if (isoDate.isNotEmpty) {
          tableData[currentSubject] = isoDate;
          print(
            "✅ Alternative extraction (multi-line): $currentSubject -> $isoDate",
          );
        }
        currentSubject = null;
      } else {
        // Try to extract subject from the same line before the date
        final subject = line.substring(0, dateMatch.start).trim();
        if (_isValidSubject(subject)) {
          final isoDate = convertToISODate(date);
          if (isoDate.isNotEmpty) {
            tableData[subject] = isoDate;
            print("✅ Alternative extraction (same line): $subject -> $isoDate");
          }
        }
      }
    } else if (_isValidSubject(line) && !_looksLikeDate(line)) {
      // This might be a subject line (wait for date in next line)
      currentSubject = line;
      print("📝 Potential subject for next line: $line");
    }
  }

  return tableData;
}

bool _isValidSubject(String subject) {
  if (subject.isEmpty) return false;
  if (subject.toLowerCase().contains('subject')) return false;
  if (subject.toLowerCase().contains('date')) return false;
  if (subject.toLowerCase().contains('exam-schedule')) return false;
  if (subject.contains('|') && subject.contains('-'))
    return false; // Skip separator lines
  if (subject.length > 100) return false;
  if (subject.length < 2) return false;
  return true;
}

bool _isValidDate(String date) {
  if (date.isEmpty) return false;
  if (date.toLowerCase().contains('date')) return false;

  // Check for date patterns
  return RegExp(
    r'(\d{1,2}(st|nd|rd|th)?\s+(October|Oct))',
    caseSensitive: false,
  ).hasMatch(date);
}

bool _looksLikeDate(String text) {
  return RegExp(
    r'(\d{1,2}(st|nd|rd|th)?\s+(October|Oct)|Subject|Date|Exam-Schedule|==|=|--)',
    caseSensitive: false,
  ).hasMatch(text);
}

// Keep your existing convertToISODate function
String convertToISODate(String rawDate) {
  try {
    print("🔍 Converting date: '$rawDate'");

    final months = {
      "January": 1,
      "February": 2,
      "March": 3,
      "April": 4,
      "May": 5,
      "June": 6,
      "July": 7,
      "August": 8,
      "September": 9,
      "October": 10,
      "November": 11,
      "December": 12,
      "Jan": 1,
      "Feb": 2,
      "Mar": 3,
      "Apr": 4,
      "Jun": 6,
      "Jul": 7,
      "Aug": 8,
      "Sep": 9,
      "Oct": 10,
      "Nov": 11,
      "Dec": 12,
    };

    rawDate = rawDate.replaceAll(RegExp(r'(st|nd|rd|th)'), '').trim();
    print("🧹 Cleaned date: '$rawDate'");

    final parts = rawDate.split(' ').where((part) => part.isNotEmpty).toList();
    print("📋 Parts: $parts");

    if (parts.length < 2) {
      print("❌ Not enough parts");
      return '';
    }

    int? day;
    int? month;

    for (final part in parts) {
      final dayMatch = RegExp(r'^\d{1,2}$').firstMatch(part);
      if (dayMatch != null && day == null) {
        day = int.parse(part);
        continue;
      }

      final monthKey = months.keys.firstWhere(
        (key) => part.toLowerCase().contains(key.toLowerCase()),
        orElse: () => '',
      );

      if (monthKey.isNotEmpty && month == null) {
        month = months[monthKey];
      }
    }

    print("📅 Parsed - Day: $day, Month: $month");

    if (day == null || month == null) {
      print("❌ Could not find both day and month");
      return '';
    }

    final year = DateTime.now().year;
    final date = DateTime(year, month, day);
    final isoDate = date.toIso8601String().split('T')[0];

    print("✅ Successfully converted to: $isoDate");
    return isoDate;
  } catch (e) {
    print("❌ Error converting date '$rawDate': $e");
    return '';
  }
}

int min(int a, int b) => a < b ? a : b;
