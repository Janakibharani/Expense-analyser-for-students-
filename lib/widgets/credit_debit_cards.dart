import 'package:flutter/material.dart';

class CreditDebitCards extends StatelessWidget {
  final double creditedAmount;
  final double debitedAmount;

  const CreditDebitCards({
    super.key,
    required this.creditedAmount,
    required this.debitedAmount,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _FinanceCard(
            title: "Credited",
            amount: creditedAmount,
            amountColor: const Color(0xFFD6FFE9),
            icon: "💸",
            gradient: const [
           
              Color(0xFF145C45), // rich emerald
              
              Color(0xFF1F8F6A), // soft mint green
            ],
            glowColor: const Color(0xFF1F8F6A),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _FinanceCard(
            title: "Debited",
            amount: debitedAmount,
            amountColor: const Color(0xFFFFE4EC),
            icon: "💳",
            gradient: const [
             
              Color(0xFF3A1C71),
                                Color(0xFFD76D77)
            ],
            glowColor: const Color(0xFF8E3A57),
          ),
        ),
      ],
    );
  }
}

class _FinanceCard extends StatelessWidget {
  final String title;
  final double amount;
  final Color amountColor;
  final String icon;
  final List<Color> gradient;
  final Color glowColor;

  const _FinanceCard({
    required this.title,
    required this.amount,
    required this.amountColor,
    required this.icon,
    required this.gradient,
    required this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        boxShadow: [
          // soft colored glow
          BoxShadow(
            color: glowColor.withOpacity(0.15),
            blurRadius: 22,
            spreadRadius: 1,
            offset: const Offset(0, 8),
          ),
          // depth shadow
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // subtle glass overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                color: Colors.white.withOpacity(0.025),
              ),
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TITLE + ICON
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    icon,
                    style: const TextStyle(fontSize: 26),
                  ),
                ],
              ),
              const Spacer(),

              // AMOUNT (overflow safe)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  "₹ ${amount.toStringAsFixed(0)}",
                  style: TextStyle(
                    color: amountColor,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}