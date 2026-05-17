import 'package:flutter/material.dart';
import 'otp_screen.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F14),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [

              const SizedBox(height: 20),

              const Text(
                "Sign Up",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 30),

              _field("Username"),
              _field("Phone Number"),
              _field("Email Address"),
              _field("Password"),
              _field("Confirm Password"),

              const SizedBox(height: 30),

              _button(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String hint) {
    return Padding(
      padding:
          const EdgeInsets.only(bottom: 16),
      child: TextField(
        style: const TextStyle(
            color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(
              color: Colors.white38),
          filled: true,
          fillColor:
              const Color(0xFF11161C),
          border: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _button(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                const OtpScreen(fromSignup: true),
          ),
        );
      },
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          borderRadius:
              BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [
              Color(0xFF1E3C72),
              Color(0xFF2A5298),
            ],
          ),
        ),
        alignment: Alignment.center,
        child: const Text(
          "Send OTP for Verification",
          style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}