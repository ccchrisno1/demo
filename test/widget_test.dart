import 'package:demo/features/billing/domain/entities/subscription_plan.dart';
import 'package:demo/features/ledger/presentation/pages/home_page.dart';
import 'package:demo/features/ledger/presentation/pages/statistics_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/test_harness.dart';

void main() {
  testWidgets('空账本展示引导文案与零余额', (WidgetTester tester) async {
    final harness = TestHarness();
    await harness.init();

    await tester.pumpWidget(harness.wrap(const HomePage()));
    await tester.pumpAndSettle();

    expect(find.text('还没有记录，点右下角记一笔'), findsOneWidget);
    expect(find.text('¥ 0.00'), findsWidgets);
  });

  testWidgets('记一笔支出后余额变为负数', (WidgetTester tester) async {
    final harness = TestHarness();
    await harness.init();

    await tester.pumpWidget(harness.wrap(const HomePage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('记一笔'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '25.5');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    expect(find.text('餐饮'), findsOneWidget);
    expect(find.text('-¥ 25.50'), findsWidgets);
  });

  testWidgets('未订阅时统计报表被付费墙拦截', (WidgetTester tester) async {
    final harness = TestHarness();
    await harness.init();

    await tester.pumpWidget(harness.wrap(const StatisticsPage()));
    await tester.pumpAndSettle();

    expect(find.text('高级统计是会员功能'), findsOneWidget);
    expect(find.text('查看会员方案'), findsOneWidget);
  });

  testWidgets('订阅后可进入统计报表', (WidgetTester tester) async {
    final harness = TestHarness();
    await harness.init();
    await harness.billing.purchase(PlanId.yearly);

    await tester.pumpWidget(harness.wrap(const StatisticsPage()));
    await tester.pumpAndSettle();

    expect(find.text('高级统计是会员功能'), findsNothing);
    expect(find.text('支出分类占比'), findsOneWidget);
    expect(find.text('本月还没有支出记录'), findsOneWidget);
  });
}
