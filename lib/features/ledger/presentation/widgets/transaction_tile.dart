import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/transaction.dart';

/// 单条账单。左滑删除由外层传入 [onDismissed] 处理。
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    required this.onDismissed,
  });

  final Transaction transaction;
  final VoidCallback onDismissed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final income = transaction.isIncome;
    final accent = income ? scheme.primary : scheme.error;
    final avatarBackground = income ? scheme.primaryContainer : scheme.errorContainer;

    return Dismissible(
      key: ValueKey<String>(transaction.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: scheme.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(Icons.delete_outline, color: scheme.onError),
      ),
      onDismissed: (_) => onDismissed(),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: avatarBackground,
          child: Icon(
            income ? Icons.south_west : Icons.north_east,
            color: accent,
            size: 20,
          ),
        ),
        title: Text(transaction.category),
        subtitle: Text(_subtitle(), maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Text(
          transaction.signedMoney.format(showSign: true),
          style: TextStyle(color: accent, fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
    );
  }

  String _subtitle() {
    final time = DateFormat('MM-dd HH:mm').format(transaction.date);
    if (transaction.note.isEmpty) return time;
    return '${transaction.note} · $time';
  }
}
