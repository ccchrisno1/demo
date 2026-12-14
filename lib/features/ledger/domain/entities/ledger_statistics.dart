import 'package:flutter/foundation.dart';

import '../../../../core/money/money.dart';
import 'transaction.dart';

@immutable
class CategoryTotal {
  const CategoryTotal({required this.category, required this.total});

  final String category;
  final Money total;
}

@immutable
class DailyTotal {
  const DailyTotal({required this.day, required this.total});

  final DateTime day;
  final Money total;
}

/// 从账单集合派生出的统计口径（纯函数，便于单测）。
abstract final class LedgerStatistics {
  /// 按分类汇总，金额从大到小。
  static List<CategoryTotal> byCategory(
    Iterable<Transaction> transactions, {
    TransactionType? type,
  }) {
    final totals = <String, Money>{};
    for (final transaction in transactions) {
      if (type != null && transaction.type != type) continue;
      totals.update(
        transaction.category,
        (value) => value + transaction.money,
        ifAbsent: () => transaction.money,
      );
    }
    return totals.entries
        .map((entry) => CategoryTotal(category: entry.key, total: entry.value))
        .toList(growable: false)
      ..sort((a, b) => b.total.cents.compareTo(a.total.cents));
  }

  /// 以 [end] 结尾的最近 [days] 天，逐日汇总（无记录的天补 0）。
  static List<DailyTotal> recentDays(
    Iterable<Transaction> transactions, {
    required DateTime end,
    int days = 7,
    TransactionType? type,
  }) {
    assert(days > 0);
    final totals = <DateTime, Money>{};
    for (final transaction in transactions) {
      if (type != null && transaction.type != type) continue;
      final day = DateTime(transaction.date.year, transaction.date.month, transaction.date.day);
      totals.update(day, (value) => value + transaction.money, ifAbsent: () => transaction.money);
    }
    return List<DailyTotal>.generate(days, (index) {
      // 用年月日构造而非 Duration，避免夏令时导致跨天偏移。
      final day = DateTime(end.year, end.month, end.day - (days - 1 - index));
      return DailyTotal(day: day, total: totals[day] ?? Money.zero);
    }, growable: false);
  }
}
