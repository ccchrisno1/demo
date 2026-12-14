import 'store_adapter.dart';

/// Mock 支付通道：不联网、不扣款，用于本地开发与自动化测试。
///
/// 会记住本次进程内「已购买」的商品，便于验证恢复购买流程。
/// 真实通道上线后由 `bootstrap()` 换成 InAppPurchaseStoreAdapter。
class MockStoreAdapter implements StoreAdapter {
  MockStoreAdapter({this.latency = const Duration(milliseconds: 800)});

  final Duration latency;

  final Set<String> _purchased = <String>{};

  /// 测试钩子：下一次购买返回「用户取消」。
  bool cancelNextPurchase = false;

  /// 测试钩子：下一次购买返回「支付失败」。
  bool failNextPurchase = false;

  @override
  String get displayName => 'Mock 支付通道（未接入真实商店）';

  @override
  Future<StorePurchaseResult> purchase(String productId) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (cancelNextPurchase) {
      cancelNextPurchase = false;
      return StorePurchaseResult(
        outcome: StorePurchaseOutcome.cancelled,
        productId: productId,
        message: '用户取消购买',
      );
    }
    if (failNextPurchase) {
      failNextPurchase = false;
      return StorePurchaseResult(
        outcome: StorePurchaseOutcome.failed,
        productId: productId,
        message: '支付失败（Mock 注入）',
      );
    }
    _purchased.add(productId);
    return StorePurchaseResult(outcome: StorePurchaseOutcome.success, productId: productId);
  }

  @override
  Future<List<String>> restorePurchases() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    return List<String>.unmodifiable(_purchased);
  }
}
