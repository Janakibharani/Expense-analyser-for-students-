import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../services/bill_intelligence_engine.dart';

class ScanBillScreen extends StatefulWidget {
  const ScanBillScreen({super.key});

  @override
  State<ScanBillScreen> createState() => _ScanBillScreenState();
}

class _ScanBillScreenState extends State<ScanBillScreen> {
  final ImagePicker _picker = ImagePicker();
  bool isProcessing = false;
  String? errorMessage;

  /// ============================================================
  /// IMAGE PICK + OCR FLOW
  /// ============================================================

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 90,
      );

      if (picked == null) return;

      setState(() {
        isProcessing = true;
        errorMessage = null;
      });

      /// 🔥 REAL OCR STARTS HERE
      final inputImage = InputImage.fromFile(File(picked.path));
      final textRecognizer = TextRecognizer();

      final RecognizedText recognizedText =
          await textRecognizer.processImage(inputImage);

      await textRecognizer.close();

      final extractedText = recognizedText.text;

      if (extractedText.trim().isEmpty) {
        throw Exception("No readable text found");
      }

      /// 🔥 SMART ANALYSIS
      final detection =
          BillIntelligenceEngine.analyse(extractedText);

      setState(() {
        isProcessing = false;
      });

      Navigator.pop(context, {
        "amount": detection.amount,
        "merchant": detection.merchant,
        "category": detection.category,
        "amountConfidence": detection.amountConfidence,
        "merchantConfidence": detection.merchantConfidence,
        "categoryConfidence": detection.categoryConfidence,
        "isBlurry": detection.isBlurry,
      });

    } catch (e) {
      setState(() {
        isProcessing = false;
        errorMessage = "Could not analyse bill. Please retake clearly.";
      });
    }
  }

  /// ============================================================
  /// UI
  /// ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0F14),
        elevation: 0,
        title: const Text("Scan Bill"),
      ),
      body: Stack(
        children: [

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF141E30), Color(0xFF243B55)],
                    ),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: Column(
                    children: const [
                      Icon(Icons.document_scanner_rounded,
                          size: 60, color: Colors.white),
                      SizedBox(height: 16),
                      Text(
                        "Capture your bill clearly",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Make sure total amount is visible",
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                _actionButton(
                  icon: Icons.camera_alt_rounded,
                  text: "Use Camera",
                  gradient: const LinearGradient(
                    colors: [Color(0xFF00C6FF), Color(0xFF0072FF)],
                  ),
                  onTap: () => _pickImage(ImageSource.camera),
                ),

                const SizedBox(height: 16),

                _actionButton(
                  icon: Icons.photo_library_rounded,
                  text: "Choose from Gallery",
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF416C), Color(0xFFFF4B2B)],
                  ),
                  onTap: () => _pickImage(ImageSource.gallery),
                ),

                if (errorMessage != null) ...[
                  const SizedBox(height: 20),
                  Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ]
              ],
            ),
          ),

          if (isProcessing)
            Container(
              color: Colors.black.withOpacity(0.7),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      "Analyzing Bill...",
                      style: TextStyle(color: Colors.white),
                    )
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String text,
    required Gradient gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 12),
            Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}