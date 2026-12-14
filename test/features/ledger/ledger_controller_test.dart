import 'package:demo/core/money/money.dart';
import 'package:demo/features/ledger/data/transaction_repository_impl.dart';
import 'package:demo/features/ledger/data/transaction_storage.dart';
import 'package:demo/features/ledger/domain/entities/transaction.dart';
import 'package:demo/features/ledger/presentation/controllers/ledger_controller.dart';
import 'package:flutter_test/flutter_test.dart';

LedgerController _createController([InMemoryTransactionStorage? storage]) {
  return LedgerController(
    TransactionRepositoryImpl(storage: storage ?? InMemoryTransactionStorage()),
  );
}

void main() {
  test('新增账单后列表与汇总同步', () async {
    final controller = _createController();
    await controller.load();

    await controller.add(
      money: Money.fromCents(2550),
      category: '餐饮',
      type: TransactionType.expense,
    );
    await controller.add(
      money: Money.fromCents(100000),
      category: '工资',
      type: TransactionType.income,
    );

    expect(controller.transactions.length, 2);
    expect(controller.summary.income.cents, 100000);
    expect(controller.summary.expense.cents, 2550);
    expect(controller.summary.balance.cents, 97450);
  });

  test('按 id 删除，不会误删相邻记录', () async {
    final controller = _createController();
    await controller.load();

    final first = await controller.add(
      money: Money.fromCents(100),
      category: '餐饮',
      type: TransactionType.expense,
    );
    final second = await controller.add(
      money: Money.fromCents(200),
      category: '交通',
      type: TransactionType.expense,
    );
    final third = await controller.add(
      money: Money.fromCents(300),
      category: '购物',
      type: TransactionType.expense,
    );

    await controller.remove(second.id);

    expect(
      controller.transactions.map((Transaction item) => item.id).toSet(),
      <String>{first.id, third.id},
    );
  });

  test('删除后可撤销', () async {
    final controller = _createController();
    await controller.load();
    final record = await controller.add(
      money: Money.fromCents(1200),
      category: '餐饮',
      type: TransactionType.expense,
    );

    await controller.remove(record.id);
    expect(controller.isEmpty, isTrue);

    await controller.undoRemove();
    expect(controller.transactions.single.id, record.id);
  });

  test('同一存储下新建控制器可读回数据', () async {
    final storage = InMemoryTransactionStorage();

    final first = _createController(storage);
    await first.load();
    await first.add(
      money: Money.fromCents(1200),
      category: '餐饮',
      type: TransactionType.expense,
    );

    final second = _createController(storage);
    await second.load();
    expect(second.transactions.single.money.cents, 1200);
  });

  test('异常快照不会导致启动失败', () async {
    final controller = _createController(
      InMemoryTransactionStorage(initialPayload: 'not-json'),
    );
    await controller.load();
    expect(controller.isEmpty, isTrue);
    expect(controller.error, isNull);
  });
}
