import 'package:flutter/foundation.dart';

import 'app_theme.dart';

/// 外观主题状态。
///
/// 会员专属主题在 `app_root.dart` 里做了兜底：订阅失效会自动回落到默认主题。
class ThemeController extends ChangeNotifier {
  ThemeController({String? presetId}) : _presetId = presetId ?? AppTheme.defaultPresetId;

  String _presetId;

  String get presetId => _presetId;

  ThemePreset get preset => AppTheme.byId(_presetId);

  void select(ThemePreset next) {
    if (_presetId == next.id) return;
    _presetId = next.id;
    notifyListeners();
  }

  void selectById(String id) => select(AppTheme.byId(id));

  void reset() => select(AppTheme.defaultPreset);
}
