import 'package:material_ui/material_ui.dart';

class EmptyLedgerView extends StatelessWidget {
  const EmptyLedgerView({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(Icons.receipt_long_outlined, size: 64, color: scheme.outline),
          const SizedBox(height: 16),
          Text(
            '还没有记录，点右下角记一笔',
            style: TextStyle(color: scheme.outline),
          ),
        ],
      ),
    );
  }
}
