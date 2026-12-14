import 'dart:convert';

import '../domain/entities/subscription_plan.dart';
import '../domain/entities/subscription_status.dart';
import '../domain/repositories/billing_repository.dart';
import 'billing_storage.dart';
import 'stores/store_adapter.dart';

/// 订阅仓储实现：调商店支付 → 校验结果 → 落本地权益快照。
///
/// 真实接入时，`purchase()` 里应在拿到商店交易后先请求服务端校验收据，
/// 以服务端返回的权益为准再落盘（客户端可被改包绕过）。
class BillingRepositoryImpl implements BillingRepository {
  BillingRepositoryImpl({required this.store, required this.storage});

  final StoreAdapter store;
  final BillingStorage storage;

  @override
  Future<List<SubscriptionPlan>> loadPlans() async {
    // 真实实现：查询商店 SKU，并用本地化价格覆盖 priceText。
    return PlanCatalog.all;
  }

  @override
  Future<SubscriptionStatus> loadStatus() async {
    final payload = await storage.read();
    if (payload == null || payload.isEmpty) return const SubscriptionStatus.free();
    try {
      final decoded = jsonDecode(payload);
      if (decoded is Map) {
        return SubscriptionStatus.fromJson(Map<String, Object?>.from(decoded));
      }
    } on FormatException {
      // 快照损坏按未订阅处理，避免影响启动。
    }
    return const SubscriptionStatus.free();
  }

  @override
  Future<PurchaseResult> purchase(PlanId planId) async {
    final plan = PlanCatalog.byId(planId);
    final result = await store.purchase(plan.productId);
    switch (result.outcome) {
      case StorePurchaseOutcome.success:
        final status = _statusFor(plan, DateTime.now());
        await storage.write(jsonEncode(status.toJson()));
        return PurchaseResult(
          success: true,
          status: status,
          message: '订阅成功，会员功能已解锁',
        );
      case StorePurchaseOutcome.cancelled:
        return PurchaseResult(
          success: false,
          status: await loadStatus(),
          message: result.message ?? '已取消购买',
        );
      case StorePurchaseOutcome.pending:
        return PurchaseResult(
          success: false,
          status: await loadStatus(),
          message: '支付处理中，稍后可在会员中心点「恢复购买」',
        );
      case StorePurchaseOutcome.failed:
        return PurchaseResult(
          success: false,
          status: await loadStatus(),
          message: result.message ?? '购买失败，请稍后重试',
        );
    }
  }

  @override
  Future<PurchaseResult> restore() async {
    final productIds = await store.restorePurchases();
    final current = await loadStatus();
    if (productIds.isEmpty) {
      return PurchaseResult(
        success: false,
        status: current,
        message: '没有找到可恢复的订阅',
      );
    }
    if (current.isActive) {
      return PurchaseResult(success: true, status: current, message: '订阅已生效');
    }
    final plan = PlanCatalog.byProductId(productIds.first);
    if (plan == null) {
      return PurchaseResult(
        success: false,
        status: current,
        message: '未识别的商品，请确认商店配置',
      );
    }
    final status = _statusFor(plan, DateTime.now());
    await storage.write(jsonEncode(status.toJson()));
    return PurchaseResult(success: true, status: status, message: '已恢复订阅');
  }

  @override
  Future<void> debugReset() => storage.clear();

  SubscriptionStatus _statusFor(SubscriptionPlan plan, DateTime now) {
    final period = plan.period;
    return SubscriptionStatus(
      planId: plan.id,
      purchasedAt: now,
      expiresAt: period == null ? null : now.add(period),
      autoRenew: period != null,
    );
  }
}
