import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(const OracleApp());
}

class OracleApp extends StatelessWidget {
  const OracleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Oracle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        useMaterial3: true,
      ),
      home: const OraclePage(),
    );
  }
}

enum _OracleStage { prompt, consulting, revealed }

class OraclePage extends StatefulWidget {
  const OraclePage({super.key});

  @override
  State<OraclePage> createState() => _OraclePageState();
}

class _OraclePageState extends State<OraclePage>
    with SingleTickerProviderStateMixin {
  static const Duration _consultDuration = Duration(milliseconds: 1600);

  final Random _random = Random.secure();

  late final AnimationController _consultController;

  int _consultCount = 0;
  String? _result;
  _OracleStage _stage = _OracleStage.prompt;

  @override
  void initState() {
    super.initState();
    _consultController = AnimationController(
      vsync: this,
      duration: _consultDuration,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() {
            _result = _random.nextBool() ? 'Yes' : 'No';
            _stage = _OracleStage.revealed;
          });
        }
      });
  }

  @override
  void dispose() {
    _consultController.dispose();
    super.dispose();
  }

  void _onTap() {
    if (_stage == _OracleStage.consulting) return;
    setState(() {
      _consultCount++;
      _result = null;
      _stage = _OracleStage.consulting;
    });
    _consultController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _onTap,
        child: SizedBox.expand(
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (_stage == _OracleStage.consulting)
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _consultController,
                    builder: (context, _) {
                      return CustomPaint(
                        painter: _RipplePainter(_consultController.value),
                      );
                    },
                  ),
                ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 700),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: _buildCenter(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCenter() {
    switch (_stage) {
      case _OracleStage.prompt:
        return const Text(
          '問え',
          key: ValueKey('prompt'),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white24,
            fontSize: 32,
            fontWeight: FontWeight.w200,
            letterSpacing: 6,
            fontFamily: 'serif',
          ),
        );
      case _OracleStage.consulting:
        return const SizedBox.shrink(key: ValueKey('consulting'));
      case _OracleStage.revealed:
        return Text(
          _result!,
          key: ValueKey('result-$_consultCount'),
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 112,
            fontWeight: FontWeight.w200,
            letterSpacing: 6,
            fontFamily: 'serif',
            shadows: [
              Shadow(blurRadius: 32, color: Color(0x66FFFFFF)),
              Shadow(blurRadius: 96, color: Color(0x22FFFFFF)),
            ],
          ),
        );
    }
  }
}

class _RipplePainter extends CustomPainter {
  _RipplePainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.shortestSide * 0.42;

    // Three staggered concentric ripples — like a stone dropped at the moment
    // of asking the question.
    for (var i = 0; i < 3; i++) {
      final start = i * 0.18;
      const window = 0.70;
      final end = start + window;
      if (progress < start || progress > end) continue;
      final t = (progress - start) / window;
      final eased = Curves.easeOutCubic.transform(t);
      final radius = maxRadius * eased;
      final opacity = (1.0 - t).clamp(0.0, 1.0) * 0.55;
      final paint = Paint()
        ..color = Colors.white.withOpacity(opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawCircle(center, radius, paint);
    }

    // Breathing central halo.
    final breath = sin(progress * pi * 4) * 0.5 + 0.5;
    final haloPaint = Paint()
      ..color = Colors.white.withOpacity(0.18 + breath * 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 36);
    canvas.drawCircle(center, 22 + breath * 14, haloPaint);

    // Tiny luminous core — the seed of the answer.
    final corePaint = Paint()
      ..color = Colors.white.withOpacity(0.55 + breath * 0.30);
    canvas.drawCircle(center, 2.5 + breath * 1.5, corePaint);
  }

  @override
  bool shouldRepaint(covariant _RipplePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
