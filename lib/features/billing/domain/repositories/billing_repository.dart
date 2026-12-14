import '../entities/subscription_plan.dart';
import '../entities/subscription_status.dart';

class PurchaseResult {
  const PurchaseResult({
    required this.success,
    required this.status,
    this.message,
  });

  final bool success;
  final SubscriptionStatus status;
  final String? message;
}

/// 订阅仓储：把「商店支付」和「本地权益」粘合起来，对 UI 暴露单一入口。
abstract interface class BillingRepository {
  Future<List<SubscriptionPlan>> loadPlans();

  Future<SubscriptionStatus> loadStatus();

  Future<PurchaseResult> purchase(PlanId planId);

  Future<PurchaseResult> restore();

  /// 仅调试用：清除本地权益快照。
  Future<void> debugReset();
}
