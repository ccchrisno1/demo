import 'transaction.dart';

/// 内置分类。
///
/// 收入与支出使用各自的分类表 —— 老版本把「工资/奖金」同时暴露在支出里，
/// 记账时很容易选错。
abstract final class Categories {
  static const List<String> expense = <String>[
    '餐饮',
    '交通',
    '购物',
    '娱乐',
    '居住',
    '医疗',
    '其他',
  ];

  static const List<String> income = <String>[
    '工资',
    '奖金',
    '理财',
    '兼职',
    '其他',
  ];

  static List<String> forType(TransactionType type) => type.isIncome ? income : expense;

  static String firstOf(TransactionType type) => forType(type).first;

  /// 类型切换后，原分类若不在新表中则回退到第一个分类。
  static String ensureInType(String category, TransactionType type) {
    final list = forType(type);
    return list.contains(category) ? category : list.first;
  }
}
