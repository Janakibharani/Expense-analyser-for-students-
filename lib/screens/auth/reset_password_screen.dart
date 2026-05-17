import 'package:flutter/material.dart';
import 'login_screen.dart';

class ResetPasswordScreen
    extends StatelessWidget {
  const ResetPasswordScreen(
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
                "Reset Password",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 24),
              ),

              const SizedBox(height: 30),

              _field("New Password"),
              _field("Confirm Password"),

              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                        builder: (_) =>
                            const LoginScreen()),
                    (route) => false,
                  );
                },
                child: const Text(
                    "Update Password"),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String hint) {
    return Padding(
      padding:
          const EdgeInsets.only(
              bottom: 16),
      child: TextField(
        style: const TextStyle(
            color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle:
              const TextStyle(
                  color:
                      Colors.white38),
          filled: true,
          fillColor:
              const Color(
                  0xFF11161C),
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(
                    16),
            borderSide:
                BorderSide.none,
          ),
        ),
      ),
    );
  }
}