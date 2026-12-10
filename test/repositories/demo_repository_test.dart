import 'package:flutter_test/flutter_test.dart';
import 'package:test7/models/demo_models.dart';
import 'package:test7/repositories/demo_repository.dart';

void main() {
  group('DemoRepository', () {
    late DemoRepository repository;

    setUp(() {
      repository = DemoRepository();
    });

    test('loads the initial merchant, plans, profile, and orders', () async {
      expect(
        (await repository.loadMerchant()).companyName,
        'Portfolio Demo Finance',
      );
      final plans = await repository.loadLoanPlans();
      expect(plans, hasLength(2));
      expect(
        plans.singleWhere((plan) => plan.id == 'fixed-01').hasActiveOrder,
        isTrue,
      );
      expect((await repository.loadUserProfile()).isReadyForLoan, isTrue);
      expect(await repository.loadLoanOrders(), hasLength(1));
      expect(await repository.loadRepaymentOrders(), hasLength(1));
    });

    test(
      'fixture dates are current and accepted extension history is aligned',
      () async {
        final repaymentOrder = (await repository.loadRepaymentOrders()).single;
        final acceptedExtension = repaymentOrder.extensions.single;

        expect(repaymentOrder.orderLimitTime.isAfter(DateTime.now()), isTrue);
        expect(acceptedExtension.statusCode, '1');
        expect(
          acceptedExtension.oldLimitTime.isBefore(
            acceptedExtension.orderLimitTime,
          ),
          isTrue,
        );
        expect(acceptedExtension.orderLimitTime, repaymentOrder.orderLimitTime);
        expect(
          (await repository.loadLoanOrders()).single.createdAt.isBefore(
            DateTime.now(),
          ),
          isTrue,
        );
      },
    );

    test('creates and clears a demo session', () async {
      final session = await repository.login(
        DemoRepository.demoAccount,
        DemoRepository.demoPassword,
      );

      expect(session, isNotNull);
      expect(session!.user.realName, 'Alex Demo');
      expect(repository.activeSession, same(session));
      expect(await repository.login('invalid', 'credentials'), isNull);

      await repository.logout();
      expect(repository.activeSession, isNull);
    });

    test('creates an order without creating a repayment order', () async {
      final order = await repository.createLoanOrder(
        planId: 'flexible-01',
        amount: 15000,
      );

      expect(order.orderMoney, 15000);
      expect(order.checkStatusCode, '0');
      expect(order.contractStatusCode, '0');
      expect(await repository.loadLoanOrders(), hasLength(2));
      expect(await repository.loadRepaymentOrders(), hasLength(1));
      expect(
        (await repository.loadLoanPlans())
            .singleWhere((plan) => plan.id == 'flexible-01')
            .hasActiveOrder,
        isTrue,
      );
    });

    test('prevents duplicate active applications for a plan', () async {
      expect(
        () => repository.createLoanOrder(planId: 'fixed-01', amount: 10000),
        throwsA(isA<StateError>()),
      );

      await repository.createLoanOrder(planId: 'flexible-01', amount: 15000);
      expect(
        () => repository.createLoanOrder(planId: 'flexible-01', amount: 16000),
        throwsA(isA<StateError>()),
      );
      expect(
        (await repository.loadLoanOrders()).where(
          (order) => order.planId == 'flexible-01',
        ),
        hasLength(1),
      );
    });

    test('validates each maximum loan amount independently', () async {
      final cases = [
        (
          plan: _flexiblePlan(
            id: 'maximum-amount',
            maximumAmount: 15000,
            maximumApplicationAmount: 20000,
          ),
          amount: 16000,
        ),
        (
          plan: _flexiblePlan(
            id: 'maximum-application',
            maximumAmount: 20000,
            maximumApplicationAmount: 15000,
          ),
          amount: 16000,
        ),
      ];

      for (final testCase in cases) {
        final testRepository = DemoRepository(plans: [testCase.plan]);
        await expectLater(
          testRepository.createLoanOrder(
            planId: testCase.plan.id,
            amount: testCase.amount,
          ),
          throwsA(isA<RangeError>()),
        );
        expect(await testRepository.loadLoanOrders(), hasLength(1));
      }
    });

    test('rejects below-minimum and fixed-plan amount mismatches', () async {
      expect(
        () => repository.createLoanOrder(planId: 'flexible-01', amount: 1000),
        throwsA(isA<RangeError>()),
      );
      final fixedPlanRepository = DemoRepository(plans: [_fixedPlan()]);
      expect(
        () => fixedPlanRepository.createLoanOrder(
          planId: 'fixed-test',
          amount: 9000,
        ),
        throwsA(isA<RangeError>()),
      );
    });

    test('rejects unknown and unavailable loan plans', () async {
      await expectLater(
        repository.createLoanOrder(planId: 'missing', amount: 10000),
        throwsA(isA<ArgumentError>()),
      );

      final unavailableRepository = DemoRepository(
        plans: [_flexiblePlan(id: 'unavailable', eligible: false)],
      );
      await expectLater(
        unavailableRepository.createLoanOrder(
          planId: 'unavailable',
          amount: 10000,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test(
      'moves eligible contract submissions to the existing review state',
      () async {
        final initialOrder = (await repository.loadLoanOrders()).single;
        final updatedOrder = await repository.submitContractSignature(
          withdrawOrder: initialOrder.withdrawOrder,
        );

        expect(updatedOrder.checkStatusCode, '1');
        expect(updatedOrder.contractStatusCode, '1');
        expect(
          (await repository.loadLoanOrders()).single.contractStatusCode,
          '1',
        );
      },
    );

    test(
      'allows contract resubmission when the UI marks data incomplete',
      () async {
        final initialOrder = (await repository.loadLoanOrders()).single;
        final testRepository = DemoRepository(
          loanOrders: [initialOrder.copyWith(contractStatusCode: '9')],
        );

        final updatedOrder = await testRepository.submitContractSignature(
          withdrawOrder: initialOrder.withdrawOrder,
        );

        expect(updatedOrder.contractStatusCode, '1');
      },
    );

    test(
      'rejects contract changes for unsupported states and unknown orders',
      () async {
        final initialOrder = (await repository.loadLoanOrders()).single;
        final wrongLoanStatusRepository = DemoRepository(
          loanOrders: [initialOrder.copyWith(checkStatusCode: '0')],
        );
        final pendingContractRepository = DemoRepository(
          loanOrders: [initialOrder.copyWith(contractStatusCode: '1')],
        );

        await expectLater(
          wrongLoanStatusRepository.submitContractSignature(
            withdrawOrder: initialOrder.withdrawOrder,
          ),
          throwsA(isA<StateError>()),
        );
        await expectLater(
          pendingContractRepository.submitContractSignature(
            withdrawOrder: initialOrder.withdrawOrder,
          ),
          throwsA(isA<StateError>()),
        );
        await expectLater(
          repository.submitContractSignature(withdrawOrder: 'missing'),
          throwsA(isA<ArgumentError>()),
        );
      },
    );

    test(
      'updates only a pending loan order with an approved review result',
      () async {
        final pendingOrder = _loanOrder(
          id: 'loan-order-pending',
          withdrawOrder: 'DEMO-W-PENDING',
          planId: 'flexible-01',
          checkStatusCode: '0',
        );
        final unrelatedOrder = _loanOrder(
          id: 'loan-order-002',
          withdrawOrder: 'DEMO-W-0002',
          planId: 'flexible-01',
          checkStatusCode: '0',
        );
        final testRepository = DemoRepository(
          loanOrders: [pendingOrder, unrelatedOrder],
        );
        final repaymentOrderBefore =
            (await testRepository.loadRepaymentOrders()).single;

        final updatedOrder = await testRepository.updateLoanReviewStatus(
          orderId: pendingOrder.id,
          statusCode: '1',
        );

        final orders = await testRepository.loadLoanOrders();
        expect(updatedOrder.checkStatusCode, '1');
        expect(
          updatedOrder.contractStatusCode,
          pendingOrder.contractStatusCode,
        );
        expect(orders.first.checkStatusCode, '1');
        expect(orders.first.contractStatusCode, '0');
        expect(orders.last, same(unrelatedOrder));
        expect(
          (await testRepository.loadRepaymentOrders()).single,
          same(repaymentOrderBefore),
        );
      },
    );

    test(
      'updates a pending loan order to the approved demo rejection state',
      () async {
        final pendingOrder = _loanOrder(
          id: 'pending-rejection',
          withdrawOrder: 'DEMO-W-REJECT',
          planId: 'flexible-01',
          checkStatusCode: '0',
        );
        final testRepository = DemoRepository(loanOrders: [pendingOrder]);

        final updatedOrder = await testRepository.updateLoanReviewStatus(
          orderId: pendingOrder.id,
          statusCode: '91',
        );

        expect(updatedOrder.checkStatusCode, '91');
        expect(
          updatedOrder.contractStatusCode,
          pendingOrder.contractStatusCode,
        );
      },
    );

    test(
      'rejects unsupported, unknown, and non-pending review updates safely',
      () async {
        final pendingOrder = _loanOrder(
          id: 'pending-review',
          withdrawOrder: 'DEMO-W-PENDING',
          planId: 'flexible-01',
          checkStatusCode: '0',
        );
        final testRepository = DemoRepository(loanOrders: [pendingOrder]);

        for (final statusCode in ['0', '2', '3', '4', '92', '93', '94', '99']) {
          await expectLater(
            testRepository.updateLoanReviewStatus(
              orderId: pendingOrder.id,
              statusCode: statusCode,
            ),
            throwsA(isA<ArgumentError>()),
          );
          expect(
            (await testRepository.loadLoanOrders()).single.checkStatusCode,
            '0',
          );
        }

        await expectLater(
          testRepository.updateLoanReviewStatus(
            orderId: 'missing',
            statusCode: '1',
          ),
          throwsA(isA<ArgumentError>()),
        );
        await testRepository.updateLoanReviewStatus(
          orderId: pendingOrder.id,
          statusCode: '1',
        );
        await expectLater(
          testRepository.updateLoanReviewStatus(
            orderId: pendingOrder.id,
            statusCode: '91',
          ),
          throwsA(isA<StateError>()),
        );
        expect(
          (await testRepository.loadLoanOrders()).single.checkStatusCode,
          '1',
        );
      },
    );

    test('rejects empty receipt paths without changing order state', () async {
      for (final receiptPath in ['', '  \n\t']) {
        await expectLater(
          repository.submitRepaymentReceipt(
            withdrawOrder: 'DEMO-W-0001',
            receiptPath: receiptPath,
          ),
          throwsA(isA<ArgumentError>()),
        );
        final order = (await repository.loadRepaymentOrders()).single;
        expect(order.checkStatusCode, '0');
        expect(order.receiptPath, isNull);
      }
    });

    test(
      'updates only the targeted repayment order on receipt submission',
      () async {
        final first = _repaymentOrder(
          id: 'repayment-1',
          withdrawOrder: 'DEMO-W-0001',
        );
        final second = _repaymentOrder(
          id: 'repayment-2',
          withdrawOrder: 'DEMO-W-0002',
        );
        final testRepository = DemoRepository(repaymentOrders: [first, second]);

        final updated = await testRepository.submitRepaymentReceipt(
          withdrawOrder: second.withdrawOrder,
          receiptPath: '/demo/receipt.jpg',
        );
        final orders = await testRepository.loadRepaymentOrders();

        expect(updated.id, second.id);
        expect(updated.checkStatusCode, '11');
        expect(updated.receiptPath, '/demo/receipt.jpg');
        expect(orders.first.checkStatusCode, '0');
        expect(orders.first.receiptPath, isNull);
        expect(orders.last.checkStatusCode, '11');
      },
    );

    test('rejects a second receipt while confirmation is pending', () async {
      await repository.submitRepaymentReceipt(
        withdrawOrder: 'DEMO-W-0001',
        receiptPath: '/demo/first.jpg',
      );

      await expectLater(
        repository.submitRepaymentReceipt(
          withdrawOrder: 'DEMO-W-0001',
          receiptPath: '/demo/second.jpg',
        ),
        throwsA(isA<StateError>()),
      );
      final order = (await repository.loadRepaymentOrders()).single;
      expect(order.receiptPath, '/demo/first.jpg');
      expect(order.checkStatusCode, '11');
    });

    test(
      'rejects a receipt while an extension is pending confirmation',
      () async {
        final initialOrder = (await repository.loadRepaymentOrders()).single;
        final pendingExtension = RepaymentExtension(
          id: 'extension-pending',
          statusCode: '0',
          delayMoney: 100,
          delayCount: 1,
          oldLimitTime: initialOrder.orderLimitTime,
          orderLimitTime: initialOrder.orderLimitTime.add(
            const Duration(days: 1),
          ),
        );
        final pendingOrders = [
          initialOrder.copyWith(
            checkStatusCode: '2',
            extensions: [pendingExtension],
          ),
          initialOrder.copyWith(extensions: [pendingExtension]),
        ];

        for (final order in pendingOrders) {
          final testRepository = DemoRepository(repaymentOrders: [order]);

          await expectLater(
            testRepository.submitRepaymentReceipt(
              withdrawOrder: order.withdrawOrder,
              receiptPath: 'demo://receipt',
            ),
            throwsA(isA<StateError>()),
          );
          final unchanged = (await testRepository.loadRepaymentOrders()).single;
          expect(unchanged.checkStatusCode, order.checkStatusCode);
          expect(unchanged.receiptPath, isNull);
          expect(unchanged.extensions, order.extensions);
        }
      },
    );

    test(
      'accepts a valid pending extension without changing the current due date',
      () async {
        final initialOrder = (await repository.loadRepaymentOrders()).single;
        final extension = RepaymentExtension(
          id: 'extension-new',
          statusCode: '0',
          delayMoney: 100,
          delayCount: 2,
          oldLimitTime: initialOrder.orderLimitTime,
          orderLimitTime: initialOrder.orderLimitTime.add(
            const Duration(days: 7),
          ),
        );

        final updatedOrder = await repository.submitExtensionRequest(
          withdrawOrder: initialOrder.withdrawOrder,
          extension: extension,
        );

        expect(updatedOrder.checkStatusCode, '2');
        expect(updatedOrder.extensions.last, same(extension));
        expect(updatedOrder.orderLimitTime, initialOrder.orderLimitTime);
      },
    );

    test(
      'rejects invalid extension values and dates without changing state',
      () async {
        final initialOrder = (await repository.loadRepaymentOrders()).single;
        final invalidExtensions = [
          RepaymentExtension(
            id: 'negative-fee',
            statusCode: '0',
            delayMoney: -1,
            delayCount: 1,
            oldLimitTime: initialOrder.orderLimitTime,
            orderLimitTime: initialOrder.orderLimitTime.add(
              const Duration(days: 1),
            ),
          ),
          RepaymentExtension(
            id: 'negative-count',
            statusCode: '0',
            delayMoney: 1,
            delayCount: -1,
            oldLimitTime: initialOrder.orderLimitTime,
            orderLimitTime: initialOrder.orderLimitTime.add(
              const Duration(days: 1),
            ),
          ),
          RepaymentExtension(
            id: 'wrong-old-date',
            statusCode: '0',
            delayMoney: 1,
            delayCount: 1,
            oldLimitTime: initialOrder.orderLimitTime.subtract(
              const Duration(days: 1),
            ),
            orderLimitTime: initialOrder.orderLimitTime.add(
              const Duration(days: 1),
            ),
          ),
          RepaymentExtension(
            id: 'same-date',
            statusCode: '0',
            delayMoney: 1,
            delayCount: 1,
            oldLimitTime: initialOrder.orderLimitTime,
            orderLimitTime: initialOrder.orderLimitTime,
          ),
          RepaymentExtension(
            id: 'earlier-date',
            statusCode: '0',
            delayMoney: 1,
            delayCount: 1,
            oldLimitTime: initialOrder.orderLimitTime,
            orderLimitTime: initialOrder.orderLimitTime.subtract(
              const Duration(days: 1),
            ),
          ),
          RepaymentExtension(
            id: 'not-pending',
            statusCode: '1',
            delayMoney: 1,
            delayCount: 1,
            oldLimitTime: initialOrder.orderLimitTime,
            orderLimitTime: initialOrder.orderLimitTime.add(
              const Duration(days: 1),
            ),
          ),
        ];

        for (final extension in invalidExtensions) {
          await expectLater(
            repository.submitExtensionRequest(
              withdrawOrder: initialOrder.withdrawOrder,
              extension: extension,
            ),
            throwsA(anyOf(isA<ArgumentError>(), isA<RangeError>())),
          );
          final unchanged = (await repository.loadRepaymentOrders()).single;
          expect(unchanged.checkStatusCode, initialOrder.checkStatusCode);
          expect(unchanged.extensions, initialOrder.extensions);
          expect(unchanged.orderLimitTime, initialOrder.orderLimitTime);
        }
      },
    );

    test(
      'prevents duplicate pending extensions and receipt-pending extensions',
      () async {
        final initialOrder = (await repository.loadRepaymentOrders()).single;
        final extension = RepaymentExtension(
          id: 'extension-pending',
          statusCode: '0',
          delayMoney: 100,
          delayCount: 2,
          oldLimitTime: initialOrder.orderLimitTime,
          orderLimitTime: initialOrder.orderLimitTime.add(
            const Duration(days: 1),
          ),
        );
        await repository.submitExtensionRequest(
          withdrawOrder: initialOrder.withdrawOrder,
          extension: extension,
        );

        await expectLater(
          repository.submitExtensionRequest(
            withdrawOrder: initialOrder.withdrawOrder,
            extension: extension,
          ),
          throwsA(isA<StateError>()),
        );
        final afterDuplicate = (await repository.loadRepaymentOrders()).single;
        expect(
          afterDuplicate.extensions.where((item) => item.statusCode == '0'),
          hasLength(1),
        );

        final receiptPendingOrder = _repaymentOrder(
          id: 'receipt-pending',
          withdrawOrder: 'DEMO-W-0011',
          checkStatusCode: '11',
        );
        final receiptPendingRepository = DemoRepository(
          repaymentOrders: [receiptPendingOrder],
        );
        await expectLater(
          receiptPendingRepository.submitExtensionRequest(
            withdrawOrder: receiptPendingOrder.withdrawOrder,
            extension: RepaymentExtension(
              id: 'blocked-extension',
              statusCode: '0',
              delayMoney: 10,
              delayCount: 1,
              oldLimitTime: receiptPendingOrder.orderLimitTime,
              orderLimitTime: receiptPendingOrder.orderLimitTime.add(
                const Duration(days: 1),
              ),
            ),
          ),
          throwsA(isA<StateError>()),
        );
        expect(
          (await receiptPendingRepository.loadRepaymentOrders())
              .single
              .extensions,
          isEmpty,
        );
      },
    );

    test(
      'updates only the targeted repayment order on extension request',
      () async {
        final first = _repaymentOrder(
          id: 'repayment-1',
          withdrawOrder: 'DEMO-W-0001',
        );
        final second = _repaymentOrder(
          id: 'repayment-2',
          withdrawOrder: 'DEMO-W-0002',
        );
        final testRepository = DemoRepository(repaymentOrders: [first, second]);
        final extension = RepaymentExtension(
          id: 'extension-second',
          statusCode: '0',
          delayMoney: 0,
          delayCount: 0,
          oldLimitTime: second.orderLimitTime,
          orderLimitTime: second.orderLimitTime.add(const Duration(days: 1)),
        );

        await testRepository.submitExtensionRequest(
          withdrawOrder: second.withdrawOrder,
          extension: extension,
        );
        final orders = await testRepository.loadRepaymentOrders();

        expect(orders.first.checkStatusCode, '0');
        expect(orders.first.extensions, isEmpty);
        expect(orders.last.checkStatusCode, '2');
        expect(orders.last.extensions.single, same(extension));
      },
    );

    test('rejects operations for unknown repayment orders', () async {
      await expectLater(
        repository.submitRepaymentReceipt(
          withdrawOrder: 'missing',
          receiptPath: '/demo/receipt.jpg',
        ),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        repository.submitExtensionRequest(
          withdrawOrder: 'missing',
          extension: RepaymentExtension(
            id: 'missing-extension',
            statusCode: '0',
            delayMoney: 1,
            delayCount: 0,
            oldLimitTime: DateTime.now(),
            orderLimitTime: DateTime.now().add(const Duration(days: 1)),
          ),
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('persists profile and nested bank detail updates', () async {
      final originalProfile = await repository.loadUserProfile();
      final updatedProfile = UserProfile(
        realName: originalProfile.realName,
        phone: '1111111111',
        idCard: originalProfile.idCard,
        homePhone: originalProfile.homePhone,
        address: originalProfile.address,
        liveAddress: originalProfile.liveAddress,
        contactName: originalProfile.contactName,
        contactPhone: originalProfile.contactPhone,
        workInfo: originalProfile.workInfo,
        companyName: originalProfile.companyName,
        companyPhone: originalProfile.companyPhone,
        companyAddress: originalProfile.companyAddress,
        moneyYear: originalProfile.moneyYear,
        jobTitle: originalProfile.jobTitle,
        education: originalProfile.education,
        marriage: originalProfile.marriage,
        expectLoan: originalProfile.expectLoan,
        bankDetails: BankDetails(
          bankCode: '001',
          accountNumber: '1234567890',
          branchName: 'Updated Branch',
          updatedAt: DateTime.now(),
        ),
      );

      final result = await repository.updateUserProfile(updatedProfile);

      expect(result.phone, '1111111111');
      expect(result.bankDetails.accountNumber, '1234567890');
      expect(await repository.loadUserProfile(), same(updatedProfile));
    });
  });
}

LoanPlan _flexiblePlan({
  required String id,
  int maximumAmount = 50000,
  int maximumApplicationAmount = 50000,
  bool eligible = true,
}) => LoanPlan(
  id: id,
  name: 'Test plan',
  content: 'Test plan content',
  type: LoanPlanType.flexible,
  minimumAmount: 5000,
  maximumAmount: maximumAmount,
  maximumApplicationAmount: maximumApplicationAmount,
  percent: 5,
  activeFeePercent: 3,
  feePercent: 2,
  repaymentDays: 30,
  eligible: eligible,
);

LoanPlan _fixedPlan() => const LoanPlan(
  id: 'fixed-test',
  name: 'Test fixed plan',
  content: 'Test fixed plan content',
  type: LoanPlanType.fixed,
  fixedAmount: 10000,
  minimumAmount: 10000,
  maximumAmount: 10000,
  maximumApplicationAmount: 10000,
  percent: 5,
  activeFeePercent: 3,
  feePercent: 2,
  creditedAmount: 9500,
  repaymentDays: 30,
  eligible: true,
);

LoanOrder _loanOrder({
  required String id,
  required String withdrawOrder,
  required String planId,
  required String checkStatusCode,
}) => LoanOrder(
  id: id,
  withdrawOrder: withdrawOrder,
  planId: planId,
  planName: 'Test plan',
  orderMoney: 10000,
  createdAt: DateTime.now(),
  checkStatusCode: checkStatusCode,
  contractStatusCode: '0',
);

RepaymentOrder _repaymentOrder({
  required String id,
  required String withdrawOrder,
  String checkStatusCode = '0',
}) {
  final dueDate = DateTime.now().add(const Duration(days: 20));
  return RepaymentOrder(
    id: id,
    withdrawOrder: withdrawOrder,
    planName: 'Test plan',
    realName: 'Test user',
    merchantBank: 'Test bank',
    remainRepayMoney: 10000,
    orderLimitTime: dueDate,
    checkStatusCode: checkStatusCode,
  );
}
