import 'package:flutter/widgets.dart';

import '../features/billing/presentation/controllers/billing_controller.dart';
import '../features/ledger/presentation/controllers/ledger_controller.dart';
import 'theme/theme_controller.dart';

/// 组合根下发的依赖容器。
///
/// 规则：feature 只允许**读** AppScope 获得依赖，不允许反向在这里装配 feature
/// （装配只发生在 `app_root.dart` / `bootstrap.dart`）。
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.ledger,
    required this.billing,
    required this.theme,
    required super.child,
  });

  final LedgerController ledger;
  final BillingController billing;
  final ThemeController theme;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 未挂载：页面需要放在 AppScope 之下');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) {
    return ledger != oldWidget.ledger || billing != oldWidget.billing || theme != oldWidget.theme;
  }
}
