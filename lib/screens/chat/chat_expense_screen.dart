import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../controllers/chat_expense_controller.dart';

import '../../services/chat_intelligence_engine.dart';
import '../../providers/dashboard_provider.dart';
import '../../db/app_database.dart';
import '../../models/transaction_model.dart';
import '../../utils/expense_category.dart';

class ChatExpenseScreen extends StatefulWidget {
  const ChatExpenseScreen({super.key});

  @override
  State<ChatExpenseScreen> createState() =>
      _ChatExpenseScreenState();
}

class _ChatExpenseScreenState
    extends State<ChatExpenseScreen> {

  final TextEditingController _controller =
      TextEditingController();

  final List<_ChatMessage> messages = [];

  ChatExpenseResult? currentResult;

  @override
  void initState() {
    super.initState();

    messages.add(
      _ChatMessage(
        text:
            "👋 Hi!\nTell me your expense like:\n• Lunch 80\n• Bus 25\n• Recharge 239\n\nOr type naturally 😄",
        isUser: false,
      ),
    );
  }

  void _sendMessage() {

    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add(
        _ChatMessage(text: text, isUser: true),
      );
      _controller.clear();
    });

    final result =
        ChatIntelligenceEngine.analyse(text);

    currentResult = result;

    Future.delayed(
      const Duration(milliseconds: 400),
      () => _handleResult(result),
    );
  }

  void _handleResult(ChatExpenseResult result) {

    if (result.isIncome) {
      _bot("This is not an expense. Should I add it as income?");
      return;
    }

    if (result.isMultiExpense) {
      _handleMulti(result.multiExpenses!);
      return; 
    }

    if (result.needsFollowUp) {
      _bot(result.followUpQuestion ?? "I need a bit more clarity on this. 🤔");
      return;
    }

    _showConfirmation(result);
  }

  void _handleMulti(List<ChatExpenseResult> list) {

    String summary = "Multiple expenses found 👇\n";

    for (int i = 0; i < list.length; i++) {
      final r = list[i];
      summary +=
          "${i + 1}. ₹${r.amount} – ${r.purpose}\n";
    }

    _bot(summary + "\nShall I save this?");
  }

  void _showConfirmation(ChatExpenseResult r) {

    final date =
        DateFormat("dd MMM yyyy").format(r.date!);

    _bot(
      "Got it 😄\n\n"
      "Amount: ₹${r.amount}\n"
      "Category: ${r.category?.name}\n"
      "Date: $date\n"
      "Paid via: ${r.paidVia ?? "Cash"}\n\n"
      "Shall I save this?",
      showActions: true,
    );
  }

  void _bot(String text,
      {bool showActions = false}) {
    setState(() {
      messages.add(
        _ChatMessage(
          text: text,
          isUser: false,
          showActions: showActions,
        ),
      );
    });
  }

  Future<void> _saveExpense() async {

    final r = currentResult!;
    final txn = TransactionModel(
      amount: r.amount!,
      type: TransactionType.debit,
      date: r.date!,
      category: r.category,
      incomeCategory: null,
      merchant: r.purpose,
      notes: null,
      paidVia: r.paidVia ?? "Cash",
    );

    await AppDatabase.instance
        .insertTransaction(txn);

    await context
        .read<DashboardProvider>()
        .refreshAfterInsert();

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFF0B0F14),
      appBar: AppBar(
        title: const Text("Smart Chat"),
      ),
      body: Column(
        children: [

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (_, i) {
                final msg = messages[i];
                return _bubble(msg);
              },
            ),
          ),

          _inputBar(),
        ],
      ),
    );
  }

  Widget _bubble(_ChatMessage msg) {

    final align =
        msg.isUser ? CrossAxisAlignment.end
                   : CrossAxisAlignment.start;

    final color =
        msg.isUser
            ? const Color(0xFF0072FF)
            : const Color(0xFF1A1F26);

    return Column(
      crossAxisAlignment: align,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.all(14),
          constraints:
              const BoxConstraints(maxWidth: 280),
          decoration: BoxDecoration(
            color: color,
            borderRadius:
                BorderRadius.circular(18),
          ),
          child: Text(
            msg.text,
            style:
                const TextStyle(color: Colors.white),
          ),
        ),

        if (msg.showActions)
          Row(
            mainAxisAlignment:
                MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {
                 if(ChatExpenseController.instance.active.isComplete){
                  Navigator.pop(context,true);
                 }
                },
                child: const Text("Save"),
              ),
              TextButton(
                onPressed: () {
                  _bot("Okay. What would you like to edit? ");
                },
                child: const Text("Edit"),
              ),
            ],
          ),
      ],
    );
  }

  Widget _inputBar() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: const Color(0xFF12161C),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              style: const TextStyle(
                  color: Colors.white),
              decoration:
                  const InputDecoration(
                hintText: "Type your expense...",
                hintStyle:
                    TextStyle(color: Colors.white54),
                border: InputBorder.none,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.send,
                color: Colors.blue),
            onPressed: _sendMessage,
          )
        ],
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isUser;
  final bool showActions;

  _ChatMessage({
    required this.text,
    required this.isUser,
    this.showActions = false,
  });
}
