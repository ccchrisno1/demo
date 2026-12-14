import 'package:flutter/foundation.dart';

import '../../../../core/money/money.dart';
import 'transaction.dart';

/// 一段账目的汇总（总收入 / 总支出 / 结余）。
@immutable
class LedgerSummary {
  const LedgerSummary({required this.income, required this.expense});

  static const LedgerSummary empty = LedgerSummary(income: Money.zero, expense: Money.zero);

  final Money income;
  final Money expense;

  Money get balance => income - expense;

  factory LedgerSummary.from(Iterable<Transaction> transactions) {
    var income = Money.zero;
    var expense = Money.zero;
    for (final transaction in transactions) {
      if (transaction.isIncome) {
        income = income + transaction.money;
      } else {
        expense = expense + transaction.money;
      }
    }
    return LedgerSummary(income: income, expense: expense);
  }
}
