import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'expense_model.dart';

part 'expense_repository.g.dart';

class ExpenseRepository {
  final SupabaseClient _supabase;

  ExpenseRepository(this._supabase);

  Future<List<Expense>> getExpenses() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('User not logged in');

    final response = await _supabase
        .from('expenses')
        .select()
        .eq('user_id', userId)
        .order('date', ascending: false);

    return (response as List).map((e) => Expense.fromJson(e)).toList();
  }

  Future<void> addExpense(Expense expense) async {
    final json = expense.toJson();
    json.remove('id'); // Let Supabase generate the ID
    await _supabase.from('expenses').insert(json);
  }

  Future<void> deleteExpense(String id) async {
    await _supabase.from('expenses').delete().eq('id', id);
  }

  Future<void> updateExpense(Expense expense) async {
    if (expense.id == null) throw Exception('Expense ID is required for update');
    await _supabase.from('expenses').update(expense.toJson()).eq('id', expense.id!);
  }
}

@riverpod
ExpenseRepository expenseRepository(ExpenseRepositoryRef ref) {
  return ExpenseRepository(Supabase.instance.client);
}
