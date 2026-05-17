class BankNameCleaner {

  static String clean(String raw) {
    if (raw.contains("-")) {
      return raw.split("-").last;
    }
    return raw;
  }
}
