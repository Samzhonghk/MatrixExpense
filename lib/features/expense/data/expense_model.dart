import 'package:json_annotation/json_annotation.dart';

part 'expense_model.g.dart';

@JsonSerializable()
class Expense {
  final String? id;
  @JsonKey(name: 'user_id')
  final String userId;
  final double amount;
  final String category;
  final String description;
  final DateTime date;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  Expense({
    this.id,
    required this.userId,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
    this.createdAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) => _$ExpenseFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseToJson(this);
}
