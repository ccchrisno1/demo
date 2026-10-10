import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '简易记账',
      theme: ThemeData(primarySwatch: Colors.teal, useMaterial3: true),
      home: const HomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

/// 账单模型
class Record {
  final String id;
  final double amount;
  final String category;
  final String note;
  final DateTime date;
  final bool isIncome;

  Record({
    required this.id,
    required this.amount,
    required this.category,
    required this.note,
    required this.date,
    required this.isIncome,
  });
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Record> _records = [];
  final List<String> _categories = ['餐饮', '交通', '购物', '娱乐', '工资', '奖金', '其他'];

  /// 计算总余额
  double get _balance {
    double total = 0;
    for (var r in _records) {
      total += r.isIncome ? r.amount : -r.amount;
    }
    return total;
  }

  /// 计算总支出
  double get _totalExpense {
    return _records
        .where((r) => !r.isIncome)
        .fold(0.0, (sum, r) => sum + r.amount);
  }

  /// 计算总收入
  double get _totalIncome {
    return _records
        .where((r) => r.isIncome)
        .fold(0.0, (sum, r) => sum + r.amount);
  }

  /// 打开添加账单弹窗
  void _showAddDialog() {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    String selectedCategory = _categories.first;
    bool isIncome = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('添加账单'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 收入/支出切换
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('支出')),
                    ButtonSegment(value: true, label: Text('收入')),
                  ],
                  selected: {isIncome},
                  onSelectionChanged: (v) {
                    setDialogState(() => isIncome = v.first);
                  },
                ),
                const SizedBox(height: 12),
                // 金额输入
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: '金额',
                    prefixText: '¥ ',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                // 分类选择
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: '分类',
                    border: OutlineInputBorder(),
                  ),
                  items: _categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setDialogState(
                    () => selectedCategory = v ?? selectedCategory,
                  ),
                ),
                const SizedBox(height: 12),
                // 备注
                TextField(
                  controller: noteController,
                  decoration: const InputDecoration(
                    labelText: '备注（可选）',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text);
                if (amount == null || amount <= 0) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text('请输入有效金额')));
                  return;
                }
                setState(() {
                  _records.insert(
                    0,
                    Record(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      amount: amount,
                      category: selectedCategory,
                      note: noteController.text,
                      date: DateTime.now(),
                      isIncome: isIncome,
                    ),
                  );
                });
                Navigator.pop(ctx);
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('简易记账'), centerTitle: true),
      body: Column(
        children: [
          // 顶部统计卡片
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _balance >= 0
                    ? [Colors.teal.shade400, Colors.teal.shade600]
                    : [Colors.red.shade400, Colors.red.shade600],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                const Text(
                  '总余额',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 4),
                Text(
                  '¥ ${_balance.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _statItem('收入', _totalIncome, Colors.white),
                    _statItem('支出', _totalExpense, Colors.white),
                  ],
                ),
              ],
            ),
          ),

          // 账单列表
          Expanded(
            child: _records.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.receipt_long, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          '暂无账单，点击右下角添加',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _records.length,
                    itemBuilder: (ctx, i) {
                      final r = _records[i];
                      return Dismissible(
                        key: Key(r.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) =>
                            setState(() => _records.removeAt(i)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: r.isIncome
                                ? Colors.green.shade100
                                : Colors.red.shade100,
                            child: Icon(
                              r.isIncome
                                  ? Icons.arrow_downward
                                  : Icons.arrow_upward,
                              color: r.isIncome ? Colors.green : Colors.red,
                            ),
                          ),
                          title: Text(r.category),
                          subtitle: Text(
                            r.note.isEmpty
                                ? DateFormat('MM-dd HH:mm').format(r.date)
                                : '${r.note}  ·  ${DateFormat('MM-dd HH:mm').format(r.date)}',
                          ),
                          trailing: Text(
                            '${r.isIncome ? '+' : '-'}¥ ${r.amount.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: r.isIncome ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _statItem(String label, double value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(color: color.withValues(alpha: 0.8), fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          '¥ ${value.toStringAsFixed(2)}',
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
