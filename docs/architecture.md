# 架构说明

## 一句话概括

按 **业务域切分（feature-first）+ 域/数据/表现三层**，状态用 Flutter 内置的 `ChangeNotifier` + `ListenableBuilder`，依赖通过组合根 `AppScope` 下发。没有引入第三方状态管理或 ORM，保证依赖最小、各平台可直接跑。

## 目录

```
lib/
├── main.dart                     # 只做 bootstrap + runApp
├── app/                          # 组合根：装配、主题、依赖容器
│   ├── app_root.dart             # 创建控制器、构建 MaterialApp
│   ├── app_scope.dart            # InheritedWidget 依赖下发
│   ├── bootstrap.dart            # 依赖图（换存储 / 换支付通道只改这里）
│   └── theme/                    # 主题预设、主题状态、主题选择面板
├── core/
│   └── money/money.dart          # Money 值对象（int 分）
└── features/
    ├── ledger/                   # 记账域
    │   ├── domain/               # 实体 + 仓储接口 + 纯函数统计
    │   ├── data/                 # 仓储实现、存储抽象
    │   └── presentation/         # 控制器、页面、组件
    └── billing/                  # 订阅域
        ├── domain/               # 套餐、权益、订阅状态、仓储接口
        ├── data/                 # 商店通道适配器、快照存储、仓储实现
        └── presentation/         # 控制器、付费墙、套餐卡片、PremiumGate
```

## 依赖规则

1. **feature 之间不互相 import**（当前唯一例外见下）。
2. `presentation` 可以依赖本 feature 的 `domain`，**不能**直接依赖 `data`；`data` 实现 `domain` 的接口。
3. `domain` 不 import Flutter 的 UI 库，只有 `@immutable` 用 `flutter/foundation.dart`。
4. 金额一律 `Money`（int 分），禁止用 `double` 参与累加。
5. DTO / JSON 编解码只出现在 `data` 层，UI 只吃 `domain` 实体。
6. 权益判定统一走 `BillingController.has(Entitlement)` + `PremiumGate`，禁止散写 `if (isPremium)`。

> **唯一例外**：`ledger/presentation/pages/statistics_page.dart` 引用了 `billing` 的 `PremiumGate` 和 `Entitlement`，用于给统计页加锁。跨域引用数量一旦变多，应改为由 `app` 层注入「是否解锁」的装饰器。

## 写入顺序：为什么先改内存再落盘

`Dismissible.onDismissed` 要求被删除项**在同一帧内**从组件树消失，否则会触发
`A dismissed Dismissible widget is still part of the tree` 断言。
因此 `LedgerController.remove()` 的顺序是：

1. 内存列表移除 → `notifyListeners()`（UI 立刻刷新）
2. `await repository.deleteById(id)`（异步落盘）
3. 失败则回滚内存并写入 `error`

若先 `await` 落盘再刷新，第 1 步到刷新之间会出现一帧「已消失但仍存在」的状态。

## 状态管理

- 控制器：`LedgerController`、`BillingController`、`ThemeController`，均继承 `ChangeNotifier`
- 下发：`AppScope`（`InheritedWidget`，只读）
- 订阅：页面用 `ListenableBuilder(listenable: ...)` 局部重建，避免整页 setState

规模继续变大（跨页共享状态、依赖链复杂）时可平滑迁移到 Riverpod / Bloc：控制器边界已经清晰，迁移只需替换下发方式。

## 测试

```
test/
├── core/money/                    # 金额解析、格式化、精度
├── features/ledger/domain/        # 汇总与统计纯函数
├── features/ledger/               # 控制器：增删改、撤销、坏数据容错
├── features/billing/              # 购买、取消、失败、恢复、跨实例恢复
├── widget_test.dart               # 页面级：空态、记账流程、付费墙拦截
└── helpers/test_harness.dart      # 内存存储 + 零延迟 Mock 支付
```

命令：

```bash
dart analyze lib test
flutter test
```

## 已知限制与下一步

| 项 | 现状 | 下一步 |
|---|---|---|
| 数据持久化 | 仅内存，重启清空 | 接 `drift`/`sqflite`，替换 `TransactionStorage` 实现 |
| 支付 | Mock 通道 | 实现 `StoreAdapter`，见 `docs/billing.md` |
| 账号体系 | 无 | 游客模式 → 登录后可同步 |
| 多币种 | 仅人民币展示 | `Money` 增加 `Currency` |
| 国际化 | 中文硬编码 | 抽 `flutter_localizations` + arb |
