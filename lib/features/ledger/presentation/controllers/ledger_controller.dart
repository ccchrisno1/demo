import 'package:flutter/foundation.dart';

import '../../../../core/money/money.dart';
import '../../domain/entities/ledger_summary.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';

/// 账本状态。
///
/// 写操作采用「先改内存、通知 UI、再落盘」的顺序：
/// * Dismissible 的 onDismissed 要求被删除项在同一帧内从树里消失，
///   若等异步落盘后再刷新会触发 "dismissed widget is still part of the tree" 断言；
/// * 落盘失败时回滚内存并暴露 error，UI 不会留下幽灵数据。
class LedgerController extends ChangeNotifier {
  LedgerController(this._repository);

  final TransactionRepository _repository;

  List<Transaction> _transactions = <Transaction>[];
  bool _isLoading = true;
  String? _error;
  Transaction? _lastRemoved;

  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isEmpty => _transactions.isEmpty;
  List<Transaction> get transactions => List<Transaction>.unmodifiable(_transactions);
  LedgerSummary get summary => LedgerSummary.from(_transactions);

  /// 最近一次被删除的账单，用于「撤销」。
  Transaction? get lastRemoved => _lastRemoved;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _transactions = List<Transaction>.of(await _repository.loadAll());
    } catch (exception) {
      _error = '账本读取失败：$exception';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Transaction> add({
    required Money money,
    required String category,
    required TransactionType type,
    String note = '',
    DateTime? date,
  }) async {
    final transaction = Transaction(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      money: money,
      category: category,
      type: type,
      date: date ?? DateTime.now(),
      note: note.trim(),
    );
    _transactions = List<Transaction>.of(_transactions)..add(transaction);
    _sortByDateDesc();
    _error = null;
    notifyListeners();
    try {
      await _repository.upsert(transaction);
    } catch (exception) {
      _transactions = List<Transaction>.of(_transactions)
        ..removeWhere((item) => item.id == transaction.id);
      _error = '保存失败：$exception';
      notifyListeners();
    }
    return transaction;
  }

  /// 按 id 删除。旧实现用 `removeAt(index)`，列表变动时会误删别的账单。
  Future<void> remove(String id) async {
    final index = _transactions.indexWhere((item) => item.id == id);
    if (index < 0) return;
    final removed = _transactions[index];
    _lastRemoved = removed;
    _transactions = List<Transaction>.of(_transactions)..removeAt(index);
    _error = null;
    notifyListeners();
    try {
      await _repository.deleteById(id);
    } catch (exception) {
      _transactions = List<Transaction>.of(_transactions)..add(removed);
      _sortByDateDesc();
      _lastRemoved = null;
      _error = '删除失败：$exception';
      notifyListeners();
    }
  }

  Future<void> undoRemove() async {
    final removed = _lastRemoved;
    if (removed == null) return;
    _lastRemoved = null;
    _transactions = List<Transaction>.of(_transactions)..add(removed);
    _sortByDateDesc();
    notifyListeners();
    try {
      await _repository.upsert(removed);
    } catch (exception) {
      _transactions = List<Transaction>.of(_transactions)
        ..removeWhere((item) => item.id == removed.id);
      _error = '撤销失败：$exception';
      notifyListeners();
    }
  }

  void _sortByDateDesc() {
    _transactions.sort((a, b) => b.date.compareTo(a.date));
  }
}
