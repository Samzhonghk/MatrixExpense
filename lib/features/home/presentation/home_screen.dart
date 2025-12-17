import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:vosk_flutter/vosk_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../expense/data/expense_model.dart';
import '../../expense/presentation/expense_controller.dart';
import '../../subscription/presentation/subscription_controller.dart';
import '../../user/presentation/user_controller.dart';
import '../../../core/utils/gemini_service.dart';
import 'package:matrix_expense/l10n/app_localizations.dart';
import 'package:matrix_expense/core/providers/locale_provider.dart';
import '../../../core/services/receipt_scanner_service.dart';
import '../../settings/presentation/settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;
  bool _isVoiceMode = true;
  
  // Vosk State
  final _vosk = VoskFlutterPlugin.instance();
  Model? _model;
  Recognizer? _recognizer;
  SpeechService? _speechService;
  
  bool _isListening = false;
  bool _isLoading = false;
  bool _isAnalyzing = false;
  Map<String, dynamic>? _analysisData;
  String _text = '';
  final _textInputController = TextEditingController();
  final _scannerService = ReceiptScannerService();

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // _text is used for transcription/status, no need to pre-fill with prompt
  }

  Future<void> _initializeApp() async {
    await _requestPermission();
    if (mounted) {
      await _initSpeech();
    }
  }

  @override
  void dispose() {
    _speechService?.dispose();
    _recognizer?.dispose();
    _model?.dispose();
    _textInputController.dispose();
    _scannerService.dispose();
    super.dispose();
  }

  Future<void> _requestPermission() async {
    var status = await Permission.microphone.status;
    if (!status.isGranted) {
      await Permission.microphone.request();
    }
  }

  double _soundLevel = 0.0;

  Future<void> _initSpeech() async {
    final locale = ref.read(localeNotifierProvider);
    final isChinese = locale.languageCode == 'zh';
    final modelAsset = isChinese 
        ? 'assets/models/vosk-model-small-cn-0.22.zip'
        : 'assets/models/vosk-model-small-en-us-0.15.zip';

    try {
      // Dispose previous instances if any
      _speechService?.dispose();
      _recognizer?.dispose();
      _model?.dispose();

      // Load model from assets (ZIP file)
      final modelPath = await ModelLoader().loadFromAssets(modelAsset);
      _model = await _vosk.createModel(modelPath);
      _recognizer = await _vosk.createRecognizer(model: _model!, sampleRate: 16000);
      _speechService = await _vosk.initSpeechService(_recognizer!);
      
      // Listen to partial results (real-time)
      _speechService!.onPartial().listen((partial) {
        try {
          final data = jsonDecode(partial);
          if (mounted && _isListening) {
            setState(() => _text = data['partial'] ?? '');
          }
        } catch (e) {
          debugPrint('Vosk partial parse error: $e');
        }
      });
      
      // Listen to final results
      _speechService!.onResult().listen((result) {
        try {
          final data = jsonDecode(result);
          if (mounted && _isListening) {
            setState(() => _text = data['text'] ?? '');
          }
        } catch (e) {
          debugPrint('Vosk result parse error: $e');
        }
      });
      
    } catch (e) {
      debugPrint('Vosk init error: $e');
      if (mounted) {
        if (e.toString().contains('SpeechService instance already exist')) {
          // Try to dispose and retry once
          try {
             _speechService?.dispose();
             // Retry logic could be added here, but for now just warn
          } catch (_) {}
          setState(() => _text = AppLocalizations.of(context)?.restartApp ?? 'Please restart app');
        } else {
          setState(() => _text = '${AppLocalizations.of(context)?.initFailed ?? "Init failed"}: $e');
        }
      }
    }
  }



  // Flag to track if user is holding the button
  bool _isHolding = false;

  Future<void> _startListening() async {
    _isHolding = true;
    
    if (_speechService == null) {
      setState(() => _text = '正在初始化模型...');
      await _initSpeech();
    }

    if (_speechService == null) {
      setState(() => _text = '模型加载失败，请检查资源');
      return;
    }

    try {
      if (_isHolding) {
        setState(() {
          _text = '正在录音...';
          _isListening = true;
        });
        await _speechService!.start();
      }
    } catch (e) {
      setState(() {
        _isListening = false;
        _text = '启动失败: $e';
      });
    }
  }

  Future<void> _stopListening() async {
    _isHolding = false;
    setState(() => _isListening = false);
    if (_speechService != null) {
      await _speechService!.stop();
    }

    // Force process if status callback doesn't trigger
    if (_text.isNotEmpty && 
        !_text.startsWith('点击按钮') && 
        !_text.startsWith('正在录音') && 
        !_text.startsWith('Error:') &&
        !_text.startsWith('启动失败') &&
        !_text.startsWith('初始化失败') &&
        !_text.startsWith('模型加载失败')) {
       _processExpense(_text);
    } else {
       // No valid text recognized, reset prompt
       if (mounted) {
         if (_text.startsWith('正在录音') || _text.startsWith('Listening')) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('No voice detected / 未检测到语音')),
            );
         }
         setState(() => _text = '');
       }
    }
  }

  Future<void> _processExpense(String text) async {
    if (_isLoading) return; // Prevent double submission
    setState(() => _isLoading = true);
    try {
      await ref.read(expenseControllerProvider.notifier).addExpenseFromText(text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.success)),
        );
        setState(() {
          _text = '';
          _textInputController.clear();
          _selectedIndex = 1; // Jump to Bill Details
        });
      }
    } catch (e) {
      if (mounted) {
        if (e.toString().contains('FREE_LIMIT_REACHED')) {
          _showUpgradeDialog();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('记账失败: $e')),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showUpgradeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF12122A),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.purple.withOpacity(0.5)),
        ),
        title: Text(
          AppLocalizations.of(context)!.limitReachedTitle,
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          AppLocalizations.of(context)!.limitReachedMessage,
          style: TextStyle(color: Colors.grey[300]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel, style: const TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(subscriptionControllerProvider.notifier).upgradeToPro();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.cyan,
              foregroundColor: Colors.black,
            ),
            child: Text(AppLocalizations.of(context)!.upgrade),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen for locale changes to reload model
    ref.listen(localeNotifierProvider, (previous, next) {
      if (previous?.languageCode != next.languageCode) {
        _initSpeech();
      }
    });

    final user = ref.watch(authRepositoryProvider).currentUser;
    final userProfile = ref.watch(userControllerProvider).valueOrNull;
    final expensesValue = ref.watch(expenseControllerProvider);
    final subscriptionState = ref.watch(subscriptionControllerProvider);
    final isPro = subscriptionState.value ?? false;

    // Calculate Stats
    double monthlyExpense = 0;
    int billCount = 0;
    
    if (expensesValue.hasValue) {
      final now = DateTime.now();
      final expenses = expensesValue.value!;
      final thisMonthExpenses = expenses.where((e) => 
        e.date.year == now.year && e.date.month == now.month
      );
      monthlyExpense = thisMonthExpenses.fold(0, (sum, e) => sum + e.amount);
      billCount = thisMonthExpenses.length;
    }

    return Scaffold(
      backgroundColor: const Color(0xFF050511),
      body: SafeArea(
        child: _selectedIndex == 1
            ? _buildExpenseList(expensesValue.value ?? [])
            : _selectedIndex == 2
                ? _buildStatsView(expensesValue.value ?? [])
                : _selectedIndex == 3
                    ? const SettingsScreen()
                    : Column(
                        children: [
                          // 1. Header
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      height: 2, width: 30,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(colors: [Colors.transparent, Colors.cyan]),
                                        borderRadius: BorderRadius.circular(1),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      child: Text(
                                        AppLocalizations.of(context)!.appTitle,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          shadows: [Shadow(color: Colors.purple, blurRadius: 10)],
                                        ),
                                      ),
                                    ),
                                    Container(
                                      height: 2, width: 30,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(colors: [Colors.purple, Colors.transparent]),
                                        borderRadius: BorderRadius.circular(1),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  AppLocalizations.of(context)!.subtitle,
                                  style: TextStyle(
                                    color: Colors.grey[400],
                                    fontSize: 12,
                                    letterSpacing: 2,
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.only(top: 8),
                                  height: 1, width: 60,
                                  color: Colors.grey[800],
                                ),
                              ],
                            ),
                          ),

            // 2. User Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF12122A),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.cyan.withOpacity(0.3)),
                boxShadow: [
                  BoxShadow(color: Colors.cyan.withOpacity(0.1), blurRadius: 10),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppLocalizations.of(context)!.welcomeBack, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(
                          userProfile?.username ?? user?.email?.split('@')[0] ?? 'Guest',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isPro ? Colors.amber.withOpacity(0.2) : Colors.purple.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            isPro ? AppLocalizations.of(context)!.premiumMember : AppLocalizations.of(context)!.freeVersion,
                            style: TextStyle(color: isPro ? Colors.amber : Colors.purpleAccent, fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.cyan.withOpacity(0.2),
                    child: Text(
                      (user?.email?[0] ?? 'G').toUpperCase(),
                      style: const TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          backgroundColor: const Color(0xFF12122A),
                          title: Text(AppLocalizations.of(context)!.logoutTitle, style: const TextStyle(color: Colors.white)),
                          content: Text(AppLocalizations.of(context)!.logoutMessage, style: const TextStyle(color: Colors.grey)),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text(AppLocalizations.of(context)!.cancel),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context);
                                ref.read(authControllerProvider.notifier).signOut();
                              },
                              child: Text(AppLocalizations.of(context)!.confirmLogout, style: const TextStyle(color: Colors.redAccent)),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.logout, color: Colors.grey),
                    tooltip: AppLocalizations.of(context)!.logoutTitle,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 3. Stats Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.credit_card,
                      label: AppLocalizations.of(context)!.monthlyExpense,
                      value: '¥${monthlyExpense.toStringAsFixed(2)}',
                      color: Colors.cyan,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      icon: Icons.receipt_long,
                      label: AppLocalizations.of(context)!.billCount,
                      value: '$billCount',
                      color: Colors.purpleAccent,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // 4. Input Toggle
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isVoiceMode = true),
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: _isVoiceMode
                              ? const LinearGradient(colors: [Colors.cyan, Colors.purpleAccent])
                              : null,
                          color: _isVoiceMode ? null : const Color(0xFF12122A),
                          borderRadius: const BorderRadius.horizontal(left: Radius.circular(8)),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.mic, size: 16, color: _isVoiceMode ? Colors.white : Colors.grey),
                            const SizedBox(width: 8),
                            Text(
                              AppLocalizations.of(context)!.voiceInput,
                              style: TextStyle(
                                color: _isVoiceMode ? Colors.white : Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isVoiceMode = false),
                      child: Container(
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: !_isVoiceMode
                              ? const LinearGradient(colors: [Colors.cyan, Colors.purpleAccent])
                              : null,
                          color: !_isVoiceMode ? null : const Color(0xFF12122A),
                          borderRadius: const BorderRadius.horizontal(right: Radius.circular(8)),
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.keyboard, size: 16, color: !_isVoiceMode ? Colors.white : Colors.grey),
                            const SizedBox(width: 8),
                            Text(
                              AppLocalizations.of(context)!.textInput,
                              style: TextStyle(
                                color: !_isVoiceMode ? Colors.white : Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 5. Main Input Area
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF12122A),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.purpleAccent.withOpacity(0.2)),
                ),
                child: _isVoiceMode ? _buildVoiceInput() : _buildTextInput(),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: _selectedIndex == 0 ? FloatingActionButton(
        onPressed: () async {
          final text = await _scannerService.scanReceipt();
          if (text != null) {
            final data = await _scannerService.parseReceipt(text);
            String formattedText = "";
            if (data['merchant'] != null) formattedText += "${data['merchant']} ";
            if (data['amount'] != null) formattedText += "${data['amount']} ";
            final finalText = formattedText.trim().isNotEmpty ? formattedText : text;
            
            if (context.mounted) {
              context.push('/add-expense', extra: finalText);
            }
          }
        },
        backgroundColor: Colors.cyan,
        child: const Icon(Icons.camera_alt, color: Colors.white),
      ) : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF050511),
        selectedItemColor: Colors.cyan,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() => _selectedIndex = index);
        },
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home), label: AppLocalizations.of(context)!.navHome),
          BottomNavigationBarItem(icon: const Icon(Icons.list), label: AppLocalizations.of(context)!.navBills),
          BottomNavigationBarItem(icon: const Icon(Icons.bar_chart), label: AppLocalizations.of(context)!.navStats),
          BottomNavigationBarItem(icon: const Icon(Icons.settings), label: AppLocalizations.of(context)!.navSettings),
        ],
      ),
    );
  }

  Future<void> _runAnalysis(List<Expense> expenses) async {
    if (expenses.isEmpty) return;
    setState(() => _isAnalyzing = true);
    try {
      final data = await ref.read(geminiServiceProvider).analyzeFinances(
        expenses.map((e) => e.toJson()).toList()
      );
      if (mounted) {
        setState(() => _analysisData = data);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('分析失败: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isAnalyzing = false);
      }
    }
  }

  Widget _buildStatsView(List<Expense> expenses) {
    if (expenses.isEmpty) {
      return Center(child: Text(AppLocalizations.of(context)!.noDataAnalysis, style: const TextStyle(color: Colors.grey)));
    }
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.aiAnalysisTitle,
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
              IconButton(
                onPressed: _isAnalyzing ? null : () => _runAnalysis(expenses),
                icon: _isAnalyzing 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.cyan))
                  : const Icon(Icons.refresh, color: Colors.cyan),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          if (_analysisData == null)
            Center(
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  Icon(Icons.analytics, size: 64, color: Colors.grey[800]),
                  const SizedBox(height: 16),
                  Text(AppLocalizations.of(context)!.clickToRefresh, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            )
          else ...[
            // Score
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 150, height: 150,
                    child: CircularProgressIndicator(
                      value: (_analysisData!['score'] as int) / 100,
                      strokeWidth: 12,
                      backgroundColor: Colors.grey[900],
                      valueColor: const AlwaysStoppedAnimation(Colors.purpleAccent),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${_analysisData!['score']}',
                        style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold),
                      ),
                      Text(AppLocalizations.of(context)!.healthScore, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            // Trend
            _buildAnalysisCard(AppLocalizations.of(context)!.spendingTrends, _analysisData!['trend'], Icons.trending_up, Colors.cyan),
            const SizedBox(height: 16),
            
            // Advice
            _buildAnalysisCard(AppLocalizations.of(context)!.financialAdvice, _analysisData!['advice'], Icons.lightbulb, Colors.amber),
            const SizedBox(height: 16),
            
            // Guidance
            _buildAnalysisCard(AppLocalizations.of(context)!.wealthGuidance, _analysisData!['guidance'], Icons.monetization_on, Colors.greenAccent),
          ],
        ],
      ),
    );
  }

  Widget _buildAnalysisCard(String title, String content, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF12122A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          Text(content, style: const TextStyle(color: Colors.white70, height: 1.5)),
        ],
      ),
    );
  }





  Future<void> _showEditExpenseDialog(Expense expense) async {
    final descriptionController = TextEditingController(text: expense.description);
    final amountController = TextEditingController(text: expense.amount.toString());
    final categoryController = TextEditingController(text: expense.category);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF12122A),
        title: const Text('Edit Expense', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descriptionController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Description',
                labelStyle: TextStyle(color: Colors.grey),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
              ),
            ),
            TextField(
              controller: amountController,
              style: const TextStyle(color: Colors.white),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount',
                labelStyle: TextStyle(color: Colors.grey),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
              ),
            ),
            TextField(
              controller: categoryController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Category',
                labelStyle: TextStyle(color: Colors.grey),
                enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final newAmount = double.tryParse(amountController.text) ?? expense.amount;
              final updatedExpense = Expense(
                id: expense.id,
                userId: expense.userId,
                amount: newAmount,
                category: categoryController.text,
                description: descriptionController.text,
                date: expense.date,
                createdAt: expense.createdAt,
              );
              ref.read(expenseControllerProvider.notifier).updateExpense(updatedExpense);
              Navigator.pop(context);
            },
            child: const Text('Save', style: TextStyle(color: Colors.cyan)),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseList(List<Expense> expenses) {
    if (expenses.isEmpty) {
      return Center(
        child: Text(
          AppLocalizations.of(context)!.noBills,
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: expenses.length,
      itemBuilder: (context, index) {
        final expense = expenses[index];
        return Dismissible(
          key: Key(expense.id ?? expense.hashCode.toString()),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          confirmDismiss: (direction) async {
            return await showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  backgroundColor: const Color(0xFF12122A),
                  title: const Text("Confirm Delete", style: TextStyle(color: Colors.white)),
                  content: const Text("Are you sure you want to delete this expense?", style: TextStyle(color: Colors.white70)),
                  actions: <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text("Delete", style: TextStyle(color: Colors.red)),
                    ),
                  ],
                );
              },
            );
          },
          onDismissed: (direction) {
            if (expense.id != null) {
              ref.read(expenseControllerProvider.notifier).deleteExpense(expense.id!);
            }
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF12122A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.purpleAccent.withOpacity(0.1)),
            ),
            child: ListTile(
              onTap: () => _showEditExpenseDialog(expense),
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.receipt, color: Colors.purpleAccent),
              ),
              title: Text(
                expense.description,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.cyan.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.cyan.withOpacity(0.3), width: 0.5),
                      ),
                      child: Text(
                        expense.category,
                        style: const TextStyle(color: Colors.cyan, fontSize: 10),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('MM-dd HH:mm').format(expense.date),
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),
              trailing: Text(
                '-¥${expense.amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.cyan,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF12122A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(color: color.withOpacity(0.1), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(color: Colors.white, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              shadows: [Shadow(color: color, blurRadius: 8)],
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 2,
            width: 40,
            color: color,
          ),
        ],
      ),
    );
  }

  Widget _buildVoiceInput() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          AppLocalizations.of(context)!.pressToStartVoice,
          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 40),
        GestureDetector(
          onTapDown: (_) => _startListening(),
          onTapUp: (_) => _stopListening(),
          onTapCancel: () => _stopListening(),
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.cyan, Colors.purpleAccent],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.purpleAccent.withOpacity(0.5),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(
              _isListening ? Icons.mic : Icons.mic_none,
              size: 50,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 40),
        Text(
          _text,
          style: const TextStyle(color: Colors.white70),
          textAlign: TextAlign.center,
        ),
        if (_isListening)
          Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Column(
              children: [
                LinearProgressIndicator(
                  backgroundColor: Colors.grey[800],
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.cyan),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildTextInput() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            AppLocalizations.of(context)!.enterTransactionData,
            style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _textInputController,
            style: const TextStyle(color: Colors.white),
            maxLines: 3,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.describeTransaction.split('\n').last.replaceAll('"', ''),
              hintStyle: TextStyle(color: Colors.grey[600]),
              filled: true,
              fillColor: const Color(0xFF050511),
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
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading
                  ? null
                  : () {
                      if (_textInputController.text.trim().isNotEmpty) {
                        _processExpense(_textInputController.text.trim());
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Ink(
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
                child: Container(
                  alignment: Alignment.center,
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          '发送记账',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}



