import '../entities/transaction.dart';

/// 账本仓储接口。领域层只依赖这层抽象，具体存储（内存 / SQLite / 云端）可替换。
abstract interface class TransactionRepository {
  Future<List<Transaction>> loadAll();

  Future<void> upsert(Transaction transaction);

  Future<void> deleteById(String id);
}
