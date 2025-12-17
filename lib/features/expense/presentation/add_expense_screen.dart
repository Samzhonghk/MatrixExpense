import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:matrix_expense/l10n/app_localizations.dart';
import '../../../core/utils/voice_service.dart';
import '../../../core/services/receipt_scanner_service.dart';
import 'expense_controller.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  final String? initialText;
  const AddExpenseScreen({super.key, this.initialText});

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  late final TextEditingController _controller;
  final _scannerService = ReceiptScannerService();
  bool _isListening = false;
  bool _isScanning = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    _scannerService.dispose();
    super.dispose();
  }

  void _submit() {
    if (_controller.text.isEmpty) return;
    ref.read(expenseControllerProvider.notifier).addExpenseFromText(_controller.text);
  }

  Future<void> _scanReceipt() async {
    setState(() => _isScanning = true);
    try {
      final text = await _scannerService.scanReceipt();
      if (text != null) {
        final data = await _scannerService.parseReceipt(text);
        // Format: "Lunch at McDonald's for 15.50"
        String formattedText = "";
        if (data['merchant'] != null) formattedText += "${data['merchant']} ";
        if (data['amount'] != null) formattedText += "${data['amount']} ";
        
        // Append raw text for context if needed, or just set the controller
        setState(() {
          _controller.text = formattedText.trim().isNotEmpty 
              ? formattedText 
              : text; // Fallback to raw text if parsing fails
        });
      }
    } finally {
      setState(() => _isScanning = false);
    }
  }

  Future<void> _toggleListening() async {
    final voiceService = ref.read(voiceServiceProvider);
    
    if (_isListening) {
      await voiceService.stopListening();
      setState(() => _isListening = false);
    } else {
      setState(() => _isListening = true);
      await voiceService.startListening(
        onResult: (text) {
          setState(() {
            _controller.text = text;
          });
        },
      );
      // Note: SpeechToText might stop automatically, but we'll handle manual stop for now
      // or listen to status changes if we want to be more precise.
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(expenseControllerProvider);
    final l10n = AppLocalizations.of(context)!;

    ref.listen(expenseControllerProvider, (previous, next) {
      if (next is AsyncError) {
        final error = next.error.toString();
        if (error.contains('FREE_LIMIT_REACHED')) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(l10n.limitReachedTitle),
              content: Text(l10n.limitReachedMessage),
              actions: [
                TextButton(
                  onPressed: () => context.pop(),
                  child: Text(l10n.cancel),
                ),
                ElevatedButton(
                  onPressed: () {
                    context.pop(); // Close dialog
                    context.push('/subscription');
                  },
                  child: Text(l10n.upgrade),
                ),
              ],
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.systemError(error))),
          );
        }
      } else if (next is AsyncData && !next.isLoading && previous is AsyncLoading) {
        // Success!
        context.pop();
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFF050511),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(l10n.uploadData, style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.describeTransaction,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  onPressed: _isScanning ? null : _scanReceipt,
                  icon: _isScanning 
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.cyan))
                      : const Icon(Icons.camera_alt, color: Colors.cyan),
                  tooltip: 'Scan Receipt',
                ),
              ],
            ),
            TextField(
              controller: _controller,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: l10n.enterTransactionData,
                hintStyle: TextStyle(color: Colors.grey[600]),
                filled: true,
                fillColor: const Color(0xFF12122A),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[800]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.purpleAccent),
                ),
                suffixIcon: IconButton(
                  icon: Icon(
                    _isListening ? Icons.mic : Icons.mic_none,
                    color: _isListening ? Colors.cyan : Colors.grey,
                  ),
                  onPressed: _toggleListening,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              height: 50,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.cyan, Colors.purpleAccent],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.purpleAccent.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton.icon(
                onPressed: state.isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                icon: state.isLoading 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.send, color: Colors.white),
                label: Text(
                  state.isLoading ? l10n.processing : l10n.uploadToMainframe,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
