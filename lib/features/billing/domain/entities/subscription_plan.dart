import 'package:flutter/foundation.dart';

/// 订阅档位。新增档位时同步补 [PlanCatalog] 与商店后台的 SKU。
enum PlanId {
  monthly,
  yearly,
  lifetime;

  bool get isLifetime => this == PlanId.lifetime;
}

/// 一个可售卖的套餐。
@immutable
class SubscriptionPlan {
  const SubscriptionPlan({
    required this.id,
    required this.productId,
    required this.title,
    required this.subtitle,
    required this.priceText,
    required this.periodLabel,
    this.badge,
  });

  final PlanId id;

  /// 商店后台配置的商品 ID（App Store / Google Play / 国内渠道共用一套常量）。
  final String productId;
  final String title;
  final String subtitle;

  /// 展示价。接入真实商店后应被 SKU 返回的本地化价格覆盖。
  final String priceText;
  final String periodLabel;
  final String? badge;

  /// 订阅周期；买断型为 null（永不过期）。
  Duration? get period {
    switch (id) {
      case PlanId.monthly:
        return const Duration(days: 30);
      case PlanId.yearly:
        return const Duration(days: 365);
      case PlanId.lifetime:
        return null;
    }
  }
}

abstract final class PlanCatalog {
  static const SubscriptionPlan monthly = SubscriptionPlan(
    id: PlanId.monthly,
    productId: 'demo.pro.monthly',
    title: '月度会员',
    subtitle: '随时取消',
    priceText: '¥18',
    periodLabel: '每月',
  );

  static const SubscriptionPlan yearly = SubscriptionPlan(
    id: PlanId.yearly,
    productId: 'demo.pro.yearly',
    title: '年度会员',
    subtitle: '折合每月约 ¥10.7',
    priceText: '¥128',
    periodLabel: '每年',
    badge: '最划算 · 省 41%',
  );

  static const SubscriptionPlan lifetime = SubscriptionPlan(
    id: PlanId.lifetime,
    productId: 'demo.pro.lifetime',
    title: '终身会员',
    subtitle: '一次买断，永久有效',
    priceText: '¥298',
    periodLabel: '买断',
  );

  static const List<SubscriptionPlan> all = <SubscriptionPlan>[monthly, yearly, lifetime];

  static SubscriptionPlan byId(PlanId id) {
    for (final plan in all) {
      if (plan.id == id) return plan;
    }
    return monthly;
  }

  static SubscriptionPlan? byProductId(String productId) {
    for (final plan in all) {
      if (plan.productId == productId) return plan;
    }
    return null;
  }
}
