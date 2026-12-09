import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:test7/models/demo_models.dart';
import 'package:test7/providers/demo_loan_review_provider.dart';
import 'package:test7/repositories/demo_repository.dart';

void main() {
  group('DemoLoanReviewProvider', () {
    test(
      'uses the 5-second minimum delay and approves at the 60% boundary',
      () async {
        final scheduler = _ManualScheduler();
        final random = _ScriptedRandom([0, 59]);
        final repository = _emptyRepository();
        final provider = DemoLoanReviewProvider(
          repository: repository,
          nextInt: random.nextInt,
          schedule: scheduler.schedule,
        );

        final createdOrder = await provider.createLoanOrder(
          planId: 'flexible-demo',
          amount: 10000,
        );

        expect(scheduler.pendingCount, 1);
        expect(scheduler.nextDelay, const Duration(seconds: 5));
        expect(createdOrder.checkStatusCode, '0');
        await scheduler.fireNext();

        final reviewedOrder = (await repository.loadLoanOrders()).single;
        expect(reviewedOrder.checkStatusCode, '1');
        expect(reviewedOrder.contractStatusCode, '0');
        expect(await repository.loadRepaymentOrders(), isEmpty);
        expect(scheduler.pendingCount, 0);
        provider.dispose();
      },
    );

    test(
      'uses the 20-second maximum delay and rejects at the 15% boundary',
      () async {
        final scheduler = _ManualScheduler();
        final random = _ScriptedRandom([15, 85]);
        final repository = _emptyRepository();
        final provider = DemoLoanReviewProvider(
          repository: repository,
          nextInt: random.nextInt,
          schedule: scheduler.schedule,
        );

        final order = await provider.createLoanOrder(
          planId: 'flexible-demo',
          amount: 10000,
        );
        expect(scheduler.nextDelay, const Duration(seconds: 20));
        await scheduler.fireNext();

        final rejectedOrder = (await repository.loadLoanOrders()).single;
        expect(rejectedOrder.id, order.id);
        expect(rejectedOrder.checkStatusCode, '91');
        expect(rejectedOrder.contractStatusCode, '0');
        expect(scheduler.pendingCount, 0);
        provider.dispose();
      },
    );

    test(
      'keeps pending orders at status 0 and reschedules each review attempt',
      () async {
        final scheduler = _ManualScheduler();
        final random = _ScriptedRandom([0, 60, 15, 84, 0, 99]);
        final repository = _emptyRepository();
        final provider = DemoLoanReviewProvider(
          repository: repository,
          nextInt: random.nextInt,
          schedule: scheduler.schedule,
        );
        final order = await provider.createLoanOrder(
          planId: 'flexible-demo',
          amount: 10000,
        );

        await scheduler.fireNext();
        expect((await repository.loadLoanOrders()).single.checkStatusCode, '0');
        expect(scheduler.pendingCount, 1);
        expect(scheduler.nextDelay, const Duration(seconds: 20));

        await scheduler.fireNext();
        expect((await repository.loadLoanOrders()).single.checkStatusCode, '0');
        expect(scheduler.pendingCount, 1);
        expect(scheduler.nextDelay, const Duration(seconds: 5));

        await scheduler.fireNext();
        final rejectedOrder = (await repository.loadLoanOrders()).single;
        expect(rejectedOrder.id, order.id);
        expect(rejectedOrder.checkStatusCode, '91');
        expect(scheduler.pendingCount, 0);
        provider.dispose();
      },
    );

    test(
      'ignores duplicate callbacks while a pending review has one retry timer',
      () async {
        final scheduler = _ManualScheduler();
        final random = _ScriptedRandom([0, 60, 15, 85]);
        final repository = _emptyRepository();
        final provider = DemoLoanReviewProvider(
          repository: repository,
          nextInt: random.nextInt,
          schedule: scheduler.schedule,
        );
        await provider.createLoanOrder(planId: 'flexible-demo', amount: 10000);
        final firstTask = scheduler.tasks.single;

        await scheduler.fireTask(firstTask);
        expect(scheduler.pendingCount, 1);
        expect(scheduler.nextDelay, const Duration(seconds: 20));
        expect(random.remaining, 1);

        await firstTask.callback();
        expect((await repository.loadLoanOrders()).single.checkStatusCode, '0');
        expect(scheduler.pendingCount, 1);
        expect(random.remaining, 1);

        await scheduler.fireNext();
        expect(
          (await repository.loadLoanOrders()).single.checkStatusCode,
          '91',
        );
        expect(scheduler.pendingCount, 0);
        provider.dispose();
      },
    );

    test(
      'does not schedule duplicate simulations for one active application',
      () async {
        final scheduler = _ManualScheduler();
        final random = _ScriptedRandom([3]);
        final repository = _emptyRepository();
        final provider = DemoLoanReviewProvider(
          repository: repository,
          nextInt: random.nextInt,
          schedule: scheduler.schedule,
        );

        await provider.createLoanOrder(planId: 'flexible-demo', amount: 10000);
        await expectLater(
          provider.createLoanOrder(planId: 'flexible-demo', amount: 10000),
          throwsA(isA<StateError>()),
        );

        expect(scheduler.pendingCount, 1);
        expect(random.remaining, 0);
        expect(await repository.loadLoanOrders(), hasLength(1));
        provider.dispose();
      },
    );

    test(
      'keeps a created order but skips scheduling and notification if disposed during creation',
      () async {
        final scheduler = _ManualScheduler();
        final random = _ScriptedRandom([0]);
        final repository = _emptyRepository();
        final provider = DemoLoanReviewProvider(
          repository: repository,
          nextInt: random.nextInt,
          schedule: scheduler.schedule,
        );
        var notifications = 0;
        provider.addListener(() => notifications++);

        final creation = provider.createLoanOrder(
          planId: 'flexible-demo',
          amount: 10000,
        );
        provider.dispose();
        final order = await creation;

        expect(order.checkStatusCode, '0');
        expect(await repository.loadLoanOrders(), hasLength(1));
        expect(
          (await repository.loadLoanPlans()).single.hasActiveOrder,
          isTrue,
        );
        expect(scheduler.pendingCount, 0);
        expect(random.remaining, 1);
        expect(notifications, 0);
      },
    );

    testWidgets(
      'keeps the same provider and scheduled review across route navigation',
      (tester) async {
        final scheduler = _ManualScheduler();
        final random = _ScriptedRandom([15, 0]);
        final repository = _emptyRepository();
        final provider = DemoLoanReviewProvider(
          repository: repository,
          nextInt: random.nextInt,
          schedule: scheduler.schedule,
        );
        DemoLoanReviewProvider? firstRouteProvider;
        DemoLoanReviewProvider? secondRouteProvider;

        await testerPumpProviderRoutes(
          tester: tester,
          provider: provider,
          onFirstRoute: (value) => firstRouteProvider = value,
          onSecondRoute: (value) => secondRouteProvider = value,
        );
        await provider.createLoanOrder(planId: 'flexible-demo', amount: 10000);
        await tester.tap(find.text('Open second route'));
        await tester.pumpAndSettle();

        expect(identical(firstRouteProvider, secondRouteProvider), isTrue);
        expect(scheduler.pendingCount, 1);
        expect(scheduler.nextDelay, const Duration(seconds: 20));

        await scheduler.fireNext();
        expect((await repository.loadLoanOrders()).single.checkStatusCode, '1');
        expect(random.remaining, 0);

        await tester.pumpWidget(const SizedBox.shrink());
        provider.dispose();
      },
    );

    test('cancels outstanding timers when disposed', () async {
      final scheduler = _ManualScheduler();
      final random = _ScriptedRandom([0, 59]);
      final repository = _emptyRepository();
      final provider = DemoLoanReviewProvider(
        repository: repository,
        nextInt: random.nextInt,
        schedule: scheduler.schedule,
      );
      await provider.createLoanOrder(planId: 'flexible-demo', amount: 10000);
      final scheduledTask = scheduler.tasks.single;

      provider.dispose();

      expect(scheduledTask.isCancelled, isTrue);
      expect(scheduler.pendingCount, 0);
      await scheduler.fireTask(scheduledTask, evenIfCancelled: true);
      expect((await repository.loadLoanOrders()).single.checkStatusCode, '0');
      expect(scheduler.pendingCount, 0);
    });
  });
}

DemoRepository _emptyRepository() => DemoRepository(
  plans: [
    const LoanPlan(
      id: 'flexible-demo',
      name: 'Flexible demo plan',
      content: 'Test plan',
      type: LoanPlanType.flexible,
      minimumAmount: 5000,
      maximumAmount: 50000,
      maximumApplicationAmount: 50000,
      percent: 5,
      activeFeePercent: 3,
      feePercent: 2,
      repaymentDays: 30,
      eligible: true,
    ),
  ],
  loanOrders: [],
  repaymentOrders: [],
);

class _ScriptedRandom {
  _ScriptedRandom(this._values);

  final List<int> _values;

  int get remaining => _values.length;

  int nextInt(int max) {
    final value = _values.removeAt(0);
    if (value < 0 || value >= max) {
      throw StateError(
        'Scripted random value $value is outside 0..${max - 1}.',
      );
    }
    return value;
  }
}

class _ManualScheduler {
  final List<_ScheduledTask> tasks = [];

  int get pendingCount =>
      tasks.where((task) => !task.isCancelled && !task.hasFired).length;

  Duration get nextDelay =>
      tasks.firstWhere((task) => !task.isCancelled && !task.hasFired).delay;

  ReviewTimerCancellation schedule(
    Duration delay,
    Future<void> Function() callback,
  ) {
    final task = _ScheduledTask(delay, callback);
    tasks.add(task);
    return () => task.isCancelled = true;
  }

  Future<void> fireNext() async {
    final task = tasks.firstWhere(
      (task) => !task.isCancelled && !task.hasFired,
    );
    await fireTask(task);
  }

  Future<void> fireTask(
    _ScheduledTask task, {
    bool evenIfCancelled = false,
  }) async {
    if (task.hasFired || (task.isCancelled && !evenIfCancelled)) return;
    task.hasFired = true;
    await task.callback();
  }
}

class _ScheduledTask {
  _ScheduledTask(this.delay, this.callback);

  final Duration delay;
  final Future<void> Function() callback;
  bool isCancelled = false;
  bool hasFired = false;
}

Future<void> testerPumpProviderRoutes({
  required WidgetTester tester,
  required DemoLoanReviewProvider provider,
  required ValueChanged<DemoLoanReviewProvider> onFirstRoute,
  required ValueChanged<DemoLoanReviewProvider> onSecondRoute,
}) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<DemoLoanReviewProvider>.value(
      value: provider,
      child: MaterialApp(
        home: _ProviderRoute(
          title: 'First route',
          onProvider: onFirstRoute,
          onOpenSecondRoute: (context) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder:
                    (_) => _ProviderRoute(
                      title: 'Second route',
                      onProvider: onSecondRoute,
                    ),
              ),
            );
          },
        ),
      ),
    ),
  );
}

class _ProviderRoute extends StatelessWidget {
  const _ProviderRoute({
    required this.title,
    required this.onProvider,
    this.onOpenSecondRoute,
  });

  final String title;
  final ValueChanged<DemoLoanReviewProvider> onProvider;
  final void Function(BuildContext context)? onOpenSecondRoute;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DemoLoanReviewProvider>();
    onProvider(provider);

    return Scaffold(
      body: Center(child: Text(title)),
      floatingActionButton:
          onOpenSecondRoute == null
              ? null
              : FloatingActionButton(
                onPressed: () => onOpenSecondRoute!(context),
                child: const Text('Open second route'),
              ),
    );
  }
}
