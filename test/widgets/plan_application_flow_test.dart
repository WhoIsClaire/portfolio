import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:test7/models/demo_models.dart' as demo_models;
import 'package:test7/providers/demo_loan_review_provider.dart';
import 'package:test7/repositories/demo_repository.dart';
import 'package:test7/widgets/loan_plan.dart' as loan_plan;

void main() {
  testWidgets(
    'fixed plan submission creates a local pending order and marks the plan active',
    (tester) async {
      final plan = _createPlan(
        id: 'fixed-test',
        type: demo_models.LoanPlanType.fixed,
        fixedAmount: 10000,
        minimumAmount: 10000,
        maximumAmount: 10000,
        maximumApplicationAmount: 10000,
        creditedAmount: 9500,
      );
      final dependencies = await _pumpPlan(tester, plan);
      addTearDown(dependencies.provider.dispose);

      await tester.tap(find.text('我要申請'));
      await tester.pumpAndSettle();
      expect(find.text('固定測試方案'), findsNWidgets(2));
      expect(find.text('本機示範流程，不會送出真實申請或進行撥款。'), findsOneWidget);

      await tester.tap(find.text('提交'));
      await tester.pumpAndSettle();

      final orders = await dependencies.repository.loadLoanOrders();
      expect(orders, hasLength(1));
      expect(orders.single.planId, plan.id);
      expect(orders.single.orderMoney, 10000);
      expect(orders.single.checkStatusCode, '0');
      expect(orders.single.contractStatusCode, '0');
      expect(await dependencies.repository.loadRepaymentOrders(), isEmpty);
      expect(dependencies.scheduledDelays, [const Duration(seconds: 5)]);
      expect(find.text('示範申請已建立；不代表實際核准或撥款。'), findsOneWidget);
      expect(find.text('已申請'), findsOneWidget);
      expect(find.text('Plan screen remains open'), findsOneWidget);
    },
  );

  testWidgets(
    'flexible plan submission preserves the selected amount and stays local',
    (tester) async {
      final plan = _createPlan(
        id: 'flexible-test',
        type: demo_models.LoanPlanType.flexible,
        minimumAmount: 5000,
        maximumAmount: 50000,
        maximumApplicationAmount: 50000,
      );
      final dependencies = await _pumpPlan(tester, plan);
      addTearDown(dependencies.provider.dispose);

      await tester.enterText(find.byType(TextField).first, '12000');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      await tester.tap(find.text('我要申請'));
      await tester.pumpAndSettle();
      expect(find.text('本機示範流程，不會送出真實申請或進行撥款。'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField).last).controller!.text,
        '12,000',
      );

      await tester.tap(find.text('提交'));
      await tester.pumpAndSettle();

      final orders = await dependencies.repository.loadLoanOrders();
      expect(orders, hasLength(1));
      expect(orders.single.planId, plan.id);
      expect(orders.single.orderMoney, 12000);
      expect(orders.single.checkStatusCode, '0');
      expect(dependencies.scheduledDelays, [const Duration(seconds: 5)]);
      expect(find.text('示範申請已建立；不代表實際核准或撥款。'), findsOneWidget);
      expect(find.text('已申請'), findsOneWidget);
      expect(find.text('Plan screen remains open'), findsOneWidget);
    },
  );
}

Future<
  ({
    DemoRepository repository,
    DemoLoanReviewProvider provider,
    List<Duration> scheduledDelays,
  })
>
_pumpPlan(WidgetTester tester, demo_models.LoanPlan plan) async {
  tester.view.physicalSize = const Size(1000, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final repository = DemoRepository(
    plans: [plan],
    loanOrders: [],
    repaymentOrders: [],
  );
  final scheduledDelays = <Duration>[];
  final provider = DemoLoanReviewProvider(
    repository: repository,
    nextInt: (_) => 0,
    schedule: (delay, callback) {
      scheduledDelays.add(delay);
      return () {};
    },
  );

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<DemoRepository>.value(value: repository),
        ChangeNotifierProvider<DemoLoanReviewProvider>.value(value: provider),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const Text('Plan screen remains open'),
              loan_plan.LoanPlan(400, _toLegacyPlanData(plan), 'ready'),
            ],
          ),
        ),
      ),
    ),
  );

  return (
    repository: repository,
    provider: provider,
    scheduledDelays: scheduledDelays,
  );
}

demo_models.LoanPlan _createPlan({
  required String id,
  required demo_models.LoanPlanType type,
  int? fixedAmount,
  required int minimumAmount,
  required int maximumAmount,
  required int maximumApplicationAmount,
  int? creditedAmount,
}) => demo_models.LoanPlan(
  id: id,
  name: type == demo_models.LoanPlanType.fixed ? '固定測試方案' : '彈性測試方案',
  content: '測試方案內容',
  type: type,
  fixedAmount: fixedAmount,
  minimumAmount: minimumAmount,
  maximumAmount: maximumAmount,
  maximumApplicationAmount: maximumApplicationAmount,
  percent: 5,
  activeFeePercent: 3,
  feePercent: 2,
  creditedAmount: creditedAmount,
  repaymentDays: 30,
  eligible: true,
);

Map<String, dynamic> _toLegacyPlanData(demo_models.LoanPlan plan) => {
  'nPlanType': plan.type == demo_models.LoanPlanType.fixed ? '1' : '2',
  'nId': plan.id,
  'sPlanName': plan.name,
  'sPlanContent': plan.content,
  'nAmount': plan.fixedAmount?.toString(),
  'nAmountMin': plan.minimumAmount.toString(),
  'nAmountMax': plan.maximumAmount.toString(),
  'nAmountMaxLimit': plan.maximumApplicationAmount.toString(),
  'nPercent': plan.percent.toString(),
  'nActiveFee': plan.activeFeePercent.toString(),
  'nFee': plan.feePercent.toString(),
  'nAccMoney': plan.creditedAmount?.toString() ?? '',
  'nRepayDay': plan.repaymentDays.toString(),
  'nClick': plan.eligible ? '1' : '0',
  'nHasOrder': plan.hasActiveOrder ? 1 : 0,
};
