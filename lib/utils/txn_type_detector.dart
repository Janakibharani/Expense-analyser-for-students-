enum TxnType { credit, debit }

class TxnTypeDetector {
  static TxnType? detect(String body) {
    final text = body.toLowerCase();

    // ==================================================
    // 0️⃣ MUST HAVE AMOUNT (₹ / rs / inr)
    // ==================================================
    final hasAmount =
        RegExp(r'(₹|rs\.?|inr)\s?\d').hasMatch(text);
    if (!hasAmount) return null;

    // ==================================================
    // 1️⃣ HARD BLOCK – FAILED / CANCELLED / REVERSAL (NO TXN)
    // ==================================================
    if (_containsAny(text, [
      'failed',
      'declined',
      'cancelled',
      'unsuccessful',
      'timeout',
      'could not be completed',
      'reverted',
    ])) {
      return null;
    }

    // ==================================================
    // 2️⃣ REFUND / CASHBACK / REVERSAL CREDIT
    // ==================================================
    if (_containsAny(text, [
      'refund',
      'cashback',
      'reversal credited',
      'reversed and credited',
      'chargeback',
    ])) {
      return TxnType.credit;
    }

    // ==================================================
    // 3️⃣ CREDIT (STRONG SIGNALS)
    // ==================================================
    if (_containsAny(text, [
      'credited',
      'received',
      'deposit',
      'salary',
      'interest',
      'cr ',
      ' cr.',
    ]) &&
        _hasAccountOrUpi(text)) {
      return TxnType.credit;
    }

    // ==================================================
    // 4️⃣ DEBIT (STRONG SIGNALS)
    // ==================================================
    if (_containsAny(text, [
      'debited',
      'debit',
      'paid',
      'spent',
      'sent',
      'purchase',
      'withdrawn',
      'used',
      'dr ',
      ' dr.',
      'trf to',
      'transfer to',
    ]) &&
        _hasAccountOrUpi(text)) {
      return TxnType.debit;
    }

    // ==================================================
    // 5️⃣ FALLBACK RULE (GENERIC BANK SMS)
    // ==================================================
    if (_hasAccountOrUpi(text)) {
      if (text.contains('credit')) return TxnType.credit;
      if (text.contains('debit')) return TxnType.debit;
    }

    // ==================================================
    // 6️⃣ UNKNOWN → IGNORE (HONEST)
    // ==================================================
    return null;
  }

  // ==================================================
  // 🔧 HELPERS
  // ==================================================

  static bool _containsAny(String text, List<String> words) {
    for (final w in words) {
      if (text.contains(w)) return true;
    }
    return false;
  }

  /// Account / UPI / Card reference = REAL transaction
  static bool _hasAccountOrUpi(String text) {
    return RegExp(
      r'(a/c|acct|account|upi|card|txn|ref|utr|imps|neft|rtgs)',
      caseSensitive: false,
    ).hasMatch(text);
  }
}
