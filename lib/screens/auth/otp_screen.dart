import 'package:flutter/material.dart';
import 'reset_password_screen.dart';

class OtpScreen extends StatelessWidget {
  final bool fromSignup;
  const OtpScreen({super.key, required this.fromSignup});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F14),
      body: SafeArea(
        child: Column(
          children: [

            const SizedBox(height: 40),

            const Text(
              "Verification",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight:
                      FontWeight.bold),
            ),

            const SizedBox(height: 20),

            const Text(
              "Enter the 4-digit OTP",
              style: TextStyle(
                  color: Colors.white60),
            ),

            const SizedBox(height: 30),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: List.generate(
                4,
                (index) => Container(
                  margin:
                      const EdgeInsets.all(8),
                  width: 50,
                  height: 55,
                  decoration:
                      BoxDecoration(
                    color:
                        const Color(0xFF11161C),
                    borderRadius:
                        BorderRadius.circular(
                            12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {
                if (fromSignup) {
                  Navigator.popUntil(
                      context,
                      (route) =>
                          route.isFirst);
                } else {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const ResetPasswordScreen()),
                  );
                }
              },
              child: const Text("Verify"),
            )
          ],
        ),
      ),
    );
  }
}