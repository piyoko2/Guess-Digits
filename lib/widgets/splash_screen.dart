import 'package:flutter/material.dart';
import '../theme.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Guess Digits',
                style: TextStyle(fontSize: 40, color: Color(0xFFFFFFFF)),
              ),
              const SizedBox(height: 24),
              const Text(
                "The computer has chosen a four-digit number.\n"
                "It's up to you to guess the correct digits in the same order.\n\n"
                "The right side of the screen shows your guesses, and how many "
                "digits are hits (the digit(s) are in the correct location) or "
                "misses (the digit(s) are correct, but they are not in the "
                "correct location).\n\n"
                "The center of the screen also displays your guesses, with the "
                "total (hits plus misses) printed above.\n\n"
                "You can use the checkboxes on the left side of the screen to "
                "record whether a digit can be in the specific location. The "
                "zero remains unchecked, since zero cannot be in the first "
                "position.\n\n"
                "If you click on either a digit from your guesses from the "
                "center of the screen, or the checkbox on the far left of a "
                "digit, it will gray out that digit in both positions.\n\n"
                "Use whichever tools help you, and skip those that don't.\n"
                "You only have 8 guesses, so choose wisely!",
                style: TextStyle(fontSize: 14, color: Color(0xFFCCCCCC)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: onStart,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF6200EE),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Start', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}   
