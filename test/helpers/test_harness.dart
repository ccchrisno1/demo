import 'package:demo/app/app_scope.dart';
import 'package:demo/app/theme/theme_controller.dart';
import 'package:demo/features/billing/data/billing_repository_impl.dart';
import 'package:demo/features/billing/data/billing_storage.dart';
import 'package:demo/features/billing/data/stores/mock_store_adapter.dart';
import 'package:demo/features/billing/presentation/controllers/billing_controller.dart';
import 'package:demo/features/ledger/data/transaction_repository_impl.dart';
import 'package:demo/features/ledger/data/transaction_storage.dart';
import 'package:demo/features/ledger/presentation/controllers/ledger_controller.dart';
import 'package:material_ui/material_ui.dart';

/// 测试用应用骨架：内存存储 + 零延迟 Mock 支付通道。
class TestHarness {
  TestHarness() {
    store = MockStoreAdapter(latency: Duration.zero);
    ledger = LedgerController(TransactionRepositoryImpl(storage: transactionStorage));
    billing = BillingController(
      BillingRepositoryImpl(store: store, storage: billingStorage),
    );
  }

  final InMemoryTransactionStorage transactionStorage = InMemoryTransactionStorage();
  final InMemoryBillingStorage billingStorage = InMemoryBillingStorage();
  final ThemeController theme = ThemeController();

  late final MockStoreAdapter store;
  late final LedgerController ledger;
  late final BillingController billing;

  Future<void> init() async {
    await ledger.load();
    await billing.load();
  }

  Widget wrap(Widget child) {
    return AppScope(
      ledger: ledger,
      billing: billing,
      theme: theme,
      child: MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: child,
      ),
    );
  }
}
