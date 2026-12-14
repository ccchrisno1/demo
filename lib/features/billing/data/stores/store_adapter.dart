enum StorePurchaseOutcome {
  success,
  cancelled,
  pending,
  failed,
}

class StorePurchaseResult {
  const StorePurchaseResult({
    required this.outcome,
    required this.productId,
    this.message,
  });

  final StorePurchaseOutcome outcome;
  final String productId;
  final String? message;

  bool get isSuccess => outcome == StorePurchaseOutcome.success;
}

/// 商店支付通道抽象。
///
/// 目前只有 Mock 实现。接入真实支付时新增一个实现即可，业务层零改动：
/// * iOS：App Store，`in_app_purchase` + StoreKit，必须走 Apple IAP
/// * Android：Google Play Billing，或国内渠道支付 SDK
/// * 细节见 docs/billing.md
abstract interface class StoreAdapter {
  String get displayName;

  Future<StorePurchaseResult> purchase(String productId);

  /// 返回该账号已购买过的商品 ID（换机恢复用）。
  Future<List<String>> restorePurchases();
}
