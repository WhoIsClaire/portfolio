import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/demo_models.dart';
import '../repositories/demo_repository.dart';

typedef ReviewTimerCancellation = void Function();
typedef ReviewScheduler =
    ReviewTimerCancellation Function(
      Duration delay,
      Future<void> Function() callback,
    );

class DemoLoanReviewProvider extends ChangeNotifier {
  DemoLoanReviewProvider({
    required DemoRepository repository,
    int Function(int max)? nextInt,
    ReviewScheduler? schedule,
  }) : _repository = repository,
       _nextInt = nextInt ?? Random().nextInt,
       _schedule = schedule ?? _scheduleTimer;

  final DemoRepository _repository;
  final int Function(int max) _nextInt;
  final ReviewScheduler _schedule;
  final Map<String, _ScheduledReview> _scheduledReviews = {};
  bool _disposed = false;

  Future<List<LoanPlan>> loadLoanPlans() => _repository.loadLoanPlans();

  Future<List<LoanOrder>> loadLoanOrders() => _repository.loadLoanOrders();

  Future<LoanOrder> submitContractSignature({
    required String withdrawOrder,
  }) async {
    if (_disposed) {
      throw StateError('The demo loan review provider has been disposed.');
    }

    final order = await _repository.submitContractSignature(
      withdrawOrder: withdrawOrder,
    );
    if (!_disposed) notifyListeners();
    return order;
  }

  Future<LoanOrder> createLoanOrder({
    required String planId,
    required int amount,
  }) async {
    if (_disposed) {
      throw StateError('The demo loan review provider has been disposed.');
    }

    final order = await _repository.createLoanOrder(
      planId: planId,
      amount: amount,
    );
    if (_disposed) return order;

    _scheduleReview(order);
    if (!_disposed) notifyListeners();
    return order;
  }

  void _scheduleReview(LoanOrder order) {
    if (_disposed ||
        order.checkStatusCode != '0' ||
        _scheduledReviews.containsKey(order.id)) {
      return;
    }

    final scheduledReview = _ScheduledReview();
    _scheduledReviews[order.id] = scheduledReview;
    scheduledReview.cancel = _schedule(
      Duration(seconds: 5 + _nextInt(16)),
      () async {
        if (_disposed ||
            !identical(_scheduledReviews[order.id], scheduledReview)) {
          return;
        }

        _scheduledReviews.remove(order.id);
        await _runReview(order.id);
      },
    );
  }

  Future<void> _runReview(String orderId) async {
    if (_disposed) return;

    final orders = await _repository.loadLoanOrders();
    if (_disposed) return;

    LoanOrder? pendingOrder;
    for (final order in orders) {
      if (order.id == orderId && order.checkStatusCode == '0') {
        pendingOrder = order;
        break;
      }
    }
    if (pendingOrder == null) return;

    final result = _nextInt(100);
    if (result < 60) {
      await _repository.updateLoanReviewStatus(
        orderId: orderId,
        statusCode: '1',
      );
      if (!_disposed) notifyListeners();
      return;
    }

    if (result < 85) {
      _scheduleReview(pendingOrder);
      return;
    }

    await _repository.updateLoanReviewStatus(
      orderId: orderId,
      statusCode: '91',
    );
    if (!_disposed) notifyListeners();
  }

  static ReviewTimerCancellation _scheduleTimer(
    Duration delay,
    Future<void> Function() callback,
  ) {
    final timer = Timer(delay, () => unawaited(callback()));
    return timer.cancel;
  }

  @override
  void dispose() {
    _disposed = true;
    for (final review in _scheduledReviews.values) {
      review.cancel?.call();
    }
    _scheduledReviews.clear();
    super.dispose();
  }
}

class _ScheduledReview {
  ReviewTimerCancellation? cancel;
}
