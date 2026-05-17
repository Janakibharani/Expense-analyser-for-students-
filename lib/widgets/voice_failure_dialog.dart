import 'package:flutter/material.dart';

class VoiceFailureDialog {

  static Future<void> show(
      BuildContext context,
      VoidCallback onRetry) {

    return showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Voice not clear"),
        content: const Text(
          "Your voice was not clear.\nPlease speak clearly and try again.",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onRetry();
            },
            child: const Text("Try Again"),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(context),
            child: const Text("Cancel"),
          ),
        ],
      ),
    );
  }
}
