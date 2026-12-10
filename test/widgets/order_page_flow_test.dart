import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:signature/signature.dart';
import 'package:test7/models/demo_models.dart';
import 'package:test7/providers/auth_provider.dart';
import 'package:test7/providers/demo_loan_review_provider.dart';
import 'package:test7/repositories/demo_repository.dart';
import 'package:test7/routes/order_page.dart';

void main() {
  testWidgets('updates only local demo contract status after a signature', (
    tester,
  ) async {
    final repository = DemoRepository();
    final reviewProvider = DemoLoanReviewProvider(repository: repository);
    addTearDown(reviewProvider.dispose);
    _setPhoneViewport(tester);

    await _pumpOrderPage(tester, repository, reviewProvider);

    expect(find.text('Fixed Demo Plan'), findsOneWidget);
    expect(find.text('模擬審查通過（非實際核貸）'), findsOneWidget);
    expect(find.text('示範簽署'), findsOneWidget);
    expect(find.text('回傳合約'), findsNothing);

    await tester.tap(find.text('示範簽署'));
    await tester.pumpAndSettle();

    expect(find.text('本機示範簽署'), findsOneWidget);
    expect(
      find.text(
        '這只是本機示範互動，不提供真實合約，也不具法律效力。'
        '簽名筆跡不會保存或上傳；確認後只更新本機示範狀態。',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('提交示範'));
    await tester.pumpAndSettle();
    expect(find.text('請先在簽名區留下筆跡。'), findsOneWidget);
    expect((await repository.loadLoanOrders()).single.contractStatusCode, '0');

    final signatureController =
        tester.widget<Signature>(find.byType(Signature)).controller;
    await tester.drag(find.byType(Signature), const Offset(80, 40));
    await tester.pump();
    expect(signatureController.isNotEmpty, isTrue);
    await tester.tap(find.text('提交示範'));
    await tester.pumpAndSettle();

    expect((await repository.loadLoanOrders()).single.contractStatusCode, '1');
    expect(find.text('本機示範：簽署狀態已更新；未建立真實合約。'), findsOneWidget);
    expect(find.text('回傳合約'), findsNothing);
  });

  testWidgets('refreshes local loan orders when the review provider changes', (
    tester,
  ) async {
    final repository = DemoRepository();
    final reviewProvider = DemoLoanReviewProvider(
      repository: repository,
      nextInt: (_) => 0,
      schedule: (_, _) => () {},
    );
    addTearDown(reviewProvider.dispose);
    _setPhoneViewport(tester);

    await _pumpOrderPage(tester, repository, reviewProvider);
    await reviewProvider.createLoanOrder(planId: 'flexible-01', amount: 10000);
    await tester.pumpAndSettle();

    expect(find.text('Flexible Demo Plan'), findsOneWidget);
    expect(find.text('示範審查中'), findsOneWidget);
  });

  testWidgets('shows local repayment details and disables real actions', (
    tester,
  ) async {
    final repository = DemoRepository();
    final reviewProvider = DemoLoanReviewProvider(repository: repository);
    addTearDown(reviewProvider.dispose);
    _setPhoneViewport(tester);

    await _pumpOrderPage(tester, repository, reviewProvider);
    await tester.tap(find.text('進行訂單'));
    await tester.pumpAndSettle();

    expect(find.text('示範還款訂單數量'), findsOneWidget);
    expect(find.text('Fixed Demo Plan'), findsOneWidget);
    expect(find.text('示範資料（非實際撥款）'), findsOneWidget);
    expect(find.text('本機示範：不會進行真實付款或展延；僅可模擬待確認狀態。'), findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, '模擬提交憑證'))
          .onPressed,
      isNotNull,
    );
    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, '展延'))
          .onPressed,
      isNull,
    );

    await tester.tap(find.text('訂單詳情'));
    await tester.pumpAndSettle();

    expect(find.text('本機示範訂單資料，不代表真實借款或已簽署合約。'), findsOneWidget);
    expect(find.text('此示範訂單未提供合約 PDF；不代表已簽約。'), findsOneWidget);
  });

  testWidgets('submits a demo repayment receipt without payment or upload', (
    tester,
  ) async {
    final repository = DemoRepository();
    final reviewProvider = DemoLoanReviewProvider(repository: repository);
    addTearDown(reviewProvider.dispose);
    _setPhoneViewport(tester);

    await _pumpOrderPage(tester, repository, reviewProvider);
    await tester.tap(find.text('進行訂單'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, '模擬提交憑證').last);
    await tester.pumpAndSettle();

    expect(find.text('本機示範還款'), findsOneWidget);
    expect(
      find.text(
        '這只是本機示範，不會付款或上傳憑證。'
        '確認後只會記錄為待確認，不代表實際付款或完成還款。',
      ),
      findsOneWidget,
    );
    expect(find.text('從相簿選擇'), findsNothing);
    expect(find.text('拍照'), findsNothing);

    await tester.tap(find.text('確認示範提交'));
    await tester.pumpAndSettle();

    final updatedOrder = (await repository.loadRepaymentOrders()).single;
    expect(updatedOrder.checkStatusCode, '11');
    expect(updatedOrder.receiptPath, 'demo://receipt');
    expect(find.text('示範憑證待確認'), findsOneWidget);
    expect(find.text('示範還款訂單數量'), findsOneWidget);
    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, '展延'))
          .onPressed,
      isNull,
    );
  });

  testWidgets(
    'keeps demo receipt submission disabled during extension review',
    (tester) async {
      final repository = DemoRepository();
      final repaymentOrder = (await repository.loadRepaymentOrders()).single;
      await repository.submitExtensionRequest(
        withdrawOrder: repaymentOrder.withdrawOrder,
        extension: RepaymentExtension(
          id: 'extension-pending-ui',
          statusCode: '0',
          delayMoney: 100,
          delayCount: 1,
          oldLimitTime: repaymentOrder.orderLimitTime,
          orderLimitTime: repaymentOrder.orderLimitTime.add(
            const Duration(days: 1),
          ),
        ),
      );
      final reviewProvider = DemoLoanReviewProvider(repository: repository);
      addTearDown(reviewProvider.dispose);
      _setPhoneViewport(tester);

      await _pumpOrderPage(tester, repository, reviewProvider);
      await tester.tap(find.text('進行訂單'));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, '示範操作待確認'),
            )
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, '展延(待確認)'),
            )
            .onPressed,
        isNull,
      );
      expect(find.text('模擬提交憑證'), findsNothing);
    },
  );
}

void _setPhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1000, 2000);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpOrderPage(
  WidgetTester tester,
  DemoRepository repository,
  DemoLoanReviewProvider reviewProvider,
) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
        Provider<DemoRepository>.value(value: repository),
        ChangeNotifierProvider<DemoLoanReviewProvider>.value(
          value: reviewProvider,
        ),
      ],
      child: const MaterialApp(home: OrderPage()),
    ),
  );
  await tester.pumpAndSettle();
}
