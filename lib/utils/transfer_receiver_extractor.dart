class TransferReceiverExtractor {
  static String? extract(String body) {
    final raw = body;
    final text = body.toLowerCase();

    // ==================================================
    // 1️⃣ PATTERN: "to NAME" (most banks)
    // ==================================================
    final toMatch = RegExp(
      r'\b(?:to|paid to|sent to)\s+([A-Za-z .]{3,})',
      caseSensitive: false,
    ).firstMatch(raw);

    if (toMatch != null) {
      final name = _cleanName(toMatch.group(1));
      if (_isValidHumanName(name)) return name;
    }

    // ==================================================
    // 2️⃣ PATTERN: UPI / P2A (PERSON → PERSON)
    // Example:
    // UPI/P2A/531494711522/R S NISHANTH
    // ==================================================
    final p2aMatch = RegExp(
      r'UPI\/P2A\/\d+\/([A-Z .]{3,})',
      caseSensitive: false,
    ).firstMatch(raw);

    if (p2aMatch != null) {
      final name = _cleanName(p2aMatch.group(1));
      if (_isValidHumanName(name)) return name;
    }

    // ==================================================
    // 3️⃣ PATTERN: Generic UPI last segment fallback
    // Example:
    // UPI/XXX/XXX/NAME
    // ==================================================
    final genericUpiMatch = RegExp(
      r'UPI\/[A-Z0-9]+\/\d+\/([A-Z .]{3,})',
      caseSensitive: false,
    ).firstMatch(raw);

    if (genericUpiMatch != null) {
      final name = _cleanName(genericUpiMatch.group(1));
      if (_isValidHumanName(name)) return name;
    }

    // ==================================================
    // ❌ NOTHING RELIABLE FOUND
    // ==================================================
    return null;
  }

  // ==================================================
  // 🧹 CLEAN NAME
  // ==================================================
  static String? _cleanName(String? input) {
    if (input == null) return null;

    var name = input;

    // remove UPI handles (@ybl, @oksbi, etc)
    name = name.split('@').first;

    // remove digits & symbols
    name = name.replaceAll(RegExp(r'[^A-Za-z ]'), '');

    // normalize spaces
    name = name.replaceAll(RegExp(r'\s+'), ' ').trim();

    if (name.length < 3) return null;

    return _capitalize(name);
  }

  // ==================================================
  // 🧠 HUMAN NAME VALIDATION (MOST IMPORTANT)
  // ==================================================
  static bool _isValidHumanName(String? name) {
  if (name == null) return false;

  final lower = name.toLowerCase().trim();

  // ❌ HARD BLOCK — SYSTEM / SELF
  const blockedExact = [
    'your',
    'your account',
    'your a/c',
    'account',
    'a/c',
    'self',
    'own',
    'xxx',
  ];

  if (blockedExact.contains(lower)) return false;

  // ❌ CONTAINS BLOCK
  const blockedContains = [
    'your',
    'account',
    'a/c',
    'acc',
  ];

  for (final b in blockedContains) {
    if (lower.contains(b)) return false;
  }

  // ❌ MERCHANT WORDS
  const merchantWords = [
    'hotel','restaurant','cafe','shop','store',
    'mart','supermarket','farm','fresh',
    'bakery','bavan','bhavan'
  ];

  for (final w in merchantWords) {
    if (lower.contains(w)) return false;
  }

  // length safety
  if (name.length < 3) return false;

  return true;
}


  // ==================================================
  // ✨ CAPITALIZE
  // ==================================================
  static String _capitalize(String input) {
    return input
        .split(' ')
        .where((e) => e.isNotEmpty)
        .map((w) =>
            w.length == 1
                ? w.toUpperCase()
                : w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }
}
     