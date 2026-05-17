import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../db/app_database.dart';
import '../../models/transaction_model.dart';
import '../../providers/dashboard_provider.dart';
import '../../utils/expense_category.dart';

import '../../services/voice_intelligence_engine.dart';
import '../../widgets/mic_overlay.dart';
import '../../widgets/voice_failure_dialog.dart';

import 'scan_bill_screen.dart';
import '../chat/chat_expense_screen.dart';
import '../../controllers/chat_expense_controller.dart';


class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {

  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _paidToController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  DateTime selectedDateTime = DateTime.now();
  String? selectedPaymentMethod;
  ExpenseCategory? selectedCategory;

  bool isVoiceMode = false;
  bool isChatMode = false;

  // 🔥 VOICE ENGINE
  final SpeechToText _speech = SpeechToText();
  bool isListening = false;
  double soundLevel = 0;

 
  bool get isFormValid {

  final chatExpense =
      ChatExpenseController.instance.active;

  if (chatExpense.isComplete) return true;

  return _amountController.text.isNotEmpty &&
      double.tryParse(_amountController.text) != null &&
      selectedCategory != null;
}

  @override
  void dispose() {
    _speech.stop();
    _amountController.dispose();
    _paidToController.dispose();
    _notesController.dispose();
    super.dispose();
  }
  void bindChatExpenseToForm() {

  final expense =
      ChatExpenseController.instance.active;

  if (expense.amount != null) {
    _amountController.text =
        expense.amount!.toString();
  }

  if (expense.purpose != null) {
    _paidToController.text =
        expense.purpose!;
  }

  if (expense.category != null) {
    selectedCategory = expense.category;
  }

  if (expense.date != null) {
    selectedDateTime = expense.date!;
  }

  if (expense.paidVia != null) {
    selectedPaymentMethod = expense.paidVia;
  }

  setState(() {});
}

  /// ============================================================
  /// 🔥 START VOICE FLOW
  /// ============================================================

  Future<void> _startVoice() async {

    final permission =
        await Permission.microphone.request();

    if (!permission.isGranted) return;

    bool available = await _speech.initialize();

    if (!available) return;

    setState(() {
      isListening = true;
    });

    _speech.listen(
      localeId: "en_IN",
      onResult: (result) async {

        if (result.finalResult) {

          await _speech.stop();

          setState(() {
            isListening = false;
          });

          final voiceResult =
              VoiceIntelligenceEngine
                  .analyse(result.recognizedWords);

          if (voiceResult.isCompletelyUnclear) {

            await VoiceFailureDialog.show(
              context,
              _startVoice,
            );

            return;
          }

          setState(() {

            _amountController.text =
                voiceResult.amount?.toString() ?? "";

            selectedDateTime =
                voiceResult.date ?? DateTime.now();

            selectedCategory =
                voiceResult.category;

            if (voiceResult.merchant != null) {
              _paidToController.text =
                  voiceResult.merchant!;
            }

            selectedPaymentMethod =
                voiceResult.paidVia;
          });
        }
      },
      onSoundLevelChange: (level) {
        setState(() {
          soundLevel = level;
        });
      },
    );
  }

  /// ============================================================
  /// DATE PICKER
  /// ============================================================

  void _selectDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDateTime,
      firstDate: DateTime(2022),
      lastDate: DateTime(2035),
    );

    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(selectedDateTime),
    );

    if (time == null) return;

    setState(() {
      selectedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  /// ============================================================
  /// UI
  /// ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0F14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B0F14),
        elevation: 0,
        title: const Text("+ Add Expense"),
      ),
      body: SafeArea(
        child: Stack(
          children: [

            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 140),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  _buildScanCard(),
                  const SizedBox(height: 18),
                  _buildModeToggle(),
                  const SizedBox(height: 24),
                  _buildExpenseCard(),
                ],
              ),
            ),

            _buildSaveButton(),

            // 🔥 MIC OVERLAY
            if (isListening)
              MicOverlay(soundLevel: soundLevel),
          ],
        ),
      ),
    );
  }

  /// ============================================================
  /// SCAN BILL CARD
  /// ============================================================
  Widget _buildScanCard() {
  return Center(
    child: GestureDetector(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ScanBillScreen(),
          ),
        );

        if (result == null) return;

        if (result["isBlurry"] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Image unclear. Please retake."),
            ),
          );
          return;
        }

        setState(() {
          if (result["amount"] != null &&
              result["amountConfidence"] >= 0.8) {
            _amountController.text =
                result["amount"].toString();
          }

          if (result["merchant"] != null &&
              result["merchantConfidence"] >= 0.7) {
            _paidToController.text =
                result["merchant"];
          }

          if (result["category"] != null &&
              result["categoryConfidence"] >= 0.7) {
            selectedCategory = result["category"];
          }
        });
      },
      child: Container(
        width: 200,
        height: 200,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF7F00FF),
              Color(0xFF3F5EFB),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.blueAccent.withOpacity(0.25),
              blurRadius: 25,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.receipt_long_rounded,
                size: 52, color: Colors.white),
            SizedBox(height: 18),
            Text(
              "Scan Bills",
              style: TextStyle(
                  fontSize: 18,
                  color: Colors.white,
                  fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 6),
            Text(
              "Camera or Gallery",
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 13, color: Colors.white70),
            ),
          ],
        ),
      ),
    ),
  );
}
  
  /// ============================================================
/// VOICE / CHAT TOGGLE
/// ============================================================
Widget _buildModeToggle() {
  return Row(
    children: [

      /// 🎤 VOICE
      _modeButton("🎤 Voice", isVoiceMode, () {
        HapticFeedback.lightImpact();

        setState(() {
          isVoiceMode = true;
          isChatMode = false;
        });

        _startVoice();
      }),

      const SizedBox(width: 12),

      /// 💬 CHAT
      _modeButton("💬 Chat", isChatMode, () async {

        HapticFeedback.lightImpact();

        setState(() {
          isChatMode = true;
          isVoiceMode = false;
        });

        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const ChatExpenseScreen(),
          ),
        );

        if (result == true) {
          bindChatExpenseToForm();
        }

      }),
    ],
  );
}
 
Widget _modeButton(
  String text,
  bool active,
  VoidCallback onTap,
) {
  return Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: active
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF00C9FF),
                    Color(0xFF005BEA),
                  ],
                )
              : const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1F2733),
                    Color(0xFF141A22),
                  ],
                ),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.blueAccent.withOpacity(0.25),
                    blurRadius: 18,
                    spreadRadius: 1,
                  )
                ]
              : [],
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: TextStyle(
            color: active ? Colors.white : Colors.white70,
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
    ),
  );
}

  /// ============================================================
  /// EXPENSE CARD
  /// ============================================================

  Widget _buildExpenseCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1F26),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Text("Amount",
              style: TextStyle(color: Colors.white54)),
          const SizedBox(height: 8),
          TextField(
            controller: _amountController,
            autofocus: true,
            keyboardType: TextInputType.number,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
            decoration: const InputDecoration(
              prefixText: "₹ ",
              prefixStyle:
                  TextStyle(color: Colors.orange, fontSize: 28),
              border: InputBorder.none,
            ),
            onChanged: (_) => setState(() {}),
          ),

          const Divider(color: Colors.white10),

          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today,
                color: Colors.white70),
            title: Text(
              DateFormat("dd MMM yyyy • hh:mm a")
                  .format(selectedDateTime),
              style: const TextStyle(color: Colors.white),
            ),
            onTap: _selectDateTime,
          ),

          const Divider(color: Colors.white10),

          _textField("Paid To", _paidToController),

          const Divider(color: Colors.white10),

          _buildPaymentDropdown(),

          const Divider(color: Colors.white10),

          _buildCategoryDropdown(),

          const Divider(color: Colors.white10),

          _textField("Notes (Optional)", _notesController),
        ],
      ),
    );
  }

  Widget _textField(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        border: InputBorder.none,
      ),
    );
  }

  Widget _buildPaymentDropdown() {
    return DropdownButtonFormField<String>(
      value: selectedPaymentMethod,
      dropdownColor: const Color(0xFF1A1F26),
      style: const TextStyle(color: Colors.white),
      decoration: const InputDecoration(
        labelText: "Paid Via",
        labelStyle: TextStyle(color: Colors.white54),
        border: InputBorder.none,
      ),
      items: ["Cash", "UPI", "Bank/Card"]
          .map((e) => DropdownMenuItem(
                value: e,
                child: Text(e),
              ))
          .toList(),
      onChanged: (val) {
        setState(() => selectedPaymentMethod = val);
      },
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<ExpenseCategory>(
      value: selectedCategory,
      dropdownColor: const Color(0xFF1A1F26),
      style: const TextStyle(color: Colors.white),
      decoration: const InputDecoration(
        labelText: "Category",
        labelStyle: TextStyle(color: Colors.white54),
        border: InputBorder.none,
      ),
      items: ExpenseCategory.values
          .map((e) => DropdownMenuItem(
                value: e,
                child: Text(e.name),
              ))
          .toList(),
      onChanged: (val) {
        setState(() => selectedCategory = val);
      },
    );
  }

  /// ============================================================
  /// SAVE BUTTON
  /// ============================================================

  Widget _buildSaveButton() {
    return Positioned(
      bottom: 20,
      left: 20,
      right: 20,
      child: GestureDetector(
        onTap: isFormValid
            ? () async {

                final amount =
                    double.parse(_amountController.text);

                if (amount <= 0) return;

                final txn = TransactionModel(
                  amount: amount,
                  type: TransactionType.debit,
                  date: selectedDateTime,
                  category: selectedCategory,
                  incomeCategory: null,
                  merchant: _paidToController.text.isEmpty
                      ? null
                      : _paidToController.text,
                  notes: _notesController.text.isEmpty
                      ? null
                      : _notesController.text,
                  paidVia: selectedPaymentMethod ?? "Cash",
                );

                await AppDatabase.instance.insertTransaction(txn);

                await context
                    .read<DashboardProvider>()
                    .refreshAfterInsert();
                ChatExpenseController.instance.reset();


                HapticFeedback.mediumImpact();

                Navigator.pop(context);
              }
            : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 55,
          decoration: BoxDecoration(
            gradient: isFormValid
                ? const LinearGradient(
                    colors: [Color(0xFFFF416C), Color(0xFFFF4B2B)],
                  )
                : null,
            color:
                isFormValid ? null : Colors.grey.shade800,
            borderRadius: BorderRadius.circular(18),
          ),
          alignment: Alignment.center,
          child: Text(
            "Save Expense",
            style: TextStyle(
              color:
                  isFormValid ? Colors.white : Colors.white38,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}  
 