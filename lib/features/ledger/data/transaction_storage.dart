/// 账本数据落盘抽象。
///
/// 当前只提供内存实现，为的是不引入额外依赖、保证各平台都能直接跑。
/// 接真实持久化时（推荐 drift / sqflite，Web 用 IndexedDB），
/// 只需新增一个实现并在 `bootstrap()` 里替换，仓储与 UI 都不用改。
abstract interface class TransactionStorage {
  Future<String?> read();

  Future<void> write(String payload);
}

/// 内存存储：进程存活期间有效，重启清空。用于测试与首次启动。
class InMemoryTransactionStorage implements TransactionStorage {
  InMemoryTransactionStorage({String? initialPayload}) : _payload = initialPayload;

  String? _payload;

  @override
  Future<String?> read() async => _payload;

  @override
  Future<void> write(String payload) async {
    _payload = payload;
  }
}
