/// 会员权益。
///
/// UI 侧禁止写 `if (isPro)`，统一用 [Entitlement] 判断，
/// 这样将来做分层套餐（Pro / Max）时只需改一处映射。
enum Entitlement {
  advancedStatistics(
    title: '高级统计',
    description: '分类占比、近 7 天趋势、月度收支对比',
  ),
  premiumThemes(
    title: '会员主题',
    description: '商务蓝 / 珊瑚粉 / 暗夜三套配色',
  );

  const Entitlement({required this.title, required this.description});

  final String title;
  final String description;
}
