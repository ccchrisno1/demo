# 简易记账（demo）

一个极简的 Flutter 记账 App：**基础记账永久免费 + 会员订阅**，用于演示「免费功能 + 付费墙」的完整落地方式（不含真实扣款）。

## 功能

**免费**

- 记一笔：收入 / 支出、内置分类、备注、可选日期
- 列表：按时间倒序，左滑删除，可撤销
- 汇总：总余额（为负时卡片变红）、总收入、总支出

**会员**

- 统计报表：本月收支、支出分类占比、近 7 天趋势
- 会员主题：商务蓝 / 珊瑚粉 / 暗夜，订阅失效自动回落默认主题

**订阅体系**

- 三档套餐：月付 ¥18 / 年付 ¥128 / 买断 ¥298
- `PremiumGate` 付费墙、恢复购买、权益快照持久化、Mock 支付通道（不扣款）

## 运行

```bash
flutter pub get
flutter run
```

## 验证

```bash
dart analyze lib test   # No issues found
flutter test            # 25 个测试全部通过
```

## 目录

```
lib/
├── main.dart
├── app/                  # 组合根：bootstrap、AppScope、主题
├── core/money/           # Money 值对象（int 分，规避浮点误差）
└── features/
    ├── ledger/           # 记账域：domain / data / presentation
    └── billing/          # 订阅域：套餐、权益、商店适配器、付费墙
test/                     # 与 lib 镜像的 25 个测试
docs/                     # 架构说明、订阅接入文档
```

## 说明

- 数据**仅存内存，重启清空**；接持久化只需替换 `TransactionStorage` 实现，其余代码不动。
- 支付是 Mock 通道，接入 App Store / Google Play 见 [docs/billing.md](docs/billing.md)。
- 分层与依赖规则见 [docs/architecture.md](docs/architecture.md)。
- 新增会员权益：在 `Entitlement` 加枚举值，再用 `PremiumGate` 包裹对应入口即可。