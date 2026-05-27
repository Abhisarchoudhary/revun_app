enum LoanType { instant, flex }

enum LoanFrequency { weekly, biWeekly }

enum FlexEligibility { needsCheck, checking, approved, denied, ineligible }

class LoanFeatureBullet {
  final String iconKey;
  final String title;
  final String description;

  const LoanFeatureBullet({
    required this.iconKey,
    required this.title,
    required this.description,
  });
}

class LoanQuote {
  final LoanType type;
  final double amount;
  final int weeksRemaining;
  final double interestRatePct;
  final LoanFrequency frequency;

  const LoanQuote({
    required this.type,
    required this.amount,
    required this.weeksRemaining,
    required this.interestRatePct,
    required this.frequency,
  });

  double get weeklyPayment {
    if (weeksRemaining <= 0) return amount;
    final total = amount * (1 + interestRatePct / 100);
    return total / weeksRemaining;
  }

  double get biWeeklyPayment => weeklyPayment * 2;

  double get installment =>
      frequency == LoanFrequency.weekly ? weeklyPayment : biWeeklyPayment;
}
