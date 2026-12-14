import 'package:demo/core/money/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Money', () {
    test('解析带千分位与货币符号的输入', () {
      expect(Money.tryParse('1,234.56')?.cents, 123456);
      expect(Money.tryParse(' ¥ 12 ')?.cents, 1200);
      expect(Money.tryParse('3.5')?.cents, 350);
      expect(Money.tryParse('0.05')?.cents, 5);
    });

    test('拒绝非法输入', () {
      expect(Money.tryParse(''), isNull);
      expect(Money.tryParse('abc'), isNull);
      expect(Money.tryParse('12.345'), isNull);
      expect(Money.tryParse('1.2.3'), isNull);
    });

    test('格式化保留两位小数与千分位', () {
      expect(const Money.fromCents(123456).format(), '¥ 1,234.56');
      expect(const Money.fromCents(5).format(), '¥ 0.05');
      expect(const Money.fromCents(-1250).format(), '-¥ 12.50');
      expect(const Money.fromCents(1250).format(showSign: true), '+¥ 12.50');
    });

    test('整数累加不产生浮点误差', () {
      var total = Money.zero;
      for (var i = 0; i < 10; i++) {
        total = total + Money.tryParse('0.1')!;
      }
      expect(total.cents, 100);
      expect(total.format(), '¥ 1.00');
    });
  });
}
