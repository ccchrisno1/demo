import 'package:flutter/foundation.dart';

import '../../../../core/money/money.dart';

/// 收支方向。
enum TransactionType {
  expense(label: '支出'),
  income(label: '收入');

  const TransactionType({required this.label});

  final String label;

  bool get isIncome => this == TransactionType.income;
}

/// 一笔账单。
///
/// [money] 恒为正数，收/支方向由 [type] 决定；带符号的金额用 [signedMoney]。
@immutable
class Transaction {
  const Transaction({
    required this.id,
    required this.money,
    required this.category,
    required this.type,
    required this.date,
    this.note = '',
  });

  final String id;
  final Money money;
  final String category;
  final TransactionType type;
  final DateTime date;
  final String note;

  bool get isIncome => type.isIncome;

  Money get signedMoney => isIncome ? money : -money;

  Transaction copyWith({
    Money? money,
    String? category,
    TransactionType? type,
    DateTime? date,
    String? note,
  }) {
    return Transaction(
      id: id,
      money: money ?? this.money,
      category: category ?? this.category,
      type: type ?? this.type,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'amountCents': money.cents,
        'category': category,
        'type': type.name,
        'date': date.toIso8601String(),
        'note': note,
      };

  static Transaction fromJson(Map<String, Object?> json) {
    final rawType = json['type'];
    var type = TransactionType.expense;
    for (final candidate in TransactionType.values) {
      if (candidate.name == rawType) {
        type = candidate;
        break;
      }
    }
    return Transaction(
      id: json['id']! as String,
      money: Money.fromCents((json['amountCents']! as num).toInt()),
      category: json['category']! as String,
      type: type,
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
      note: json['note'] as String? ?? '',
    );
  }
}
