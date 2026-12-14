import 'package:material_ui/material_ui.dart';

/// 一套配色方案。
@immutable
class ThemePreset {
  const ThemePreset({
    required this.id,
    required this.name,
    required this.seed,
    this.brightness = Brightness.light,
    this.premiumOnly = false,
  });

  final String id;
  final String name;
  final Color seed;
  final Brightness brightness;

  /// true 表示仅会员可用（对应 Entitlement.premiumThemes）。
  final bool premiumOnly;
}

abstract final class AppTheme {
  static const List<ThemePreset> presets = <ThemePreset>[
    ThemePreset(id: 'teal', name: '青绿（默认）', seed: Color(0xFF00897B)),
    ThemePreset(id: 'indigo', name: '商务蓝', seed: Color(0xFF3F51B5), premiumOnly: true),
    ThemePreset(id: 'rose', name: '珊瑚粉', seed: Color(0xFFD81B60), premiumOnly: true),
    ThemePreset(
      id: 'midnight',
      name: '暗夜',
      seed: Color(0xFF26A69A),
      brightness: Brightness.dark,
      premiumOnly: true,
    ),
  ];

  static const String defaultPresetId = 'teal';

  static ThemePreset get defaultPreset => presets.first;

  static ThemePreset byId(String id) {
    for (final preset in presets) {
      if (preset.id == id) return preset;
    }
    return defaultPreset;
  }

  static ThemeData themeFor(ThemePreset preset) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: preset.seed,
        brightness: preset.brightness,
      ),
    );
  }
}
