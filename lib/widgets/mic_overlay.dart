import 'package:flutter/material.dart';

class MicOverlay extends StatelessWidget {

  final double soundLevel;

  const MicOverlay({
    super.key,
    required this.soundLevel,
  });

  @override
  Widget build(BuildContext context) {

    return Container(
      color: Colors.black.withOpacity(0.85),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            AnimatedScale(
              scale: 1 + (soundLevel * 0.05),
              duration:
                  const Duration(milliseconds: 100),
              child: const Icon(
                Icons.mic,
                size: 100,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              "Listening... Speak now",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
              ),
            )
          ],
        ),
      ),
    );
  }
}
