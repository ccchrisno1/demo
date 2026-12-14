import 'package:flutter/foundation.dart';

/// 金额值对象。
///
/// 全程以「分」为单位用 [int] 存储，避免 `double` 累加产生的精度误差
/// （0.1 + 0.2 != 0.3 这类问题在记账场景里会直接变成对不上账）。
@immutable
class Money implements Comparable<Money> {
  const Money.fromCents(this.cents);

  /// 以「元」构造，四舍五入到分。仅建议用于常量或测试。
  factory Money.fromYuan(num yuan) => Money.fromCents((yuan * 100).round());

  static const Money zero = Money.fromCents(0);

  /// 最小货币单位（分）。正数表示金额，方向由交易类型决定。
  final int cents;

  /// 解析用户输入，支持 `1,234.56`、`¥12`、`-3.5` 等写法。
  /// 无法解析或小数超过两位时返回 null。
  static Money? tryParse(String input) {
    var text = input.trim();
    if (text.isEmpty) return null;
    text = text.replaceAll(RegExp(r'[,\s¥￥]'), '');
    final match = RegExp(r'^([+-])?(\d+)(?:\.(\d{1,2}))?$').firstMatch(text);
    if (match == null) return null;
    final sign = match.group(1) == '-' ? -1 : 1;
    final yuan = int.tryParse(match.group(2)!);
    if (yuan == null) return null;
    final fraction = (match.group(3) ?? '').padRight(2, '0');
    return Money.fromCents(sign * (yuan * 100 + int.parse(fraction)));
  }

  bool get isZero => cents == 0;
  bool get isNegative => cents < 0;
  bool get isPositive => cents > 0;

  Money operator +(Money other) => Money.fromCents(cents + other.cents);

  Money operator -(Money other) => Money.fromCents(cents - other.cents);

  Money operator -() => Money.fromCents(-cents);

  Money operator *(int factor) => Money.fromCents(cents * factor);

  @override
  int compareTo(Money other) => cents.compareTo(other.cents);

  /// 形如 `¥ 1,234.56`；[showSign] 为 true 时正数前面带 `+`。
  String format({String symbol = '¥', bool showSign = false}) {
    final body = '$symbol ${amountTextFor(cents.abs())}';
    if (cents < 0) return '-$body';
    if (showSign && cents > 0) return '+$body';
    return body;
  }

  /// 形如 `1,234.56`，不带货币符号、不带符号位。
  String get amountText => amountTextFor(cents.abs());

  /// 把「分」渲染成带千分位的小数文本。
  static String amountTextFor(int absoluteCents) {
    final yuan = absoluteCents ~/ 100;
    final fraction = (absoluteCents % 100).toString().padLeft(2, '0');
    final digits = yuan.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return '${buffer.toString()}.$fraction';
  }

  @override
  bool operator ==(Object other) => other is Money && other.cents == cents;

  @override
  int get hashCode => cents.hashCode;

  @override
  String toString() => 'Money(${format()})';
}
