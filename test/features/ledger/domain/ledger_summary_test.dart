import 'package:demo/core/money/money.dart';
import 'package:demo/features/ledger/domain/entities/ledger_statistics.dart';
import 'package:demo/features/ledger/domain/entities/ledger_summary.dart';
import 'package:demo/features/ledger/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

Transaction _tx({
  required int cents,
  required TransactionType type,
  String category = '餐饮',
  DateTime? date,
}) {
  return Transaction(
    id: 'id-$cents-${type.name}-$category',
    money: Money.fromCents(cents),
    category: category,
    type: type,
    date: date ?? DateTime(2026, 12, 1, 12),
  );
}

void main() {
  test('汇总收入、支出与结余', () {
    final summary = LedgerSummary.from(<Transaction>[
      _tx(cents: 100000, type: TransactionType.income, category: '工资'),
      _tx(cents: 2550, type: TransactionType.expense),
      _tx(cents: 1250, type: TransactionType.expense),
    ]);

    expect(summary.income.cents, 100000);
    expect(summary.expense.cents, 3800);
    expect(summary.balance.cents, 96200);
  });

  test('空账本汇总为零', () {
    final summary = LedgerSummary.from(const <Transaction>[]);
    expect(summary.balance.cents, 0);
    expect(summary.income.cents, 0);
  });

  test('按分类汇总并按金额降序', () {
    final totals = LedgerStatistics.byCategory(
      <Transaction>[
        _tx(cents: 1000, type: TransactionType.expense, category: '餐饮'),
        _tx(cents: 3000, type: TransactionType.expense, category: '购物'),
        _tx(cents: 2500, type: TransactionType.expense, category: '餐饮'),
        _tx(cents: 9999, type: TransactionType.income, category: '工资'),
      ],
      type: TransactionType.expense,
    );

    expect(totals.map((CategoryTotal item) => item.category).toList(), <String>['餐饮', '购物']);
    expect(totals.first.total.cents, 3500);
  });

  test('近 7 天逐日汇总并补齐空白天', () {
    final daily = LedgerStatistics.recentDays(
      <Transaction>[
        _tx(cents: 500, type: TransactionType.expense, date: DateTime(2026, 12, 10, 9)),
        _tx(cents: 700, type: TransactionType.expense, date: DateTime(2026, 12, 4, 9)),
        _tx(cents: 999, type: TransactionType.income, date: DateTime(2026, 12, 10, 9)),
        _tx(cents: 888, type: TransactionType.expense, date: DateTime(2026, 1, 1, 9)),
      ],
      end: DateTime(2026, 12, 10),
      days: 7,
      type: TransactionType.expense,
    );

    expect(daily.length, 7);
    expect(daily.first.day, DateTime(2026, 12, 4));
    expect(daily.first.total.cents, 700);
    expect(daily.last.total.cents, 500);
    expect(daily[1].total.cents, 0);
  });
}
