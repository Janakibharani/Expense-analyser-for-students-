import 'income_category.dart';

class IncomeCategoryMapper {

  static IncomeCategory detect(String sms) {
    final text = sms.toLowerCase();

    if (text.contains("salary") ||
        text.contains("payroll") ||
        text.contains("wages")) {
      return IncomeCategory.salary;
    }

    if (text.contains("scholarship") ||
        text.contains("stipend") ||
        text.contains("university") ||
        text.contains("college")) {
      return IncomeCategory.scholarship;
    }

    if (text.contains("refund") ||
        text.contains("reversal") ||
        text.contains("returned")) {
      return IncomeCategory.refund;
    }

    if (text.contains("cashback") ||
        text.contains("reward") ||
        text.contains("promo")) {
      return IncomeCategory.cashback;
    }

    if (text.contains("interest credited") ||
        text.contains("quarterly interest")) {
      return IncomeCategory.bankInterest;
    }

    if (text.contains("razorpay") ||
        text.contains("instamojo") ||
        text.contains("payment received")) {
      return IncomeCategory.freelance;
    }

    if (text.contains("upi ref")) {
      return IncomeCategory.personalTransfer;
    }

    return IncomeCategory.unknown;
  }

  static String label(IncomeCategory category) {
    switch (category) {
      case IncomeCategory.pocketMoney:
        return "Pocket Money";
      case IncomeCategory.scholarship:
        return "Scholarship";
      case IncomeCategory.salary:
        return "Salary";
      case IncomeCategory.freelance:
        return "Freelance Income";
      case IncomeCategory.refund:
        return "Refund";
      case IncomeCategory.cashback:
        return "Cashback";
      case IncomeCategory.personalTransfer:
        return "Personal Transfer";
      case IncomeCategory.bankInterest:
        return "Bank Interest";
      default:
        return "Income";
    }
  }
}
