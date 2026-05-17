enum ExpenseCategory {
  food,
  travel,
  shopping,
  mobile,
  education,
  health,
  entertainment,
  xerox,
  transfer,
}

extension ExpenseCategoryX on ExpenseCategory {
  /// Emoji for UI
  String get emoji {
    switch (this) {
      case ExpenseCategory.food:
        return "🍔";
      case ExpenseCategory.travel:
        return "🚌";
      case ExpenseCategory.shopping:
        return "🛍️";
      case ExpenseCategory.mobile:
        return "📱";
      case ExpenseCategory.education:
        return "🎓";
      case ExpenseCategory.health:
        return "💊";
      case ExpenseCategory.entertainment:
        return "🎮";
      case ExpenseCategory.xerox:
        return "📚";
      case ExpenseCategory.transfer:
        return "💸";
    }
  }

  /// Human readable label
  String get label {
    switch (this) {
      case ExpenseCategory.food:
        return "Food & Drinks";
      case ExpenseCategory.travel:
        return "Travel";
      case ExpenseCategory.shopping:
        return "Shopping";
      case ExpenseCategory.mobile:
        return "Mobile & Internet";
      case ExpenseCategory.education:
        return "Education";
      case ExpenseCategory.health:
        return "Health";
      case ExpenseCategory.entertainment:
        return "Entertainment";
      case ExpenseCategory.xerox:
        return "Xerox / Print";
      case ExpenseCategory.transfer:
        return "Transfer";
    }
  }
}
