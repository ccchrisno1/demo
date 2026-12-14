import 'package:flutter/foundation.dart';

import 'subscription_plan.dart';

/// 订阅状态。
///
/// 时间判定放在客户端只是为离线可用；**真实权益必须以服务端校验结果为准**，
/// 商店收据校验 / 退款回调落地后，这里改为服务端下发的状态快照。
@immutable
class SubscriptionStatus {
  const SubscriptionStatus({
    this.planId,
    this.purchasedAt,
    this.expiresAt,
    this.autoRenew = false,
  });

  const SubscriptionStatus.free() : this();

  final PlanId? planId;
  final DateTime? purchasedAt;

  /// null 表示永久（买断）。
  final DateTime? expiresAt;
  final bool autoRenew;

  bool get isActive {
    final plan = planId;
    if (plan == null) return false;
    final expiry = expiresAt;
    if (expiry == null) return true;
    return expiry.isAfter(DateTime.now());
  }

  bool get isLifetime => planId == PlanId.lifetime;

  Map<String, Object?> toJson() => <String, Object?>{
        'planId': planId?.name,
        'purchasedAt': purchasedAt?.toIso8601String(),
        'expiresAt': expiresAt?.toIso8601String(),
        'autoRenew': autoRenew,
      };

  factory SubscriptionStatus.fromJson(Map<String, Object?> json) {
    final rawPlan = json['planId'];
    PlanId? plan;
    for (final candidate in PlanId.values) {
      if (candidate.name == rawPlan) {
        plan = candidate;
        break;
      }
    }
    return SubscriptionStatus(
      planId: plan,
      purchasedAt: DateTime.tryParse(json['purchasedAt'] as String? ?? ''),
      expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? ''),
      autoRenew: json['autoRenew'] as bool? ?? false,
    );
  }
}
