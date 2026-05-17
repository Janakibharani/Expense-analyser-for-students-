import 'package:telephony/telephony.dart';
import '../utils/txn_type_detector.dart';
import '../db/app_database.dart';

class DuplicateChecker {
  static Future<bool> isDuplicate({
    required double amount,
    required SmsMessage sms,
    required TxnType txnType,
  }) async {
    final db = AppDatabase.instance;

    final smsTime =
        DateTime.fromMillisecondsSinceEpoch(sms.date ?? 0);

    final fromTime = smsTime.subtract(const Duration(minutes: 5));
    final toTime = smsTime.add(const Duration(minutes: 5));

    return db.isTransactionExists(
      amount: amount,
      type: txnType,
      from: fromTime,
      to: toTime,
      accountLast4: _extractLast4(sms.body ?? ''),
    );
    
  }

  static String _extractLast4(String body) {
    final match = RegExp(r'XX(\d{4})').firstMatch(body);
    return match?.group(1) ?? "0000";
  }
}
