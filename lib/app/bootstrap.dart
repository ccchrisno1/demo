import '../features/billing/data/billing_repository_impl.dart';
import '../features/billing/data/billing_storage.dart';
import '../features/billing/data/stores/mock_store_adapter.dart';
import '../features/billing/data/stores/store_adapter.dart';
import '../features/billing/domain/repositories/billing_repository.dart';
import '../features/ledger/data/transaction_repository_impl.dart';
import '../features/ledger/data/transaction_storage.dart';
import '../features/ledger/domain/repositories/transaction_repository.dart';

/// 依赖装配产物。
class AppDependencies {
  const AppDependencies({
    required this.transactionRepository,
    required this.billingRepository,
    required this.store,
  });

  final TransactionRepository transactionRepository;
  final BillingRepository billingRepository;
  final StoreAdapter store;
}

/// 组装依赖图。
///
/// 换存储 / 换支付通道只改这里：
/// * 持久化：把 InMemoryTransactionStorage 换成 SQLite/文件实现
/// * 支付：把 MockStoreAdapter 换成 AppStoreAdapter / PlayStoreAdapter
Future<AppDependencies> bootstrap() async {
  final store = MockStoreAdapter();
  final billingRepository = BillingRepositoryImpl(
    store: store,
    storage: InMemoryBillingStorage(),
  );
  final transactionRepository = TransactionRepositoryImpl(
    storage: InMemoryTransactionStorage(),
  );

  return AppDependencies(
    transactionRepository: transactionRepository,
    billingRepository: billingRepository,
    store: store,
  );
}
