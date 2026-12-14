# 订阅与付费设计

## 商业模式

**基础记账永久免费 + 会员订阅增值**。这是记账品类的通行做法（参考鲨鱼记账 ¥15/月、¥119/年；挖财 ¥6~25/月；团团记账 ¥18/月）。

免费部分必须足够用：记账、分类、备注、删除撤销、余额与收支汇总。
一旦把「记账」本身关进付费墙，商店评分和留存会立刻恶化。

## 套餐与 SKU

| 档位 | `PlanId` | 商品 ID | 展示价 | 周期 |
|---|---|---|---|---|
| 月度会员 | `monthly` | `demo.pro.monthly` | ¥18 | 30 天，自动续订 |
| 年度会员 | `yearly` | `demo.pro.yearly` | ¥128 | 365 天，自动续订 |
| 终身会员 | `lifetime` | `demo.pro.lifetime` | ¥298 | 买断，永不过期 |

定义在 `lib/features/billing/domain/entities/subscription_plan.dart` 的 `PlanCatalog`。
**商品 ID 必须与 App Store Connect / Google Play Console / 国内渠道后台完全一致**，否则购买会返回空商品。

> `priceText` 只是兜底展示值。接入真实商店后必须用 SKU 返回的本地化价格覆盖（不同地区、汇率、税率都不同），否则会出现「页面写 ¥128、实际扣 $19.99」的投诉。

## 权益模型

```dart
enum Entitlement { advancedStatistics, premiumThemes }
```

- `advancedStatistics` → 统计报表页（分类占比、近 7 天趋势）
- `premiumThemes` → 商务蓝 / 珊瑚粉 / 暗夜三套主题

当前 `BillingController.has()` 对任何权益都返回 `isPremium`。**要做分层套餐（Pro / Max）时，只改这一处**：建立 `PlanId → Set<Entitlement>` 的映射表即可，UI 无需改动。

UI 侧一律用 `PremiumGate(entitlement: ..., child: ...)` 包裹，禁止散写 `if (isPro)`。

## 购买流程

```
用户点击「立即开通」
  └─> BillingController.purchase(planId)
        └─> BillingRepository.purchase()
              ├─> StoreAdapter.purchase(productId)      # 商店支付
              └─> 成功后写权益快照（真实场景：先服务端校验收据）
                    └─> notifyListeners() → 付费墙切换为「已开通」
```

异常分支已覆盖：`cancelled`（用户取消）、`pending`（处理中，提示稍后恢复）、`failed`（失败，展示原因）。
另提供「恢复购买」，应对换机、重装、清数据——**这是 App Store 审核的硬性要求，必须提供**。

## 当前实现：Mock 通道

`MockStoreAdapter` 不联网、不扣款，仅模拟延迟与成功/失败/取消，用于本地开发与自动化测试。
`bootstrap()` 里注册的就是它。

## 接入真实支付

1. 加依赖：`in_app_purchase`（官方插件，封装 StoreKit 2 / Google Play Billing）。
2. 新建 `lib/features/billing/data/stores/in_app_purchase_adapter.dart`，实现 `StoreAdapter` 三个成员：
   - `purchase(productId)`：`queryProductDetails` → `buyConsumable/buyNonConsumable`（订阅用 `buyNonConsumable` 语义）→ 监听 `purchaseStream` 拿到 `PurchaseDetails`
   - `restorePurchases()`：`restorePurchases()` 后从 `purchaseStream` 收集已恢复的商品 ID
   - `displayName`
3. 把 `bootstrap()` 里的 `MockStoreAdapter()` 换掉，其余代码零改动。
4. **服务端**：新增收据校验接口，客户端拿到 `serverVerificationData` 后提交，以服务端返回的权益为准落盘；同时接收 App Store Server Notifications V2 / Google Play RTDN，处理续订、退款、掉单。**客户端本地判定不可信**，改包即可绕过。
5. 商店后台配置：
   - App Store Connect：创建订阅组与三个自动续订商品 + 一个非消耗型买断商品，填写本地化价格与审核截图
   - Google Play Console：创建订阅基础计划 + 优惠，配置 `demo.pro.*` 商品 ID
   - 国内渠道（华为/小米/OPPO/vivo）：各渠道支付 SDK 差异大，单独实现一个 `StoreAdapter`

## 合规要点

- **iOS 数字服务订阅必须走 Apple IAP**，不能引导用户去站外支付（外部链接需申请对应 entitlement）。
- 中国区 App Store 佣金：自 **2026-03-15** 起标准佣金 30% → **25%**，小企业计划及「订阅满一年后的自动续费」15% → **12%**（[Apple 公告](https://developer.apple.com/news?id=dadukodv)）。
- **Google Play**：2026 年起服务费拆分为「基础服务费 + 支付处理费」，订阅费率分地区约 15%~25%，并开放第三方支付（[费率说明](https://support.google.com/googleplay/android-developer/answer/112622)）。
- **自动续费**：必须明示价格、周期、试用规则，提供随时取消入口；国内对「连续包月」的告知与取消路径有明确监管要求。
- **退款**：由商店处理，App 内不可自行退款；需在服务端处理退款通知并回收权益。
- **数据合规**：财务数据属个人敏感信息，需隐私政策、可注销账号、可导出数据；云同步服务需 ICP 备案。

## 上架前自测清单

- [ ] 购买成功 → 权益立即生效，重启 App 仍生效
- [ ] 用户取消支付 → 权益不变，无报错弹窗
- [ ] 支付失败 → 展示可读原因，可重试
- [ ] 换机 / 重装 → 「恢复购买」能找回权益
- [ ] 订阅到期 → 权益自动失效，会员主题回落默认主题
- [ ] 会员主题在订阅失效后自动回退（已在 `app_root.dart` 兜底）
- [ ] 付费墙文案与实际 SKU 价格一致（本地化价格）
- [ ] 隐私政策 / 服务条款链接可点开
