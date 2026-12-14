import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../app/app_scope.dart';
import '../../domain/entities/entitlement.dart';
import '../../domain/entities/subscription_plan.dart';
import '../../domain/entities/subscription_status.dart';
import '../controllers/billing_controller.dart';
import '../widgets/plan_card.dart';

/// 会员中心 / 付费墙。
class PaywallPage extends StatefulWidget {
  const PaywallPage({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (BuildContext context) => const PaywallPage(),
    );
  }

  @override
  State<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends State<PaywallPage> {
  PlanId _selected = PlanId.yearly;

  Future<void> _purchase(BillingController billing) async {
    final success = await billing.purchase(_selected);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(success ? '订阅成功，会员功能已解锁' : (billing.error ?? '购买未完成')),
        ),
      );
  }

  Future<void> _restore(BillingController billing) async {
    final success = await billing.restore();
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(success ? '已恢复订阅' : (billing.error ?? '没有可恢复的订阅')),
        ),
      );
  }

  Future<void> _reset(BillingController billing) async {
    await billing.debugReset();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('已重置为免费用户')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final billing = AppScope.of(context).billing;
    return ListenableBuilder(
      listenable: billing,
      builder: (BuildContext context, Widget? _) {
        return Scaffold(
          appBar: AppBar(title: const Text('会员中心')),
          body: billing.isPremium
              ? _buildActive(context, billing)
              : _buildOffer(context, billing),
        );
      },
    );
  }

  // ---------- 已开通 ----------

  Widget _buildActive(BuildContext context, BillingController billing) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.verified, color: scheme.primary),
                    const SizedBox(width: 8),
                    Text('会员已生效', style: theme.textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 12),
                Text(_statusLine(billing.status), style: theme.textTheme.bodyMedium),
                const SizedBox(height: 4),
                Text(
                  billing.status.autoRenew ? '到期自动续订' : '一次性购买，永久有效',
                  style: TextStyle(color: scheme.outline, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text('已解锁权益', style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        for (final entitlement in Entitlement.values)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.check_circle, color: scheme.primary),
            title: Text(entitlement.title),
            subtitle: Text(entitlement.description),
          ),
        const SizedBox(height: 24),
        OutlinedButton(
          onPressed: billing.isBusy ? null : () => _restore(billing),
          child: const Text('恢复购买'),
        ),
        if (kDebugMode)
          TextButton(
            onPressed: billing.isBusy ? null : () => _reset(billing),
            child: const Text('重置会员状态（调试用）'),
          ),
      ],
    );
  }

  String _statusLine(SubscriptionStatus status) {
    final planId = status.planId;
    if (planId == null || !status.isActive) return '当前为免费用户';
    final plan = PlanCatalog.byId(planId);
    if (status.isLifetime) return '${plan.title} · 永久有效';
    final expiresAt = status.expiresAt;
    if (expiresAt == null) return '${plan.title} · 生效中';
    return '${plan.title} · 有效期至 ${DateFormat('yyyy-MM-dd').format(expiresAt)}';
  }

  // ---------- 未开通 ----------

  Widget _buildOffer(BuildContext context, BillingController billing) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: <Widget>[
        Center(
          child: Icon(Icons.workspace_premium, size: 48, color: scheme.primary),
        ),
        const SizedBox(height: 8),
        Text(
          '解锁会员',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        Text(
          '基础记账永久免费，需要进阶能力时再订阅',
          textAlign: TextAlign.center,
          style: TextStyle(color: scheme.outline),
        ),
        const SizedBox(height: 24),
        for (final entitlement in Entitlement.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.check_circle_outline, color: scheme.primary, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        entitlement.title,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        entitlement.description,
                        style: TextStyle(color: scheme.outline, fontSize: 12, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('即将上线', style: theme.textTheme.labelMedium),
              const SizedBox(height: 6),
              Text(
                '云同步 · 账单导入 · 多账本与家庭共享',
                style: TextStyle(color: scheme.outline, fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        for (final plan in billing.plans)
          PlanCard(
            plan: plan,
            selected: _selected == plan.id,
            onTap: () => setState(() => _selected = plan.id),
          ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: billing.isBusy ? null : () => _purchase(billing),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          child: billing.isBusy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text('立即开通 · ${PlanCatalog.byId(_selected).priceText}'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: billing.isBusy ? null : () => _restore(billing),
          child: const Text('恢复购买'),
        ),
        const SizedBox(height: 16),
        Text(
          '当前为 Mock 支付通道，不会产生真实扣款。接入 App Store / Google Play 支付后，'
          '订阅由商店管理，可在系统设置的订阅管理中随时取消；退款按商店政策原路退回。',
          style: TextStyle(color: scheme.outline, fontSize: 11, height: 1.5),
        ),
      ],
    );
  }
}
