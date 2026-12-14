import 'package:material_ui/material_ui.dart';

import '../../../../app/app_scope.dart';
import '../../domain/entities/entitlement.dart';
import '../pages/paywall_page.dart';

/// 付费墙包裹器：没有对应权益时展示锁定页，有则原样渲染。
///
/// 用法：`PremiumGate(entitlement: ..., child: 真实内容)`，
/// 禁止在业务页面里散写 `if (isPro)`。
class PremiumGate extends StatelessWidget {
  const PremiumGate({
    super.key,
    required this.entitlement,
    required this.child,
  });

  final Entitlement entitlement;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final billing = AppScope.of(context).billing;
    return ListenableBuilder(
      listenable: billing,
      builder: (BuildContext context, Widget? _) {
        if (billing.has(entitlement)) return child;
        return _LockedPremiumView(entitlement: entitlement);
      },
    );
  }
}

class _LockedPremiumView extends StatelessWidget {
  const _LockedPremiumView({required this.entitlement});

  final Entitlement entitlement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.lock_outline, size: 40, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: 20),
            Text(
              '${entitlement.title}是会员功能',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              entitlement.description,
              style: TextStyle(color: scheme.outline, height: 1.5),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).push(PaywallPage.route()),
              icon: const Icon(Icons.workspace_premium_outlined),
              label: const Text('查看会员方案'),
            ),
            const SizedBox(height: 8),
            Text(
              '基础记账功能永久免费',
              style: TextStyle(color: scheme.outline, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
