import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../core/money/money.dart';
import '../../domain/entities/categories.dart';
import '../../domain/entities/transaction.dart';

/// 表单返回的草稿：不含 id，由 LedgerController 负责生成并落库。
class TransactionDraft {
  const TransactionDraft({
    required this.money,
    required this.category,
    required this.type,
    required this.note,
    required this.date,
  });

  final Money money;
  final String category;
  final TransactionType type;
  final String note;
  final DateTime date;
}

/// 弹出「记一笔」表单；用户取消时返回 null。
Future<TransactionDraft?> showAddTransactionSheet(BuildContext context) {
  return showModalBottomSheet<TransactionDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (BuildContext sheetContext) => const _AddTransactionSheet(),
  );
}

class _AddTransactionSheet extends StatefulWidget {
  const _AddTransactionSheet();

  @override
  State<_AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<_AddTransactionSheet> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  TransactionType _type = TransactionType.expense;
  String _category = Categories.firstOf(TransactionType.expense);
  DateTime _date = DateTime.now();
  String? _error;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = Money.tryParse(_amountController.text);
    if (amount == null || !amount.isPositive) {
      setState(() => _error = '请输入有效金额（最多两位小数）');
      return;
    }
    Navigator.of(context).pop(
      TransactionDraft(
        money: amount,
        category: _category,
        type: _type,
        note: _noteController.text,
        date: _date,
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (picked == null) return;
    setState(() {
      _date = DateTime(picked.year, picked.month, picked.day, _date.hour, _date.minute);
    });
  }

  void _changeType(TransactionType type) {
    setState(() {
      _type = type;
      _category = Categories.ensureInType(_category, type);
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text('记一笔', style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            Center(
              child: SegmentedButton<TransactionType>(
                segments: const <ButtonSegment<TransactionType>>[
                  ButtonSegment<TransactionType>(
                    value: TransactionType.expense,
                    label: Text('支出'),
                    icon: Icon(Icons.north_east),
                  ),
                  ButtonSegment<TransactionType>(
                    value: TransactionType.income,
                    label: Text('收入'),
                    icon: Icon(Icons.south_west),
                  ),
                ],
                selected: <TransactionType>{_type},
                showSelectedIcon: false,
                onSelectionChanged: (Set<TransactionType> selection) => _changeType(selection.first),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              decoration: const InputDecoration(
                labelText: '金额',
                prefixText: '¥ ',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _submit(),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: scheme.error, fontSize: 12)),
            ],
            const SizedBox(height: 16),
            Text('分类', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (final category in Categories.forType(_type))
                  ChoiceChip(
                    label: Text(category),
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Icon(Icons.event_outlined, size: 18, color: scheme.outline),
                const SizedBox(width: 8),
                Text(
                  DateFormat('yyyy-MM-dd').format(_date),
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _pickDate,
                  child: const Text('修改日期'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            TextField(
              controller: _noteController,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: '备注（可选）',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('取消'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _submit,
                    child: const Text('保存'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
