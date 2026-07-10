import 'package:flutter/material.dart';

class BasketballTest {
  final String id;
  final String title;
  final DateTime deadline;
  String? result;
  final bool isPersonal;

  BasketballTest({
    required this.id,
    required this.title,
    required this.deadline,
    this.result,
    this.isPersonal = false,
  });

  String get status {
    if (result != null) return 'DONE';
    if (DateTime.now().isAfter(deadline)) return 'FAILED';
    return 'TO DO';
  }

  Color get statusColor {
    switch (status) {
      case 'DONE':
        return Colors.teal.shade700;
      case 'FAILED':
        return Colors.red.shade700;
      default:
        return const Color(0xFFFF5722);
    }
  }
}

class TestsScreen extends StatefulWidget {
  const TestsScreen({super.key});

  @override
  State<TestsScreen> createState() => _TestsScreenState();
}

class _TestsScreenState extends State<TestsScreen> {
  late List<BasketballTest> _myTests;

  @override
  void initState() {
    super.initState();
    _myTests = [
      BasketballTest(id: '1', title: 'Free Throw Test (25 Throws)', deadline: DateTime(2026, 7, 15, 18, 0)),
      BasketballTest(id: '2', title: '20m Sprint Speed Test', deadline: DateTime(2026, 7, 5, 10, 0)),
      BasketballTest(id: '3', title: 'Endurance — Shuttle Run Test', deadline: DateTime(2026, 7, 1, 16, 30), result: 'Level 9'),
      BasketballTest(id: '4', title: 'Timed Figure-8 Dribble Test', deadline: DateTime(2026, 7, 20, 14, 0)),
      BasketballTest(id: '5', title: 'Vertical Jump Height Test', deadline: DateTime(2026, 7, 8, 11, 0)),
      BasketballTest(id: '6', title: 'Passing Accuracy Test', deadline: DateTime(2026, 7, 18, 19, 0)),
      BasketballTest(id: '7', title: '3-Point Shooting (10 Spots)', deadline: DateTime(2026, 7, 25, 15, 0)),
      BasketballTest(id: '8', title: 'Fatigue Free Throws Test', deadline: DateTime(2026, 7, 2, 12, 0), result: '15/20'),
    ];
  }

  void _showSubmitResultDialog(BasketballTest test) {
    final TextEditingController resultController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.black.withValues(alpha: 0.05))),
          title: Text(test.title, style: const TextStyle(color: Color(0xFF1A1A1A), fontSize: 16, fontWeight: FontWeight.bold)),
          content: TextField(
            controller: resultController,
            style: const TextStyle(color: Color(0xFF1A1A1A)),
            decoration: InputDecoration(
              hintText: 'Enter your score / record',
              hintStyle: const TextStyle(color: Colors.black26),
              filled: true,
              fillColor: const Color(0xFFF8F9FA),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.1))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xFFFF5722), width: 1.5)),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.black54))),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF5722),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                if (resultController.text.isNotEmpty) {
                  setState(() { test.result = resultController.text; });
                  Navigator.pop(context);
                }
              },
              child: const Text('Submit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color bg = Color(0xFFF8F9FA);       // خلفية بيضاء ناصعة مريحة
    const Color card = Colors.white;          // لون الكروت ناصع البياض
    const Color orange = Color(0xFFFF5722);   // البرتقالي الرياضي
    const Color textColor = Color(0xFF1A1A1A); // رمادي داكن فخم للخطوط الأساسية

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'TEAM TESTS',
          style: TextStyle(color: orange, fontWeight: FontWeight.bold, letterSpacing: 1.5),
        ),
      ),
      body: ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 10.0, bottom: 80.0),
        itemCount: _myTests.length,
        itemBuilder: (context, index) {
          final test = _myTests[index];
          final String dateStr = "${test.deadline.day.toString().padLeft(2, '0')}/${test.deadline.month.toString().padLeft(2, '0')}/${test.deadline.year}";
          final String timeStr = "${test.deadline.hour.toString().padLeft(2, '0')}:${test.deadline.minute.toString().padLeft(2, '0')}";
          final bool isAvailable = test.status == 'TO DO';

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                )
              ],
              border: Border.all(
                color: test.status == 'FAILED' ? Colors.red.withValues(alpha: 0.15) : orange.withValues(alpha: 0.05),
              ),
            ),
            child: InkWell(
              onTap: isAvailable ? () => _showSubmitResultDialog(test) : null,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                test.title,
                                style: TextStyle(
                                  color: test.status == 'FAILED' ? Colors.black38 : textColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  decoration: test.status == 'FAILED' ? TextDecoration.lineThrough : null,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(Icons.calendar_today, size: 11, color: textColor.withValues(alpha: 0.4)),
                                  const SizedBox(width: 4),
                                  Text(dateStr, style: TextStyle(color: textColor.withValues(alpha: 0.4), fontSize: 11, fontWeight: FontWeight.w500)),
                                  const SizedBox(width: 12),
                                  Icon(Icons.access_time, size: 11, color: textColor.withValues(alpha: 0.4)),
                                  const SizedBox(width: 4),
                                  Text(timeStr, style: TextStyle(color: textColor.withValues(alpha: 0.4), fontSize: 11, fontWeight: FontWeight.w500)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (test.status != 'TO DO')
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: test.statusColor.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              test.status == 'DONE' ? 'DONE: ${test.result}' : test.status,
                              style: TextStyle(color: test.statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: test.status == 'DONE' ? 1.0 : (test.status == 'FAILED' ? 0.0 : 0.4),
                        backgroundColor: Colors.black.withValues(alpha: 0.04),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          test.status == 'FAILED' ? Colors.red.shade400 : const Color(0xFFC5923C),
                        ),
                        minHeight: 4,
                      ),
                    ),
                    if (isAvailable) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text('Tap to record result ', style: TextStyle(color: textColor.withValues(alpha: 0.4), fontSize: 10, fontWeight: FontWeight.w500)),
                          Icon(Icons.edit, size: 12, color: textColor.withValues(alpha: 0.4)),
                        ],
                      )
                    ]
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}