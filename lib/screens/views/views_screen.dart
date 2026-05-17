import 'package:flutter/material.dart';
import '../../db/app_database.dart';
import '../../models/transaction_model.dart';

class ViewsScreen extends StatefulWidget {
  const ViewsScreen({super.key});

  @override
  State<ViewsScreen> createState() => _ViewsScreenState();
}

class _ViewsScreenState extends State<ViewsScreen> {
  bool isCalendar = true;

  DateTime currentMonth =
      DateTime(DateTime.now().year, DateTime.now().month);

  DateTime selectedDate = DateTime.now();
  final DateTime today = DateTime.now();

  List<TransactionModel> monthTransactions = [];
  List<TransactionModel> timelineTransactions = [];
  Set<int> daysWithTransactions = {};

  double selectedIncome = 0;
  double selectedExpense = 0;

  List<TransactionModel> selectedDayTransactions = [];
  String? selectedMode;

  String selectedFilter = "Last 30 Days";

  @override
  void initState() {
    super.initState();
    _loadMonthData();
    _loadTimelineData();
  }

  // ─────────────── MONTH DATA ───────────────

  Future<void> _loadMonthData() async {
    final txns =
        await AppDatabase.instance.getTransactionsByMonth(currentMonth);

    final Set<int> days = {};
    for (final t in txns) {
      days.add(t.date.day);
    }

    setState(() {
      monthTransactions = txns;
      daysWithTransactions = days;
    });

    _loadSelectedDateData();
  }

  Future<void> _loadSelectedDateData() async {
    final txns =
        await AppDatabase.instance.getTransactionsByDate(selectedDate);

    double income = 0;
    double expense = 0;

    for (final t in txns) {
      if (t.isCredit) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }

    setState(() {
      selectedIncome = income;
      selectedExpense = expense;
      selectedDayTransactions = txns;
      selectedMode = null;
    });
  }

  // ─────────────── TIMELINE DATA ───────────────

  Future<void> _loadTimelineData() async {
    final all = await AppDatabase.instance.getAllTransactions();

    DateTime start = today.subtract(const Duration(days: 30));

    switch (selectedFilter) {
      case "Today":
        start = DateTime(today.year, today.month, today.day);
        break;
      case "Yesterday":
        final y = today.subtract(const Duration(days: 1));
        start = DateTime(y.year, y.month, y.day);
        break;
      case "Last 7 Days":
        start = today.subtract(const Duration(days: 7));
        break;
      case "Last 60 Days":
        start = today.subtract(const Duration(days: 60));
        break;
      case "All":
        start = DateTime(2000);
        break;
    }

    final filtered =
        all.where((t) => t.date.isAfter(start)).toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    setState(() {
      timelineTransactions = filtered;
    });
  }

  // ─────────────── BUILD ───────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F14),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Views",
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                          color: Colors.white)),
                  if (!isCalendar) _filterDropdown(),
                ],
              ),

              const SizedBox(height: 20),
              _premiumTabs(),
              const SizedBox(height: 30),

              if (isCalendar) ...[
                _monthHeader(),
                const SizedBox(height: 20),
                _weekRow(),
                const SizedBox(height: 20),
                _calendarGrid(),
                const SizedBox(height: 30),
                _reviewCard(),
                const SizedBox(height: 20),
                _incomeExpenseCards(),
                const SizedBox(height: 20),
                if (selectedMode != null) _transactionList(),
              ] else ...[
                _timelineView(),
              ],

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // ─────────────── FILTER ───────────────

  Widget _filterDropdown() {
    return DropdownButton<String>(
      value: selectedFilter,
      dropdownColor: const Color(0xFF1E252C),
      underline: const SizedBox(),
      style: const TextStyle(color: Colors.white),
      items: [
        "Today",
        "Yesterday",
        "Last 7 Days",
        "Last 30 Days",
        "Last 60 Days",
        "All"
      ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: (value) {
        setState(() => selectedFilter = value!);
        _loadTimelineData();
      },
    );
  }

  // ─────────────── SEPARATE TABS ───────────────
  
  Widget _premiumTabs() {
    return Row(
      children: [
        Expanded(
          child: _tabCard(Icons.calendar_today, "Calendar", true),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _tabCard(Icons.show_chart, "Timeline", false),
        ),
      ],
    );
  }

  Widget _tabCard(IconData icon, String title, bool value) {
    final active = isCalendar == value;

    return GestureDetector(
      onTap: () {
        setState(() => isCalendar = value);
        if (!value) _loadTimelineData();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: active
              ? const LinearGradient(
                  colors: [
                    Color(0xFF3A1C71),
                    Color(0xFFD76D77),
                  ],
                )
              : null,
          color: active ? null : const Color(0xFF1E252C),
          boxShadow: active
              ? [
                  BoxShadow(
                    color:
                        const Color(0xFFD76D77).withOpacity(0.25),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  )
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                color:
                    active ? Colors.white : Colors.white54),
            const SizedBox(width: 10),
            Text(title,
                style: TextStyle(
                    color: active
                        ? Colors.white
                        : Colors.white54,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  // ─────────────── INCOME / EXPENSE ───────────────

  Widget _incomeExpenseCards() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => selectedMode = "expense"),
            child: _amountCard(
              "Expense",
              selectedExpense,
              const LinearGradient(
                colors: [
                  Color(0xFF3A1C71),
                  Color(0xFFD76D77),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => selectedMode = "income"),
            child: _amountCard(
              "Income",
              selectedIncome,
              const LinearGradient(
                colors: [
                  Color(0xFF11998E),
                  Color(0xFF38EF7D),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _amountCard(
      String title, double amount, Gradient gradient) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(26),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 10),
          Text("₹${amount.toStringAsFixed(2)}",
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // ─────────────── TRANSACTION LIST ───────────────

  Widget _transactionList() {
    final filtered = selectedDayTransactions.where((t) {
      if (selectedMode == "income") return t.isCredit;
      return t.isDebit;
    }).toList();

    return Column(
      children: filtered.map((txn) {
        final isCredit = txn.isCredit;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E252C),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: isCredit
                    ? const Color(0xFF38EF7D)
                    : const Color(0xFFD76D77),
                child: Icon(
                    isCredit
                        ? Icons.arrow_downward
                        : Icons.arrow_upward,
                    color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  txn.transferName ??
                      txn.merchant ??
                      "Transaction",
                  style: const TextStyle(
                      color: Colors.white, fontSize: 16),
                ),
              ),
              Text(
                "${isCredit ? '+' : '-'} ₹${txn.amount.toStringAsFixed(2)}",
                style: TextStyle(
                    color: isCredit
                        ? const Color(0xFF38EF7D)
                        : const Color(0xFFD76D77),
                    fontWeight: FontWeight.bold),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ─────────────── TIMELINE VIEW ───────────────

  Widget _timelineView() {
  int globalIndex = 0;

  if (timelineTransactions.isEmpty) {
    return const Padding(
      padding: EdgeInsets.only(top: 50),
      child: Center(
        child: Text(
          "No data",
          style: TextStyle(color: Colors.white54),
        ),
      ),
    );
  }

  Map<String, List<TransactionModel>> grouped = {};

  for (var txn in timelineTransactions) {
    final key =
        "${txn.date.day}-${txn.date.month}-${txn.date.year}";
    grouped.putIfAbsent(key, () => []).add(txn);
  }

  const months = [
    "Jan","Feb","Mar","Apr","May","Jun",
    "Jul","Aug","Sep","Oct","Nov","Dec"
  ];

  return Column(
    children: grouped.entries.map((entry) {

      final parts = entry.key.split("-");
      final day = int.parse(parts[0]);
      final month = int.parse(parts[1]);

      return Column(
        children: [

          const SizedBox(height: 30),

          /// DATE CAPSULE
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "${months[month - 1]} $day",
                  style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          ...entry.value.map((txn) {

            final isLeft = globalIndex % 2 == 0;
            globalIndex++;

            final isCredit = txn.isCredit;
            final time =
                TimeOfDay.fromDateTime(txn.date)
                    .format(context);

            return Container(
              margin:
                  const EdgeInsets.symmetric(vertical: 25),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [

                  /// LEFT SIDE CARD
                  if (isLeft)
                    Expanded(
                      child: _timelineCard(
                          txn, isCredit, time),
                    )
                  else
                    const Expanded(child: SizedBox()),

                  /// CENTER LINE + DOT
                  Container(
                    width: 40,
                    alignment: Alignment.center,
                    child: Column(
                      children: [
                        Container(
                          width: 2,
                          height: 40,
                          color: Colors.white24,
                        ),
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: isCredit
                                ? const Color(0xFF38EF7D)
                                : const Color(0xFFD76D77),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Container(
                          width: 2,
                          height: 40,
                          color: Colors.white24,
                        ),
                      ],
                    ),
                  ),

                  /// RIGHT SIDE CARD
                  if (!isLeft)
                    Expanded(
                      child: _timelineCard(
                          txn, isCredit, time),
                    )
                  else
                    const Expanded(child: SizedBox()),
                ],
              ),
            );
          }).toList(),
        ],
      );
    }).toList(),
  );
}
  // ───────────────────────── MONTH HEADER ─────────────────────────

Widget _monthHeader() {
  const months = [
    "January","February","March","April","May","June",
    "July","August","September","October","November","December"
  ];

  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      IconButton(
        icon: const Icon(Icons.chevron_left, color: Colors.white70),
        onPressed: () {
          setState(() {
            currentMonth =
                DateTime(currentMonth.year, currentMonth.month - 1);
          });
          _loadMonthData();
        },
      ),
      Text(
        "${months[currentMonth.month - 1]} ${currentMonth.year}",
        style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600),
      ),
      IconButton(
        icon: const Icon(Icons.chevron_right, color: Colors.white70),
        onPressed: () {
          final next =
              DateTime(currentMonth.year, currentMonth.month + 1);
          if (next.isAfter(DateTime(today.year, today.month))) return;
          setState(() => currentMonth = next);
          _loadMonthData();
        },
      ),
    ],
  );
}

// ───────────────────────── WEEK ROW ─────────────────────────

Widget _weekRow() {
  const days = ["Sun","Mon","Tue","Wed","Thu","Fri","Sat"];
  return Row(
    children: days
        .map((d) => Expanded(
              child: Center(
                child: Text(d,
                    style:
                        const TextStyle(color: Colors.white54)),
              ),
            ))
        .toList(),
  );
}

// ───────────────────────── CALENDAR GRID ─────────────────────────

Widget _calendarGrid() {
  final firstDay =
      DateTime(currentMonth.year, currentMonth.month, 1);
  final totalDays =
      DateTime(currentMonth.year, currentMonth.month + 1, 0).day;
  final startWeekday = firstDay.weekday % 7;

  return GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    itemCount: startWeekday + totalDays,
    gridDelegate:
        const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 7,
      mainAxisSpacing: 20,
      crossAxisSpacing: 6,
      childAspectRatio: 0.9,
    ),
    itemBuilder: (context, index) {
      if (index < startWeekday) return const SizedBox();

      final day = index - startWeekday + 1;

      final isSelected =
          selectedDate.day == day &&
              selectedDate.month == currentMonth.month;

      return GestureDetector(
        onTap: () {
          setState(() {
            selectedDate = DateTime(
                currentMonth.year,
                currentMonth.month,
                day);
          });
          _loadSelectedDateData();
        },
        child: Column(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFFFC1B4)
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: Text(
                "$day",
                style: TextStyle(
                    color: isSelected
                        ? Colors.black
                        : Colors.white),
              ),
            ),
            const SizedBox(height: 4),
            if (daysWithTransactions.contains(day))
              Container(
                width: 5,
                height: 5,
                decoration: const BoxDecoration(
                  color: Colors.orange,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      );
    },
  );
}

// ───────────────────────── REVIEW CARD ─────────────────────────

Widget _reviewCard() {
  const months = [
    "January","February","March","April","May","June",
    "July","August","September","October","November","December"
  ];

  return Container(
    height: 70,
    width: double.infinity,
    decoration: BoxDecoration(
      color: const Color(0xFF1E252C),
      borderRadius: BorderRadius.circular(20),
    ),
    alignment: Alignment.center,
    child: Text(
      "Review ${selectedDate.day} ${months[selectedDate.month - 1]}",
      style: const TextStyle(
        color: Colors.white,
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}
  Widget _timelineCard(
    TransactionModel txn,
    bool isCredit,
    String time,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: 20, vertical: 18),
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1E252C),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${isCredit ? '+' : '-'} ₹${txn.amount.toStringAsFixed(2)}",
            style: TextStyle(
              color: isCredit
                  ? const Color(0xFF38EF7D)
                  : const Color(0xFFD76D77),
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            time,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}