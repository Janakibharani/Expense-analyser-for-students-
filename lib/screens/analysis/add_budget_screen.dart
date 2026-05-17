import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../db/app_database.dart';



class AddBudgetScreen extends StatefulWidget {
  const AddBudgetScreen({super.key});

  @override
  State<AddBudgetScreen> createState() => _AddBudgetScreenState();
}

class _AddBudgetScreenState extends State<AddBudgetScreen> {
  int selectedIndex = 0;

  bool isSmartMode = true; // ✅ SMART MODE CONTROL
 
  final List<String> tabs = ["Weekly", "Monthly", "Yearly"];

  DateTime selectedDate = DateTime.now();
  DateTime weekStart = DateTime.now();

  final TextEditingController amountController = TextEditingController();

  final List<Map<String, String>> categories = [
    {"name": "Food", "emoji": "🍔"},
    {"name": "Travel", "emoji": "🚌"},
    {"name": "Shopping", "emoji": "🛍️"},
    {"name": "Mobile", "emoji": "📱"},
    {"name": "Education", "emoji": "🎓"},
    {"name": "Health", "emoji": "💊"},
    {"name": "Entertainment", "emoji": "🎮"},
    {"name": "Xerox", "emoji": "📚"},
    {"name": "Transfer", "emoji": "💸"},
  ];

  List<String> selectedCategories = [];

  final PageController _pageController =
      PageController(viewportFraction: 0.35);
  int _currentPage = 0;
  String _getWeekRangeText() {
  final start = weekStart;
  final end = start.add(const Duration(days: 6));

  return "${DateFormat('MMM d').format(start)} - ${DateFormat('MMM d').format(end)}";
}

  // ✅ AUTO LOAD WHEN SCREEN OPENS
  @override
  void initState() {
    super.initState();
    _loadSmartBudget();
  }

  // ✅ SMART BUDGET LOADER
  Future<void> _loadSmartBudget() async {
    if (!isSmartMode) return;

    double value = 0;

    if (selectedIndex == 0) {
      value = await AppDatabase.instance.getSmartWeeklyBudget();
    } else if (selectedIndex == 1) {
      value = await AppDatabase.instance.getSmartMonthlyBudget();
    } else {
      value = await AppDatabase.instance.getSmartYearlyBudget();
    }

    setState(() {
      amountController.text =
          value == 0 ? "" : value.round().toString();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F14),
      body: SafeArea(
        child: SingleChildScrollView(
          padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// TOP BAR
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 20),
                  ),
                  const SizedBox(width: 10),
                  const Text("Set Budget",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w600)),
                ],
              ),

              const SizedBox(height: 30),

              /// ✅ SMART + CUSTOMIZE (ACCESSIBLE)
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          isSmartMode = true;
                        });
                        _loadSmartBudget();
                      },
                      child: _BudgetOptionCard(
                        icon: Icons.auto_awesome_rounded,
                        title: "Smart",
                        description:
                            "Let the app suggest a smart budget!",
                        gradient: LinearGradient(
                          colors: isSmartMode
                              ? const [
                                  Color(0xFF6A11CB),
                                  Color(0xFF2575FC)
                                ]
                              : const [
                                  Color(0xFF2A2F38),
                                  Color(0xFF2A2F38)
                                ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          isSmartMode = false;
                          amountController.clear();
                        });
                      },
                      child: _BudgetOptionCard(
                        icon: Icons.tune_rounded,
                        title: "Customize",
                        description:
                            "Adjust your budget manually",
                        gradient: LinearGradient(
                          colors: !isSmartMode
                              ? const [
                                  Color(0xFF11998E),
                                  Color(0xFF38EF7D)
                                ]
                              : const [
                                  Color(0xFF2A2F38),
                                  Color(0xFF2A2F38)
                                ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              /// SEGMENT CONTROL
              Container(
                height: 48,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1F26),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: List.generate(tabs.length, (index) {
                    final isSelected =
                        selectedIndex == index;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(
                              () => selectedIndex = index);

                          if (isSmartMode) {
                            _loadSmartBudget();
                          }
                        },
                        child: AnimatedContainer(
                          duration:
                              const Duration(milliseconds: 250),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.grey.shade300
                                : Colors.transparent,
                            borderRadius:
                                BorderRadius.circular(14),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            tabs[index],
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.black
                                  : Colors.white70,
                              fontWeight:
                                  FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 30),
              _buildBudgetForCard(),
              const SizedBox(height: 20),
              _buildBudgetAmountCard(),
              const SizedBox(height: 20),
              _buildIncludedCategoriesCard(),
              const SizedBox(height: 30),
           
              GestureDetector(
                onTap: () async {

              if (amountController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                     const SnackBar(
                        content: Text("Please enter a budget amount"),
                     ),
                  );
                return;
              }

    final amount = double.parse(amountController.text);

    DateTime start;
    DateTime end;
    String type;

    if (selectedIndex == 0) {
      // WEEK
      start = weekStart;
      end = weekStart.add(const Duration(days: 6));
      type = "week";
    } 
    else if (selectedIndex == 1) {
      // MONTH
      start = DateTime(selectedDate.year, selectedDate.month, 1);
      end = DateTime(selectedDate.year, selectedDate.month + 1, 0);
      type = "month";
    } 
    else {
      // YEAR
      start = DateTime(selectedDate.year, 1, 1);
      end = DateTime(selectedDate.year, 12, 31);
      type = "year";
    }

    await AppDatabase.instance.saveBudget(
      BudgetModel(
        type: type,
        amount: amount,
        startDate: start,
        endDate: end,
      ),
    );

    Navigator.pop(context, true); // IMPORTANT
  },

              child: Container(
                  width: double.infinity,
                  height: 55,
                  decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(16),
                  ),
              alignment: Alignment.center,
              child: const Text(
                   "Save",
                 style: TextStyle(
                 fontSize: 18,
                 fontWeight: FontWeight.w600,
                 color: Colors.black,
                ),
              ),
            ),
          ),

            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBudgetForCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Budget for",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: _showMonthPicker,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF141A22),
                borderRadius:
                    BorderRadius.circular(16),
                border: Border.all(
                    color: Colors.white10),
              ),
              child: Row(
                children: [
                  const Icon(
                      Icons.calendar_month_rounded,
                      color: Colors.tealAccent),
                  const SizedBox(width: 14),
                  Text(
                   
                    selectedIndex == 0
                    ? _getWeekRangeText()
                    : selectedIndex == 1
                    ? DateFormat('MMMM yyyy').format(selectedDate)
                    : DateFormat('yyyy').format(selectedDate),

                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  

  void _showMonthPicker() async {
  if (selectedIndex == 0) {
    // WEEK MODE
    final picked = await showDatePicker(
      context: context,
      initialDate: weekStart,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        weekStart = picked.subtract(
          Duration(days: picked.weekday - 1),
        );
      });
    }
  } else if (selectedIndex == 1) {
    // MONTH MODE
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      setState(() {
        selectedDate = DateTime(picked.year, picked.month);
      });
    }
  } else {
    // YEAR MODE
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      helpText: "Select Year",
    );

    if (picked != null) {
      setState(() {
        selectedDate = DateTime(picked.year);
      });
    }
  }
}

  Widget _buildBudgetAmountCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          const Text(
              "What's your total budget limit?",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 14),
          Container(
            padding:
                const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4),
            decoration: BoxDecoration(
              color:
                  const Color(0xFF141A22),
              borderRadius:
                  BorderRadius.circular(16),
              border: Border.all(
                  color: Colors.white10),
            ),
            child: Row(
              children: [
                const Text("₹",
                    style: TextStyle(
                        color:
                            Colors.orange,
                        fontSize: 18)),
                const SizedBox(
                    width: 10),
                Expanded(
                  child: TextField(
                    controller:
                        amountController,
                    readOnly:
                        isSmartMode, // ✅ DISABLED IN SMART
                    keyboardType:
                        TextInputType.number,
                    style: const TextStyle(
                        color:
                            Colors.white),
                    decoration:
                        const InputDecoration(
                      border:
                          InputBorder.none,
                      hintText:
                          "Enter your total budget limit",
                      hintStyle:
                          TextStyle(
                              color: Colors
                                  .white38),
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

 
  Widget _buildIncludedCategoriesCard() {
    return GestureDetector(
      onTap: () async {
        final result =
            await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) =>
                CategorySelectionScreen(
              categories:
                  categories,
              selected:
                  selectedCategories,
            ),
          ),
        );

        if (result != null) {
          setState(() {
            selectedCategories =
                List<String>.from(
                    result);
          });
        }
      },
      child: Container(
        padding:
            const EdgeInsets.all(
                18),
        decoration:
            _cardDecoration(),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment
                  .start,
          children: [

            const Row(
              mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,
              children: [
                Text(
                    "Included Categories",
                    style:
                        TextStyle(
                            color: Colors
                                .white,
                            fontSize:
                                16,
                            fontWeight:
                                FontWeight
                                    .w600)),
                Icon(
                    Icons
                        .chevron_right,
                    color: Colors
                        .white54)
              ],
            ),

            const SizedBox(
                height: 10),

            if (selectedCategories
                .isEmpty)
              const Text(
                "Select categories to be included in your budget",
                style: TextStyle(
                    color:
                        Colors.white54),
              )
            else
              Column(
                children: [

                  SizedBox(
                    height: 95,
                    child:
                        PageView.builder(
                      controller:
                          _pageController,
                      itemCount:
                          selectedCategories
                              .length,
                      onPageChanged:
                          (index) {
                        setState(() {
                          _currentPage =
                              index;
                        });
                      },
                      itemBuilder:
                          (_, index) {
                        final cat =
                            categories
                                .firstWhere(
                                    (e) =>
                                        e["name"] ==
                                        selectedCategories[
                                            index]);

                        return Column(
                          mainAxisAlignment:
                              MainAxisAlignment
                                  .center,
                          children: [
                            Container(
                              width: 55,
                              height:
                                  55,
                              decoration:
                                  const BoxDecoration(
                                color:
                                    Color(
                                        0xFF141A22),
                                shape: BoxShape
                                    .circle,
                              ),
                              alignment:
                                  Alignment
                                      .center,
                              child:
                                  Text(
                                cat["emoji"]!,
                                style: const TextStyle(
                                    fontSize:
                                        26),
                              ),
                            ),
                            const SizedBox(
                                height:
                                    8),
                            Text(
                              cat["name"]!,
                              style: const TextStyle(
                                  color: Colors
                                      .white70,
                                  fontSize:
                                      12),
                            )
                          ],
                        );
                      },
                    ),
                  ),

                  const SizedBox(
                      height: 8),

                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment
                            .center,
                    children:
                        List.generate(
                      selectedCategories
                          .length,
                      (index) =>
                          Container(
                        margin: const EdgeInsets
                            .symmetric(
                            horizontal:
                                3),
                        width: _currentPage ==
                                index
                            ? 10
                            : 6,
                        height: 6,
                        decoration:
                            BoxDecoration(
                          color: Colors
                              .white,
                          borderRadius:
                              BorderRadius
                                  .circular(
                                      10),
                        ),
                      ),
                    ),
                  )
                ],
              ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: const Color(
          0xFF1A1F26),
      borderRadius:
          BorderRadius.circular(
              22),
    );
  }
}

class CategorySelectionScreen
    extends StatefulWidget {
  final List<
          Map<String,
              String>>
      categories;
  final List<String> selected;

  const CategorySelectionScreen({
    super.key,
    required this
        .categories,
    required this
        .selected,
  });

  @override
  State<
          CategorySelectionScreen>
      createState() =>
          _CategorySelectionScreenState();
}

class _CategorySelectionScreenState
    extends State<
        CategorySelectionScreen> {
  late List<String>
      tempSelected;
  String searchQuery =
      "";

  @override
  void initState() {
    super.initState();
    tempSelected =
        List.from(widget.selected);
  }

  @override
  Widget build(
      BuildContext context) {
    final filtered =
        widget.categories
            .where((cat) => cat[
                    "name"]!
                .toLowerCase()
                .contains(
                    searchQuery
                        .toLowerCase()))
            .toList();

    return Scaffold(
      backgroundColor:
          const Color(
              0xFF0B0F14),
      appBar: AppBar(
        backgroundColor:
            const Color(
                0xFF0B0F14),
        elevation: 0,
        title: const Text(
            "Select Included Categories"),
      ),
      body: Padding(
        padding:
            const EdgeInsets.all(
                20),
        child: Column(
          children: [

            Container(
              padding:
                  const EdgeInsets.symmetric(
                      horizontal:
                          14),
              decoration:
                  BoxDecoration(
                color:
                    const Color(
                        0xFF141A22),
                borderRadius:
                    BorderRadius
                        .circular(
                            14),
              ),
              child: TextField(
                style: const TextStyle(
                    color: Colors
                        .white),
                decoration:
                    const InputDecoration(
                  icon: Icon(
                      Icons.search,
                      color: Colors
                          .white54),
                  hintText:
                      "Search",
                  hintStyle:
                      TextStyle(
                          color: Colors
                              .white38),
                  border:
                      InputBorder
                          .none,
                ),
                onChanged:
                    (value) {
                  setState(() =>
                      searchQuery =
                          value);
                },
              ),
            ),

            const SizedBox(
                height: 20),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment
                      .spaceBetween,
              children: [
                Text(
                  "${tempSelected.length} categories selected",
                  style:
                      const TextStyle(
                          color: Colors
                              .white54),
                ),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      if (tempSelected
                              .length ==
                          widget
                              .categories
                              .length) {
                        tempSelected
                            .clear();
                      } else {
                        tempSelected =
                            widget
                                .categories
                                .map((e) =>
                                    e["name"]!)
                                .toList();
                      }
                    });
                  },
                  child: Row(
                    children: [
                      Icon(
                        tempSelected.length ==
                                widget
                                    .categories
                                    .length
                            ? Icons
                                .check_box
                            : Icons
                                .check_box_outline_blank,
                        color: Colors
                            .white,
                        size: 20,
                      ),
                      const SizedBox(
                          width: 6),
                      const Text(
                        "Select all",
                        style: TextStyle(
                            color: Colors
                                .white),
                      )
                    ],
                  ),
                )
              ],
            ),

            const SizedBox(
                height: 20),

            Expanded(
              child:
                  ListView.builder(
                itemCount:
                    filtered.length,
                itemBuilder:
                    (_, index) {
                  final cat =
                      filtered[index];
                  final isSelected =
                      tempSelected.contains(
                          cat["name"]);

                  return CheckboxListTile(
                    value:
                        isSelected,
                    onChanged:
                        (_) {
                      setState(() {
                        isSelected
                            ? tempSelected.remove(
                                cat["name"])
                            : tempSelected.add(
                                cat["name"]!);
                      });
                    },
                    title: Text(
                        "${cat["emoji"]} ${cat["name"]}",
                        style:
                            const TextStyle(
                                color: Colors
                                    .white)),
                  );
                },
              ),
            ),

            GestureDetector(
              onTap: () {
                Navigator.pop(
                    context,
                    tempSelected);
              },
              
              child: Container(
                width:
                    double.infinity,
                height: 55,
                decoration:
                    BoxDecoration(
                  color: Colors
                      .grey.shade300,
                  borderRadius:
                      BorderRadius
                          .circular(
                              16),
                ),
                alignment:
                    Alignment
                        .center,
                child:
                    const Text(
                  "Done",
                  style:
                      TextStyle(
                          fontWeight:
                              FontWeight
                                  .w600,
                          color: Colors
                              .black),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _BudgetOptionCard
    extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Gradient gradient;

  const _BudgetOptionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.gradient,
  });

  @override
  Widget build(
      BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
              vertical: 22,
              horizontal: 14),
      decoration:
          BoxDecoration(
        gradient: gradient,
        borderRadius:
            BorderRadius.circular(
                22),
      ),
      child: Column(
        children: [
          Icon(icon,
              size: 30,
              color: Colors
                  .white),
          const SizedBox(
              height: 12),
          Text(title,
              style:
                  const TextStyle(
                      color: Colors
                          .white,
                      fontWeight:
                          FontWeight
                              .w600)),
          const SizedBox(
              height: 6),
          Text(description,
              textAlign:
                  TextAlign.center,
              style:
                  const TextStyle(
                      color: Colors
                          .white70,
                      fontSize:
                          12)),
        ],
      ),
    );
  }
}
