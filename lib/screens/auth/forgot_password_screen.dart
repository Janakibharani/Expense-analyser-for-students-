import 'package:flutter/material.dart';
import 'otp_screen.dart';

class ForgotPasswordScreen
    extends StatelessWidget {
  const ForgotPasswordScreen(
      {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFF0B0F14),
      body: SafeArea(
        child: Padding(
          padding:
              const EdgeInsets.all(24),
          child: Column(
            children: [

              const Text(
                "Forgot Password",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 24),
              ),

              const SizedBox(height: 30),

              TextField(
                style: const TextStyle(
                    color: Colors.white),
                decoration: InputDecoration(
                  hintText:
                      "Email or Phone",
                  hintStyle:
                      const TextStyle(
                          color:
                              Colors.white38),
                  filled: true,
                  fillColor:
                      const Color(
                          0xFF11161C),
                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius
                            .circular(
                                16),
                    borderSide:
                        BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const OtpScreen(
                                fromSignup:
                                    false)),
                  );
                },
                child:
                    const Text("Send OTP"),
              )
            ],
          ),
        ),
      ),
    );
  }
}