import 'dart:convert';

import '../domain/entities/transaction.dart';
import '../domain/repositories/transaction_repository.dart';
import 'transaction_storage.dart';

/// 基于字符串快照（JSON）的账本仓储实现。
///
/// 数据量在个人记账量级（万级以内）用整表快照足够简单可靠；
/// 换 SQLite 时把 [TransactionStorage] 换成 DAO 即可，接口不变。
class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl({required this.storage});

  final TransactionStorage storage;
  final List<Transaction> _cache = <Transaction>[];
  bool _loaded = false;

  @override
  Future<List<Transaction>> loadAll() async {
    await _ensureLoaded();
    final sorted = List<Transaction>.of(_cache)..sort((a, b) => b.date.compareTo(a.date));
    return List<Transaction>.unmodifiable(sorted);
  }

  @override
  Future<void> upsert(Transaction transaction) async {
    await _ensureLoaded();
    final index = _cache.indexWhere((item) => item.id == transaction.id);
    if (index >= 0) {
      _cache[index] = transaction;
    } else {
      _cache.add(transaction);
    }
    await _persist();
  }

  @override
  Future<void> deleteById(String id) async {
    await _ensureLoaded();
    _cache.removeWhere((item) => item.id == id);
    await _persist();
  }

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    final payload = await storage.read();
    if (payload == null || payload.isEmpty) return;
    try {
      final decoded = jsonDecode(payload);
      if (decoded is! List) return;
      for (final item in decoded) {
        if (item is Map) {
          _cache.add(Transaction.fromJson(Map<String, Object?>.from(item)));
        }
      }
    } on FormatException {
      // 快照损坏时忽略并按空账本启动，避免整个 App 起不来。
    }
  }

  Future<void> _persist() {
    final payload = jsonEncode(_cache.map((item) => item.toJson()).toList());
    return storage.write(payload);
  }
}
