import 'package:demo/features/billing/data/billing_repository_impl.dart';
import 'package:demo/features/billing/data/billing_storage.dart';
import 'package:demo/features/billing/data/stores/mock_store_adapter.dart';
import 'package:demo/features/billing/domain/entities/entitlement.dart';
import 'package:demo/features/billing/domain/entities/subscription_plan.dart';
import 'package:demo/features/billing/presentation/controllers/billing_controller.dart';
import 'package:flutter_test/flutter_test.dart';

BillingController _createController({
  InMemoryBillingStorage? storage,
  MockStoreAdapter? store,
}) {
  return BillingController(
    BillingRepositoryImpl(
      store: store ?? MockStoreAdapter(latency: Duration.zero),
      storage: storage ?? InMemoryBillingStorage(),
    ),
  );
}

void main() {
  test('购买年度会员后解锁权益', () async {
    final billing = _createController();
    await billing.load();

    expect(billing.isPremium, isFalse);
    expect(billing.has(Entitlement.advancedStatistics), isFalse);

    final success = await billing.purchase(PlanId.yearly);

    expect(success, isTrue);
    expect(billing.isPremium, isTrue);
    expect(billing.has(Entitlement.advancedStatistics), isTrue);
    expect(billing.status.expiresAt, isNotNull);
  });

  test('取消支付不会改变权益', () async {
    final store = MockStoreAdapter(latency: Duration.zero)..cancelNextPurchase = true;
    final billing = _createController(store: store);
    await billing.load();

    final success = await billing.purchase(PlanId.monthly);

    expect(success, isFalse);
    expect(billing.isPremium, isFalse);
    expect(billing.error, isNotNull);
  });

  test('支付失败会暴露错误信息', () async {
    final store = MockStoreAdapter(latency: Duration.zero)..failNextPurchase = true;
    final billing = _createController(store: store);
    await billing.load();

    expect(await billing.purchase(PlanId.monthly), isFalse);
    expect(billing.isPremium, isFalse);
    expect(billing.error, contains('Mock'));
  });

  test('终身会员没有到期时间', () async {
    final billing = _createController();
    await billing.load();

    await billing.purchase(PlanId.lifetime);

    expect(billing.status.isLifetime, isTrue);
    expect(billing.status.expiresAt, isNull);
    expect(billing.isPremium, isTrue);
  });

  test('权益快照可跨控制器恢复', () async {
    final storage = InMemoryBillingStorage();
    final store = MockStoreAdapter(latency: Duration.zero);

    final first = _createController(storage: storage, store: store);
    await first.load();
    await first.purchase(PlanId.yearly);

    final second = _createController(storage: storage, store: store);
    await second.load();

    expect(second.isPremium, isTrue);
    expect(second.status.planId, PlanId.yearly);
  });

  test('本地权益丢失时可从商店恢复购买', () async {
    final store = MockStoreAdapter(latency: Duration.zero);

    final first = _createController(storage: InMemoryBillingStorage(), store: store);
    await first.load();
    await first.purchase(PlanId.monthly);

    // 模拟换机 / 清数据：新的本地存储，商店侧购买记录仍在。
    final fresh = _createController(storage: InMemoryBillingStorage(), store: store);
    await fresh.load();
    expect(fresh.isPremium, isFalse);

    expect(await fresh.restore(), isTrue);
    expect(fresh.isPremium, isTrue);
  });

  test('调试重置会退回免费用户', () async {
    final billing = _createController();
    await billing.load();
    await billing.purchase(PlanId.monthly);

    await billing.debugReset();

    expect(billing.isPremium, isFalse);
  });
}
