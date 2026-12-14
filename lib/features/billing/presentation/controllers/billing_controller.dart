import 'package:flutter/foundation.dart';

import '../../domain/entities/entitlement.dart';
import '../../domain/entities/subscription_plan.dart';
import '../../domain/entities/subscription_status.dart';
import '../../domain/repositories/billing_repository.dart';

/// 订阅状态与购买流程的状态机。
class BillingController extends ChangeNotifier {
  BillingController(this._repository);

  final BillingRepository _repository;

  SubscriptionStatus _status = const SubscriptionStatus.free();
  List<SubscriptionPlan> _plans = PlanCatalog.all;
  bool _isLoading = true;
  bool _isBusy = false;
  String? _error;

  SubscriptionStatus get status => _status;
  List<SubscriptionPlan> get plans => _plans;
  bool get isLoading => _isLoading;

  /// 正在与商店交互（购买 / 恢复），用于锁按钮和转圈。
  bool get isBusy => _isBusy;
  String? get error => _error;

  bool get isPremium => _status.isActive;

  bool has(Entitlement entitlement) => isPremium;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    try {
      _plans = await _repository.loadPlans();
      _status = await _repository.loadStatus();
      _error = null;
    } catch (exception) {
      _error = '订阅状态读取失败：$exception';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> purchase(PlanId planId) {
    return _run(() => _repository.purchase(planId));
  }

  Future<bool> restore() {
    return _run(_repository.restore);
  }

  Future<void> debugReset() async {
    await _repository.debugReset();
    await load();
  }

  Future<bool> _run(Future<PurchaseResult> Function() action) async {
    if (_isBusy) return false;
    _isBusy = true;
    _error = null;
    notifyListeners();
    try {
      final result = await action();
      _status = result.status;
      if (!result.success) {
        _error = result.message;
      }
      return result.success;
    } catch (exception) {
      _error = '购买流程异常：$exception';
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }
}
