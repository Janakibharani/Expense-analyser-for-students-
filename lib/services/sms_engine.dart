import 'package:flutter/foundation.dart';
import 'package:telephony/telephony.dart';

import '../services/sms_permission_service.dart';
import '../services/duplicate_checker.dart';

import '../utils/sms_filters.dart';
import '../utils/amount_parser.dart';
import '../utils/txn_type_detector.dart';
import '../utils/category_mapper.dart';
import '../utils/transfer_receiver_extractor.dart';

import '../providers/dashboard_provider.dart';
import '../db/app_database.dart';
import '../models/transaction_model.dart';

/// 🔥 SINGLE BRAIN FOR ALL SMS LOGIC
class SmsEngine {
  SmsEngine._();
  static final SmsEngine instance = SmsEngine._();

  final Telephony _telephony = Telephony.instance;
  bool _initialized = false;

  /// ENTRY POINT
  Future<void> init() async {
    if (_initialized) return;

    debugPrint("📩 SmsEngine init started");

    final hasPermission =
        await SmsPermissionService.requestSmsPermission();

    if (!hasPermission) {
      debugPrint("❌ SMS permission denied");
      return;
    }

    // 1️⃣ Read all existing SMS
    await _readAllExistingSms();

    // 2️⃣ Listen for new SMS (foreground + background)
    _startRealtimeListener();

    _initialized = true;
    debugPrint("✅ SmsEngine init completed");
  }

  // ---------------------------------------------------------------------------
  // 📦 READ ALL EXISTING SMS
  // ---------------------------------------------------------------------------

  Future<void> _readAllExistingSms() async {
    debugPrint("📥 Inbox full scan started");

    final messages = await _telephony.getInboxSms(
      columns: [
        SmsColumn.ADDRESS,
        SmsColumn.BODY,
        SmsColumn.DATE,
      ],
      sortOrder: [OrderBy(SmsColumn.DATE, sort: Sort.DESC)],
    );

    const batchSize = 50;

    for (int i = 0; i < messages.length; i += batchSize) {
      final batch = messages.skip(i).take(batchSize);
      for (final sms in batch) {
        await _processSms(sms);
      }
      await Future.delayed(const Duration(milliseconds: 30));
    }

    await DashboardProvider.instance.updateFromDb();

    // 🔁 One-time re-categorisation
    await DashboardProvider.instance.reCategoriseOldTransactions();

    debugPrint("✅ Inbox scan completed");
  }

  // ---------------------------------------------------------------------------
  // 📡 REALTIME LISTENER (FOREGROUND + BACKGROUND)
  // ---------------------------------------------------------------------------

  void _startRealtimeListener() {
    _telephony.listenIncomingSms(
      onNewMessage: (SmsMessage sms) async {
        debugPrint("📨 New SMS (foreground)");

        await _processSms(sms);
        await DashboardProvider.instance.updateFromDb();
      },
      onBackgroundMessage: _onBackgroundSms,
      listenInBackground: true,
    );
  }

  // ---------------------------------------------------------------------------
  // 🧠 CORE SMS LOGIC
  // ---------------------------------------------------------------------------

  Future<void> _processSms(SmsMessage sms) async {
    final sender = sms.address ?? '';
    final body = sms.body ?? '';
    if (body.isEmpty) return;

    if (!SmsFilters.isValidSender(sender)) return;
    if (!SmsFilters.containsTransactionKeyword(body)) return;
    if (!SmsFilters.isRealTransaction(body)) return;

    final amount = AmountParser.extractAmount(body);
    if (amount == null || amount <= 0) return;

    final txnType = TxnTypeDetector.detect(body);
    if (txnType == null) return;

    final isDuplicate = await DuplicateChecker.isDuplicate(
      amount: amount,
      sms: sms,
      txnType: txnType,
    );

    if (isDuplicate) return;

    await _saveTransaction(
      amount: amount,
      txnType: txnType,
      sms: sms,
    );
  }

  // ---------------------------------------------------------------------------
  // 💾 SAVE TRANSACTION (TRANSFER NAME – CONSTANT RULE 🔒)
  // ---------------------------------------------------------------------------

  Future<void> _saveTransaction({
    required double amount,
    required TxnType txnType,
    required SmsMessage sms,
  }) async {
    final body = sms.body ?? '';

    final accountLast4 =
        RegExp(r'XX(\d{4})').firstMatch(body)?.group(1) ?? "0000";

    final txnRef =
        RegExp(r'(UPI Ref|Ref|Txn Ref)[^\d]*(\d+)',
                caseSensitive: false)
            .firstMatch(body)
            ?.group(2);

    final isDebit = txnType == TxnType.debit;

    final category =
        isDebit ? CategoryMapper.mapFromSms(body) : null;

    String? transferName;

    if (isDebit && category?.name == 'transfer') {
      final extracted =
          TransferReceiverExtractor.extract(body);

      // 🔒 CONSTANT RULE
      transferName = (extracted != null &&
              extracted.trim().length >= 3)
          ? extracted.trim()
          : "Person / Unknown";
    }

    final model = TransactionModel(
      amount: amount,
      type: isDebit
          ? TransactionType.debit
          : TransactionType.credit,
      date: DateTime.fromMillisecondsSinceEpoch(sms.date ?? 0),
      accountLast4: accountLast4,
      txnRef: txnRef,
      rawSms: body,
      category: category,
      transferName: transferName,
    );

    await AppDatabase.instance.insertTransaction(model);
  }
}

/// ---------------------------------------------------------------------------
/// 📩 BACKGROUND SMS HANDLER (TOP-LEVEL – MUST!)
/// ---------------------------------------------------------------------------

@pragma('vm:entry-point')
Future<void> _onBackgroundSms(SmsMessage sms) async {
  debugPrint("📨 New SMS (background)");

  await SmsEngine.instance._processSms(sms);
  await DashboardProvider.instance.updateFromDb();
}
