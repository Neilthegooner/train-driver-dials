import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(const DialsApp());
}

const zoneColors = <Color>[
  Colors.black,
  Color(0xFFBDBDBD),
  Colors.white,
  Color(0xFF555555),
];
const zoneNames = ['Black', 'Light grey', 'White', 'Dark grey'];

class DialReading {
  final String label;
  final int value;
  final int zone;
  const DialReading(this.label, this.value, this.zone);
}

class Question {
  final List<DialReading> dials;
  const Question(this.dials);

  List<DialReading> get correctOrder {
    final result = [...dials];
    result.sort((a, b) {
      final byZone = a.zone.compareTo(b.zone); // lower zone number = higher priority
      if (byZone != 0) return byZone;
      return b.value.compareTo(a.value); // higher reading first within a zone
    });
    return result;
  }
}

class DialsApp extends StatelessWidget {
  const DialsApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dials Test Practice',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: const Color(0xFF4F8CC9),
        scaffoldBackgroundColor: const Color(0xFF10151D),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.speed, size: 58, color: Color(0xFF76B7F0)),
                const SizedBox(height: 12),
                const Text('TRAIN DRIVER DIALS TEST',
                    style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                const SizedBox(height: 8),
                const Text('Practice mode • 8-minute assessment • Offline',
                    style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 22),
                const Text(
                  'Select the four instruments in priority order. Colour priority comes first; '
                  'if two readings share a colour zone, the higher number comes first.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, height: 1.4),
                ),
                const SizedBox(height: 26),
                FilledButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TestScreen())),
                  icon: const Icon(Icons.play_arrow),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                    child: Text('START TEST', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Practice scoring is informational; no official pass mark is assumed.',
                    style: TextStyle(color: Colors.white54, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TestScreen extends StatefulWidget {
  const TestScreen({super.key});
  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  static const duration = Duration(minutes: 8);
  final random = Random();
  Timer? timer;
  int secondsLeft = duration.inSeconds;
  int answered = 0;
  int correct = 0;
  int? selectedZone;
  Question? question;
  final List<String> chosen = [];
  bool finished = false;

  @override
  void initState() {
    super.initState();
    _newQuestion();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || finished) return;
      setState(() {
        secondsLeft--;
        if (secondsLeft <= 0) {
          secondsLeft = 0;
          _finish();
        }
      });
    });
  }

  // Each question uses distinct (zone, value) pairs, avoiding ambiguous ties.
  void _newQuestion() {
    final used = <String>{};
    final labels = ['A • POWER', 'B • HEAT', 'C • COOLANT', 'D • LIGHT'];
    final readings = <DialReading>[];
    for (final label in labels) {
      int zone;
      int value;
      String key;
      do {
        zone = random.nextInt(4);
        value = 1 + random.nextInt(9);
        key = '$zone:$value';
      } while (used.contains(key));
      used.add(key);
      readings.add(DialReading(label, value, zone));
    }
    question = Question(readings);
    chosen.clear();
    selectedZone = null;
  }

  void _choose(String label) {
    if (finished || chosen.contains(label)) return;
    setState(() {
      chosen.add(label);
      if (chosen.length == 4) {
        answered++;
        final expected = question!.correctOrder.map((d) => d.label).toList();
        if (List.generate(4, (i) => chosen[i] == expected[i]).every((v) => v)) correct++;
        if (secondsLeft > 0) _newQuestion();
      }
    });
  }

  void _finish() {
    if (finished) return;
    finished = true;
    timer?.cancel();
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => ResultsScreen(answered: answered, correct: correct),
    ));
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = question!;
    final mins = (secondsLeft ~/ 60).toString().padLeft(2, '0');
    final secs = (secondsLeft % 60).toString().padLeft(2, '0');
    return Scaffold(
      appBar: AppBar(
        title: const Text('ASSESSMENT IN PROGRESS'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Text('Answered: $answered', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          TextButton(onPressed: _finish, child: const Text('END TEST')),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Question ${answered + 1}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                // Countdown is deliberately hidden during the test.
                const Text('Select highest priority first', style: TextStyle(color: Colors.white70)),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Row(
                children: q.dials.map((dial) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      children: [
                        Expanded(child: CustomPaint(
                          painter: GaugePainter(dial.zone, dial.value),
                          child: const SizedBox.expand(),
                        )),
                        const SizedBox(height: 4),
                        Text(dial.label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        const SizedBox(height: 7),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: chosen.contains(dial.label) ? null : () => _choose(dial.label),
                            child: Text(chosen.contains(dial.label) ? 'SELECTED ${chosen.indexOf(dial.label) + 1}' : 'SELECT'),
                          ),
                        ),
                      ],
                    ),
                  ),
                )).toList(),
              ),
            ),
            const SizedBox(height: 5),
            Text('Your order: ${chosen.isEmpty ? '—' : chosen.map((s) => s.split(' • ').first).join('  →  ')}',
                style: const TextStyle(color: Colors.white70)),
          ],
        ),
      ),
    );
  }
}

class GaugePainter extends CustomPainter {
  final int zone;
  final int value;
  GaugePainter(this.zone, this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h * .88);
    final radius = min(w * .43, h * .82);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final stroke = Paint()..style = PaintingStyle.stroke..strokeWidth = max(17, w * .075)..strokeCap = StrokeCap.butt;
    for (int i = 0; i < 4; i++) {
      stroke.color = zoneColors[i];
      canvas.drawArc(rect, pi + i * pi / 4, pi / 4, false, stroke);
    }
    final labelStyle = TextStyle(color: Colors.white, fontSize: max(10, w * .055), fontWeight: FontWeight.bold);
    for (int i = 0; i <= 4; i++) {
      final a = pi + i * pi / 4;
      final p = Offset(center.dx + cos(a) * (radius - 24), center.dy + sin(a) * (radius - 24));
      final tp = TextPainter(text: TextSpan(text: '${i * 25}', style: labelStyle), textDirection: TextDirection.ltr)..layout();
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }
    final angle = pi + (zone + (value / 10)) * pi / 4;
    final needle = Paint()..color = const Color(0xFFFF5B55)..strokeWidth = 4..strokeCap = StrokeCap.round;
    canvas.drawLine(center, Offset(center.dx + cos(angle) * (radius - 34), center.dy + sin(angle) * (radius - 34)), needle);
    canvas.drawCircle(center, 7, Paint()..color = Colors.white);
    final valuePainter = TextPainter(
      text: TextSpan(text: '$value', style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
      textDirection: TextDirection.ltr,
    )..layout();
    valuePainter.paint(canvas, Offset(center.dx - valuePainter.width / 2, center.dy - 34));
  }

  @override
  bool shouldRepaint(covariant GaugePainter oldDelegate) => oldDelegate.zone != zone || oldDelegate.value != value;
}

class ResultsScreen extends StatelessWidget {
  final int answered;
  final int correct;
  const ResultsScreen({super.key, required this.answered, required this.correct});

  @override
  Widget build(BuildContext context) {
    final pct = answered == 0 ? 0 : (correct * 100 / answered).round();
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.assessment, size: 58, color: Color(0xFF76B7F0)),
                const SizedBox(height: 12),
                const Text('TEST COMPLETE', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                Text('Questions completed: $answered', style: const TextStyle(fontSize: 19)),
                Text('Correct: $correct', style: const TextStyle(fontSize: 19)),
                Text('Accuracy: $pct%', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text('This is a practice score, not an official assessment result.',
                    textAlign: TextAlign.center, style: TextStyle(color: Colors.white60)),
                const SizedBox(height: 25),
                FilledButton.icon(
                  onPressed: () => Navigator.pushAndRemoveUntil(context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false),
                  icon: const Icon(Icons.refresh),
                  label: const Text('BACK TO HOME'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
