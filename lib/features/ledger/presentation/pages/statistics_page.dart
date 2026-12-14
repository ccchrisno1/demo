import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../app/app_scope.dart';
import '../../../billing/domain/entities/entitlement.dart';
import '../../../billing/presentation/widgets/premium_gate.dart';
import '../../domain/entities/ledger_statistics.dart';
import '../../domain/entities/ledger_summary.dart';
import '../../domain/entities/transaction.dart';

/// 统计报表：会员权益，由 [PremiumGate] 做解锁判定。
class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(
      builder: (BuildContext context) => const StatisticsPage(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ledger = AppScope.of(context).ledger;
    return Scaffold(
      appBar: AppBar(title: const Text('统计报表')),
      body: PremiumGate(
        entitlement: Entitlement.advancedStatistics,
        child: ListenableBuilder(
          listenable: ledger,
          builder: (BuildContext context, Widget? _) => _StatisticsBody(
            transactions: ledger.transactions,
          ),
        ),
      ),
    );
  }
}

class _StatisticsBody extends StatelessWidget {
  const _StatisticsBody({required this.transactions});

  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monthTransactions = transactions
        .where((Transaction item) => item.date.year == now.year && item.date.month == now.month)
        .toList(growable: false);
    final summary = LedgerSummary.from(monthTransactions);
    final categoryTotals = LedgerStatistics.byCategory(
      monthTransactions,
      type: TransactionType.expense,
    );
    final dailyTotals = LedgerStatistics.recentDays(
      transactions,
      end: now,
      days: 7,
      type: TransactionType.expense,
    );
    final maxCategoryCents = categoryTotals.isEmpty ? 0 : categoryTotals.first.total.cents;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: <Widget>[
        _MonthSummary(
          summary: summary,
          label: DateFormat('yyyy 年 MM 月').format(now),
        ),
        const SizedBox(height: 24),
        const _SectionTitle(title: '支出分类占比', trailing: '本月'),
        const SizedBox(height: 8),
        if (categoryTotals.isEmpty)
          const _EmptyHint(text: '本月还没有支出记录')
        else
          for (final CategoryTotal item in categoryTotals)
            _CategoryBarRow(item: item, maxCents: maxCategoryCents),
        const SizedBox(height: 24),
        const _SectionTitle(title: '近 7 天支出', trailing: '不含收入'),
        const SizedBox(height: 8),
        _DailyBars(items: dailyTotals),
      ],
    );
  }
}

class _MonthSummary extends StatelessWidget {
  const _MonthSummary({required this.summary, required this.label});

  final LedgerSummary summary;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: TextStyle(color: scheme.outline, fontSize: 12)),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              _metric('收入', summary.income.format(), scheme.primary),
              _metric('支出', summary.expense.format(), scheme.error),
              _metric(
                '结余',
                summary.balance.format(),
                summary.balance.isNegative ? scheme.error : scheme.onSurface,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metric(String label, String value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: TextStyle(color: color.withValues(alpha: 0.7), fontSize: 11)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBarRow extends StatelessWidget {
  const _CategoryBarRow({required this.item, required this.maxCents});

  final CategoryTotal item;
  final int maxCents;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ratio = maxCents <= 0 ? 0.0 : item.total.cents / maxCents;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(item.category, style: const TextStyle(fontSize: 13)),
              const Spacer(),
              Text(
                item.total.format(),
                style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}

class _DailyBars extends StatelessWidget {
  const _DailyBars({required this.items});

  final List<DailyTotal> items;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    var maxCents = 0;
    for (final DailyTotal item in items) {
      if (item.total.cents > maxCents) maxCents = item.total.cents;
    }
    return SizedBox(
      height: 168,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          for (final DailyTotal item in items)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        item.total.isZero ? '' : item.total.amountText,
                        style: TextStyle(fontSize: 9, color: scheme.outline),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: maxCents == 0
                          ? 4
                          : 4 + (item.total.cents / maxCents) * 100,
                      decoration: BoxDecoration(
                        color: item.total.isZero
                            ? scheme.surfaceContainerHighest
                            : scheme.primary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DateFormat('MM-dd').format(item.day),
                      style: TextStyle(fontSize: 9, color: scheme.outline),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: <Widget>[
        Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        if (trailing != null) ...<Widget>[
          const Spacer(),
          Text(trailing!, style: TextStyle(fontSize: 11, color: scheme.outline)),
        ],
      ],
    );
  }
}

class _EmptyHint extends StatelessWidget {
  const _EmptyHint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: TextStyle(color: scheme.outline, fontSize: 12)),
    );
  }
}
