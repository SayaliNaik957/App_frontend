import 'dart:math';
import 'package:flutter/material.dart';
import 'package:separate_sih/utils/globals.dart';

class WaterLevelIndicator extends StatefulWidget {
  final double score; // 0-100
  WaterLevelIndicator({required this.score});
  @override _WaterLevelIndicatorState createState() => _WaterLevelIndicatorState();
}

class _WaterLevelIndicatorState extends State<WaterLevelIndicator> with SingleTickerProviderStateMixin {
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(vsync: this, duration: Duration(seconds: 3))..repeat();
  }
  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final level = (widget.score.clamp(0, 100)) / 100.0;
    return SizedBox(
      width: 140,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // circular border
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey.shade300, width: 2)),
          ),
          ClipOval(
            child: AnimatedBuilder(
              animation: _waveController,
              builder: (_, __) {
                return CustomPaint(
                  size: Size(140, 140),
                  painter: _WavePainter(animationValue: _waveController.value, waterLevel: level),
                );
              },
            ),
          ),
          // percentage text above waves
          ValueListenableBuilder<int>(
            valueListenable: safetyScore,
            builder: (ctx, s, _) => Text('${s}%', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.indigo)),
          ),
        ],
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final double animationValue;
  final double waterLevel; // 0..1

  _WavePainter({required this.animationValue, required this.waterLevel});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.blueAccent;
    final path = Path();

    final height = size.height;
    final width = size.width;
    final base = height * (1 - waterLevel);

    // Start at left
    path.moveTo(0, height);
    // wave across width
    for (double x = 0; x <= width; x++) {
      final fx = (x / width) * 2 * pi;
      final y = base + sin(fx + (animationValue * 2 * pi)) * 8;
      path.lineTo(x, y);
    }
    path.lineTo(width, height);
    path.close();

    // clip to circle
    final clipPath = Path()..addOval(Rect.fromLTWH(0, 0, width, height));
    canvas.save();
    canvas.clipPath(clipPath);
    canvas.drawPath(path, paint);
    canvas.restore();

    // draw a slight glossy overlay
    final overlay = Paint()..shader = LinearGradient(colors: [Colors.white.withOpacity(0.05), Colors.white.withOpacity(0.0)], begin: Alignment.topCenter, end: Alignment.bottomCenter).createShader(Rect.fromLTWH(0,0,width,height));
    canvas.drawOval(Rect.fromLTWH(0,0,width,height), overlay);
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) => oldDelegate.animationValue != animationValue || oldDelegate.waterLevel != waterLevel;
}
