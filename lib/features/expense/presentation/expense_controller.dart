import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../auth/data/auth_repository.dart';
import '../../expense/data/expense_model.dart';
import '../../expense/data/expense_repository.dart';
import '../../../core/utils/gemini_service.dart';
import '../../subscription/presentation/subscription_controller.dart';

part 'expense_controller.g.dart';

@riverpod
class ExpenseController extends _$ExpenseController {
  @override
  FutureOr<List<Expense>> build() {
    return ref.read(expenseRepositoryProvider).getExpenses();
  }

  Future<void> addExpenseFromText(String text) async {
    // Check subscription limits
    final isPro = await ref.read(subscriptionControllerProvider.future);
    final currentExpenses = await future;
    
    // Free users limited to 30 expenses
    if (!isPro && currentExpenses.length >= 30) {
      throw Exception('FREE_LIMIT_REACHED');
    }

    // 1. Parse text with Gemini
    final dataList = await ref.read(geminiServiceProvider).parseExpense(text);
    
    // 2. Create and Save Expense objects
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) throw Exception('User not authenticated');

    for (final data in dataList) {
      final expense = Expense(
        userId: user.id,
        amount: (data['amount'] as num).toDouble(),
        category: data['category'] as String,
        description: data['description'] as String,
        date: DateTime.parse(data['date'] as String),
      );

      // 3. Save to Supabase
      await ref.read(expenseRepositoryProvider).addExpense(expense);
    }
    
    // 4. Refresh list
    ref.invalidateSelf();
    await future;
  }

  Future<void> deleteExpense(String id) async {
    state = const AsyncLoading();
    try {
      await ref.read(expenseRepositoryProvider).deleteExpense(id);
      ref.invalidateSelf();
      await future;
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> updateExpense(Expense expense) async {
    state = const AsyncLoading();
    try {
      await ref.read(expenseRepositoryProvider).updateExpense(expense);
      ref.invalidateSelf();
      await future;
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
