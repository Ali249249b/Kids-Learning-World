import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The child draws with a finger over a large faded letter.
class TracePage extends StatefulWidget {
  final String letter;
  final bool english;

  const TracePage({super.key, required this.letter, required this.english});

  @override
  State<TracePage> createState() => _TracePageState();
}

class _TracePageState extends State<TracePage> {
  final List<List<Offset>> strokes = [];
  bool small = false;

  @override
  Widget build(BuildContext context) {
    final letter = small ? widget.letter.toLowerCase() : widget.letter;
    return Scaffold(
      appBar: AppBar(title: const Text('لکھیں | Write')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: FittedBox(
                              child: Text(
                                letter,
                                textDirection: widget.english
                                    ? TextDirection.ltr
                                    : TextDirection.rtl,
                                style: const TextStyle(
                                  fontSize: 200,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0x33000000),
                                ),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onPanStart: (d) => setState(
                                () => strokes.add([d.localPosition])),
                            onPanUpdate: (d) => setState(
                                () => strokes.last.add(d.localPosition)),
                            child: CustomPaint(
                              painter: StrokePainter(strokes),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  if (widget.english)
                    FilledButton(
                      onPressed: () => setState(() {
                        small = !small;
                        strokes.clear();
                      }),
                      child: Text(
                        small ? widget.letter : widget.letter.toLowerCase(),
                        style: const TextStyle(fontSize: 26),
                      ),
                    ),
                  FilledButton.icon(
                    onPressed: () => setState(strokes.clear),
                    icon: const Icon(Icons.delete),
                    label: const Text(
                      'صاف کریں',
                      style: TextStyle(fontSize: 22),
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

class StrokePainter extends CustomPainter {
  final List<List<Offset>> strokes;

  StrokePainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accent
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (final stroke in strokes) {
      final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (final point in stroke) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  // The stroke lists change in place, so always repaint.
  @override
  bool shouldRepaint(StrokePainter oldDelegate) => true;
}
