class SmsFilters {
  // ---------------------------------------------------------------------------
  // 🔹 SENDER FILTER (SOFT FILTER – UNIVERSAL)
  // ---------------------------------------------------------------------------
  static bool isValidSender(String sender) {
    if (sender.isEmpty) return false;

    final s = sender.toUpperCase();

    // ❌ Block personal phone numbers (friends / contacts)
    // Examples: 9876543210, +919876543210
    final isPhoneNumber = RegExp(r'^\+?\d+$').hasMatch(s);
    if (isPhoneNumber) return false;

    // ✅ Allow all system senders:
    // Banks, UPI, wallets, payment gateways, payments banks
    // Sender name enna irundhaalum OK
    return true;
  }

  // ---------------------------------------------------------------------------
  // 🔹 KEYWORD FILTER (FIRST LEVEL BODY CHECK)
  // ---------------------------------------------------------------------------
  static bool containsTransactionKeyword(String body) {
    final text = body.toLowerCase();

    return text.contains("debited") ||
        text.contains("credited") ||
        text.contains("paid") ||
        text.contains("spent") ||
        text.contains("upi") ||
        text.contains("txn") ||
        text.contains("transaction") ||
        text.contains("rs") ||
        text.contains("inr");
  }

  // ---------------------------------------------------------------------------
  // 🔹 REAL TRANSACTION VS INFO / BALANCE SMS
  // ---------------------------------------------------------------------------
  static bool isRealTransaction(String body) {
    final text = body.toLowerCase();

    // ❌ Ignore pure balance / info messages
    // Example: "Your balance is INR 5,000"
    if (text.contains("balance") &&
        !text.contains("paid") &&
        !text.contains("debited") &&
        !text.contains("credited")) {
      return false;
    }

    // ❌ Ignore OTP / verification messages
    if (text.contains("otp") ||
        text.contains("one time password") ||
        text.contains("verification code")) {
      return false;
    }

    // ❌ Ignore offers / promotions
    if (text.contains("offer") ||
        text.contains("cashback") ||
        text.contains("discount")) {
      return false;
    }

    // ✅ Everything else that passed above filters = real transaction
    return true;
  }
}
