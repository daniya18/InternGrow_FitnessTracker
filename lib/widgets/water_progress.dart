import 'package:flutter/material.dart';

class WaterProgress extends StatelessWidget {
  final int current;
  final int goal;

  const WaterProgress({
    super.key,
    required this.current,
    required this.goal,
  });

  @override
  Widget build(BuildContext context) {
    final progress = goal == 0 ? 0.0 : current / goal;

    return Column(
      children: [
        SizedBox(
          width: 160,
          height: 160,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                strokeWidth: 12,
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.water_drop,
                    color: Colors.blue,
                    size: 38,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "$current / $goal",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}