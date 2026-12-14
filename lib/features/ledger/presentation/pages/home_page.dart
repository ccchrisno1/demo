import 'package:material_ui/material_ui.dart';

import '../../../../app/app_scope.dart';
import '../../../../app/theme/theme_picker_sheet.dart';
import '../../../billing/presentation/pages/paywall_page.dart';
import '../../domain/entities/transaction.dart';
import '../controllers/ledger_controller.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/balance_card.dart';
import '../widgets/empty_ledger_view.dart';
import '../widgets/transaction_tile.dart';
import 'statistics_page.dart';

enum _HomeMenuAction { statistics, theme }

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[scope.ledger, scope.billing]),
      builder: (BuildContext context, Widget? child) {
        final ledger = scope.ledger;
        final billing = scope.billing;
        return Scaffold(
          appBar: AppBar(
            title: const Text('简易记账'),
            centerTitle: true,
            actions: <Widget>[
              IconButton(
                tooltip: '会员中心',
                onPressed: () => Navigator.of(context).push(PaywallPage.route()),
                icon: Icon(
                  billing.isPremium
                      ? Icons.workspace_premium
                      : Icons.workspace_premium_outlined,
                ),
              ),
              PopupMenuButton<_HomeMenuAction>(
                tooltip: '更多',
                onSelected: (_HomeMenuAction action) => _handleMenu(context, action),
                itemBuilder: (BuildContext context) => const <PopupMenuEntry<_HomeMenuAction>>[
                  PopupMenuItem<_HomeMenuAction>(
                    value: _HomeMenuAction.statistics,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.insights_outlined),
                      title: Text('统计报表'),
                    ),
                  ),
                  PopupMenuItem<_HomeMenuAction>(
                    value: _HomeMenuAction.theme,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.palette_outlined),
                      title: Text('外观主题'),
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: Column(
            children: <Widget>[
              BalanceCard(summary: ledger.summary),
              if (ledger.error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    ledger.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                ),
              Expanded(child: _buildList(context, ledger)),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addTransaction(context),
            icon: const Icon(Icons.add),
            label: const Text('记一笔'),
          ),
        );
      },
    );
  }

  Widget _buildList(BuildContext context, LedgerController ledger) {
    if (ledger.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (ledger.isEmpty) {
      return const EmptyLedgerView();
    }
    final items = ledger.transactions;
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: items.length,
      separatorBuilder: (BuildContext context, int index) => const Divider(height: 1, indent: 72),
      itemBuilder: (BuildContext context, int index) {
        final transaction = items[index];
        return TransactionTile(
          transaction: transaction,
          onDismissed: () => _removeTransaction(context, transaction),
        );
      },
    );
  }

  Future<void> _addTransaction(BuildContext context) async {
    // 先取到控制器，避免 await 之后再碰 context。
    final ledger = AppScope.of(context).ledger;
    final draft = await showAddTransactionSheet(context);
    if (draft == null) return;
    await ledger.add(
      money: draft.money,
      category: draft.category,
      type: draft.type,
      note: draft.note,
      date: draft.date,
    );
  }

  Future<void> _removeTransaction(BuildContext context, Transaction transaction) async {
    final ledger = AppScope.of(context).ledger;
    final messenger = ScaffoldMessenger.of(context);
    await ledger.remove(transaction.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('已删除「${transaction.category}」'),
          action: SnackBarAction(
            label: '撤销',
            onPressed: () => ledger.undoRemove(),
          ),
        ),
      );
  }

  void _handleMenu(BuildContext context, _HomeMenuAction action) {
    if (action == _HomeMenuAction.statistics) {
      Navigator.of(context).push(StatisticsPage.route());
    } else {
      showThemePickerSheet(context);
    }
  }
}
