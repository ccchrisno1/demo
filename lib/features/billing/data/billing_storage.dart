/// 订阅权益快照的落盘抽象（与账本存储分开，便于将来放服务端）。
abstract interface class BillingStorage {
  Future<String?> read();

  Future<void> write(String payload);

  Future<void> clear();
}

class InMemoryBillingStorage implements BillingStorage {
  InMemoryBillingStorage({String? initialPayload}) : _payload = initialPayload;

  String? _payload;

  @override
  Future<String?> read() async => _payload;

  @override
  Future<void> write(String payload) async {
    _payload = payload;
  }

  @override
  Future<void> clear() async {
    _payload = null;
  }
}
