import 'package:material_ui/material_ui.dart';

import '../../../../core/money/money.dart';
import '../../domain/entities/ledger_summary.dart';

/// 顶部余额卡：总余额 + 收入 / 支出小计。
class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.summary});

  final LedgerSummary summary;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final negative = summary.balance.isNegative;
    final base = negative ? scheme.error : scheme.primary;
    final foreground = negative ? scheme.onError : scheme.onPrimary;
    final gradientStart = Color.lerp(base, Colors.black, 0.18) ?? base;
    final gradientEnd = Color.lerp(base, Colors.white, 0.06) ?? base;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[gradientStart, gradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '总余额',
            style: TextStyle(color: foreground.withValues(alpha: 0.85), fontSize: 13),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              summary.balance.format(),
              style: TextStyle(
                color: foreground,
                fontSize: 34,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: <Widget>[
              Expanded(
                child: _StatItem(label: '收入', value: summary.income, foreground: foreground),
              ),
              Container(
                width: 1,
                height: 28,
                color: foreground.withValues(alpha: 0.25),
              ),
              Expanded(
                child: _StatItem(label: '支出', value: summary.expense, foreground: foreground),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.foreground,
  });

  final String label;
  final Money value;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(color: foreground.withValues(alpha: 0.8), fontSize: 12),
        ),
        const SizedBox(height: 2),
        Text(
          value.format(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: foreground, fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ],
    );
  }
}
