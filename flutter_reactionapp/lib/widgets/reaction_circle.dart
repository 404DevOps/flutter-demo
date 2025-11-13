import 'package:flutter/material.dart';

class ReactionCircle extends StatelessWidget {
  final VoidCallback onTap;
  final double circleDiameter;

  const ReactionCircle({super.key, required this.onTap, required this.circleDiameter});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: circleDiameter,
        height: circleDiameter,
        decoration: BoxDecoration(
          color: Colors.blue,
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 6, // adjust thickness
          ),
        ),
      ),
    );
  }
}
