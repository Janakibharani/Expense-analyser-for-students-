import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:telephony/telephony.dart';

class SmsPermissionService {
  SmsPermissionService._();

  /// 🔐 Request SMS permission (Android only)
  static Future<bool> requestSmsPermission() async {
    if (!Platform.isAndroid) {
      debugPrint("ℹ️ SMS permission not required (non-Android)");
      return false;
    }

    final telephony = Telephony.instance;

    try {
      final bool? granted =
          await telephony.requestSmsPermissions;

      if (granted == true) {
        debugPrint("✅ SMS permission granted");
        return true;
      } else {
        debugPrint("❌ SMS permission denied");
        return false;
      }
    } catch (e) {
      debugPrint("🚫 SMS permission error: $e");
      return false;
    }
  }
}
