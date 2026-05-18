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

class OraclePage extends StatefulWidget {
  const OraclePage({super.key});

  @override
  State<OraclePage> createState() => _OraclePageState();
}

class _OraclePageState extends State<OraclePage> {
  final Random _random = Random.secure();
  int _consultCount = 0;
  String? _result;

  void _consult() {
    setState(() {
      _consultCount++;
      _result = _random.nextBool() ? 'Yes' : 'No';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isPrompt = _result == null;
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _consult,
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: Text(
              _result ?? '問え',
              key: ValueKey<int>(_consultCount),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isPrompt ? Colors.white24 : Colors.white,
                fontSize: isPrompt ? 32 : 112,
                fontWeight: FontWeight.w200,
                letterSpacing: 6,
                fontFamily: 'serif',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
