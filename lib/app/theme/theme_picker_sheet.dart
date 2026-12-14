import 'package:material_ui/material_ui.dart';

import '../../features/billing/presentation/pages/paywall_page.dart';
import '../app_scope.dart';
import 'app_theme.dart';

Future<void> showThemePickerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (BuildContext sheetContext) => const _ThemePickerSheet(),
  );
}

class _ThemePickerSheet extends StatelessWidget {
  const _ThemePickerSheet();

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[scope.billing, scope.theme]),
      builder: (BuildContext context, Widget? _) {
        final scheme = Theme.of(context).colorScheme;
        final isPremium = scope.billing.isPremium;
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Row(
                  children: <Widget>[
                    Text('外观主题', style: Theme.of(context).textTheme.titleMedium),
                    const Spacer(),
                    if (!isPremium)
                      Text(
                        '3 套会员主题',
                        style: TextStyle(fontSize: 11, color: scheme.outline),
                      ),
                  ],
                ),
              ),
              for (final preset in AppTheme.presets)
                ListTile(
                  leading: CircleAvatar(radius: 14, backgroundColor: preset.seed),
                  title: Text(preset.name),
                  subtitle: preset.premiumOnly ? const Text('会员专属') : null,
                  trailing: _trailing(context, preset, isPremium, scope),
                  onTap: () => _select(context, preset, isPremium, scope),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _trailing(
    BuildContext context,
    ThemePreset preset,
    bool isPremium,
    AppScope scope,
  ) {
    final scheme = Theme.of(context).colorScheme;
    if (preset.premiumOnly && !isPremium) {
      return Icon(Icons.lock_outline, size: 18, color: scheme.outline);
    }
    if (scope.theme.presetId == preset.id) {
      return Icon(Icons.check, color: scheme.primary);
    }
    return const SizedBox.shrink();
  }

  Future<void> _select(
    BuildContext context,
    ThemePreset preset,
    bool isPremium,
    AppScope scope,
  ) async {
    if (preset.premiumOnly && !isPremium) {
      final navigator = Navigator.of(context);
      navigator.pop();
      await navigator.push(PaywallPage.route());
      return;
    }
    scope.theme.select(preset);
    Navigator.of(context).pop();
  }
}
