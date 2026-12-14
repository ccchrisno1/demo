import 'package:material_ui/material_ui.dart';

import '../features/billing/presentation/controllers/billing_controller.dart';
import '../features/ledger/presentation/controllers/ledger_controller.dart';
import '../features/ledger/presentation/pages/home_page.dart';
import 'app_scope.dart';
import 'bootstrap.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

/// 应用根：持有各控制器，并把它们下发给整棵组件树。
class AppRoot extends StatefulWidget {
  const AppRoot({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  late final LedgerController _ledger;
  late final BillingController _billing;
  late final ThemeController _theme;

  @override
  void initState() {
    super.initState();
    _ledger = LedgerController(widget.dependencies.transactionRepository)..load();
    _billing = BillingController(widget.dependencies.billingRepository)..load();
    _theme = ThemeController();
  }

  @override
  void dispose() {
    _ledger.dispose();
    _billing.dispose();
    _theme.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      ledger: _ledger,
      billing: _billing,
      theme: _theme,
      child: ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[_theme, _billing]),
        builder: (context, _) {
          final preset = _theme.preset;
          // 会员主题：订阅失效后自动回落到默认主题。
          final effective = preset.premiumOnly && !_billing.isPremium
              ? AppTheme.defaultPreset
              : preset;
          return MaterialApp(
            title: '简易记账',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.themeFor(effective),
            home: const HomePage(),
          );
        },
      ),
    );
  }
}
