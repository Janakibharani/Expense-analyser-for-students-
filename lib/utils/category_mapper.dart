import 'expense_category.dart';

class CategoryMapper {
  static ExpenseCategory mapFromSms(String body) {
    final text = body.toLowerCase();

    // ==================================================
    // 🔥 STEP 0 — P2M (MERCHANT UPI) DETECTION
    // ==================================================
    final isP2M = text.contains('upi/p2m');
    final isP2A = text.contains('upi/p2a');

    // ==================================================
    // 🟢 FOOD & GROCERIES
    // ==================================================
    if (_containsAny(text, [
      'zomato','swiggy','zepto','blinkit','instamart',
      'hotel','restaurant','biryani','cafe','bakery',
      'mess','canteen','food','dining','kitchen',
      'tea','coffee','farm','fresh','hotel','bhavan','bavan'
    ])) {
      return ExpenseCategory.food;
    }

    // ==================================================
    // 🟣 TRAVEL & TRANSPORT
    // ==================================================
    if (_containsAny(text, [
      'uber','ola','rapido','irctc','redbus',
      'bus','train','metro','flight','indigo',
      'petrol','diesel','fuel','toll','parking'
    ])) {
      return ExpenseCategory.travel;
    }

    // ==================================================
    // 🛍️ SHOPPING
    // ==================================================
    if (_containsAny(text, [
      'amazon','flipkart','meesho','ajio','myntra',
      'shop','store','mart','supermarket',
      'dmart','reliance','mall'
    ])) {
      return ExpenseCategory.shopping;
    }

    // ==================================================
    // 📱 MOBILE & INTERNET
    // ==================================================
    if (_containsAny(text, [
      'recharge','airtel','jio','vi ',
      'vodafone','idea','bsnl',
      'mobile','internet','data','wifi','broadband'
    ])) {
      return ExpenseCategory.mobile;
    }

    // ==================================================
    // 🎓 EDUCATION
    // ==================================================
    if (_containsAny(text, [
      'college','university','school','fees','exam',
      'semester','education','nptel','iit',
      'anna university','vit','srm'
    ])) {
      return ExpenseCategory.education;
    }

    // ==================================================
    // 💊 HEALTH & MEDICAL
    // ==================================================
    if (_containsAny(text, [
      'hospital','clinic','medical','pharmacy',
      'apollo','medicine','doctor','health'
    ])) {
      return ExpenseCategory.health;
    }

    // ==================================================
    // 🎮 ENTERTAINMENT
    // ==================================================
    if (_containsAny(text, [
      'netflix','spotify','prime video',
      'hotstar','movie','bookmyshow','game'
    ])) {
      return ExpenseCategory.entertainment;
    }

    // ==================================================
    // 💸 TRANSFER — STRICT HUMAN RULE
    // ==================================================
    if (isP2A && _looksLikePerson(text)) {
      return ExpenseCategory.transfer;
    }

    // ==================================================
    // ❗ P2M but NOT matched above → Shopping (safe)
    // ==================================================
    if (isP2M) {
      return ExpenseCategory.shopping;
    }

    // ==================================================
    // 🤝 DEFAULT FALLBACK (HONEST)
    // ==================================================
    return ExpenseCategory.transfer;
  }

  // ==================================================
  // 🔧 HELPERS
  // ==================================================

  static bool _containsAny(String text, List<String> keys) {
    for (final k in keys) {
      if (text.contains(k)) return true;
    }
    return false;
  }

  /// Human transfer detection (NOT shop / hotel / org)
  static bool _looksLikePerson(String text) {
    final hasTo = RegExp(r'\b(to|trf to|sent to)\s+[a-z]').hasMatch(text);

    final businessWords = [
      'hotel','shop','store','restaurant','cafe',
      'mart','supermarket','hospital','college',
      'farm','fresh','bakery','bhavan','bavan'
    ];

    final isBusiness =
        businessWords.any((w) => text.contains(w));

    return hasTo && !isBusiness;
  }
}
