import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../widgets/gradient_button.dart';
import '../widgets/info_box.dart';
import '../widgets/reaction_circle.dart';

class ReactionTrainerScreen extends StatefulWidget {
  const ReactionTrainerScreen({super.key});

  @override
  State<ReactionTrainerScreen> createState() => _ReactionTrainerScreenState();
}

class _ReactionTrainerScreenState extends State<ReactionTrainerScreen> {
  bool _waitForCircle = false;
  bool _readyForTap = false;
  bool _roundEnded = false;

  double _circleX = 0;
  double _circleY = 0;
  DateTime? _startTime;
  List<int> _reactionTimes = [];

  void startRound() {
    setState(() {
      _reactionTimes.clear();
      _roundEnded = false;
    });
    waitForNextTap();
  }

  void stopRound() {
    setState(() {
      _waitForCircle = false;
      _readyForTap = false;
      _roundEnded = false;
      _reactionTimes.clear();
    });
  }

  void waitForNextTap() {
    setState(() {
      _waitForCircle = true;
      _readyForTap = false;
    });

    final delay = Duration(milliseconds: 1000 + Random().nextInt(2000));

    Timer(delay, () {
      final size = MediaQuery.of(context).size;
      const double circleDiameter = 50.0;
      const double edgeMargin = 50;

      final titleHeight = 80.0; // approximate height of title area

      final maxX = size.width - circleDiameter - edgeMargin;
      final maxY = size.height - circleDiameter - edgeMargin;

      setState(() {
        _waitForCircle = false;
        _readyForTap = true;
        _startTime = DateTime.now();
        _circleX = getRandomPosition(edgeMargin, maxX);
        _circleY = getRandomPosition(titleHeight, maxY);
      });
    });
  }

  void onCircleTapped() {
    final reactionTime = DateTime.now().difference(_startTime!).inMilliseconds;

    setState(() {
      _reactionTimes.add(reactionTime);
      _readyForTap = false;
    });

    if (_reactionTimes.length >= 3) {
      _roundEnded = true;
    } else {
      waitForNextTap();
    }
  }

  double getRandomPosition(double min, double max) {
    return min + Random().nextDouble() * (max - min);
  }

  String getAverageTimeString() {
    if (_reactionTimes.isEmpty) return "N/A";
    final averageTime =
        _reactionTimes.reduce((a, b) => a + b) ~/ _reactionTimes.length;
    return "$averageTime ms";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color.fromARGB(255, 78, 135, 183), Color.fromARGB(255, 5, 34, 58)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  "Reaction Trainer",
                  style: TextStyle(fontSize: 24, color: Colors.white),
                ),
              ),
            ),
            Expanded(child: Center(child: buildContent())),
          ],
        ),
      ),
    );
  }

  Widget buildContent() {
    if (_readyForTap) {
      return Stack(
        children: [
          Positioned(
            left: _circleX,
            top: _circleY,
            child: ReactionCircle(onTap: onCircleTapped, circleDiameter: 50),
          ),
        ],
      );
    }
    if (_waitForCircle) {
      //detect early taps
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Too early! Wait for the circle to appear."),
              duration: Duration(seconds: 2),
            ),
          );
        },
        child: const Center(
          child: Text(
            "Wait for it...",
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
      );
    }
    if (_roundEnded) return buildResultPage();
    return buildStartPage();
  }

  Widget buildStartPage() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const InfoBox(
          text:
              "This is a Reaction Trainer App, the exercise will show a Circle in random Intervals, when it appears, tap it as fast as you can to measure your reaction time!\n\nPress \"Start Round\" to begin.",
        ),
        const SizedBox(height: 20),
        GradientButton(text: "Start Round", onPressed: startRound),
      ],
    );
  }

  Widget buildResultPage() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InfoBox(text: "Your Average Time was: ${getAverageTimeString()}"),
        const SizedBox(height: 20),
        GradientButton(text: "Ok", onPressed: stopRound),
      ],
    );
  }
}