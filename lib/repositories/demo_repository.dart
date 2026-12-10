import '../models/demo_models.dart';

class DemoRepository {
  static const demoAccount = 'demo';
  static const demoPassword = 'demo1234';
  static final _fixtureNow = DateTime.now();

  static const _merchant = Merchant(
    id: 'demo-merchant',
    companyName: 'Portfolio Demo Finance',
  );

  static const _demoUser = DemoUser(
    account: demoAccount,
    password: demoPassword,
    realName: 'Alex Demo',
  );

  static const _initialPlans = [
    LoanPlan(
      id: 'fixed-01',
      name: 'Fixed Demo Plan',
      content:
          'A sample fixed-amount plan for demonstrating the application flow.',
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
      hasActiveOrder: true,
    ),
    LoanPlan(
      id: 'flexible-01',
      name: 'Flexible Demo Plan',
      content: 'A sample plan with an adjustable amount.',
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
  ];

  static final _initialProfile = UserProfile(
    realName: 'Alex Demo',
    phone: '0000000000',
    idCard: 'DEMO000000',
    homePhone: '',
    address: 'Demo address',
    liveAddress: 'Demo address',
    contactName: 'Demo Contact',
    contactPhone: '0000000000',
    workInfo: 'Demo employment information',
    companyName: 'Demo Company',
    companyPhone: '0000000000',
    companyAddress: 'Demo workplace address',
    moneyYear: '3',
    jobTitle: 'Demo role',
    education: 'Demo education',
    marriage: 'Unspecified',
    expectLoan: 10000,
    bankDetails: BankDetails(
      bankCode: '000',
      accountNumber: '0000000000',
      branchName: 'Demo Branch',
      updatedAt: _fixtureNow.subtract(const Duration(days: 30)),
    ),
  );

  static final _initialLoanOrders = [
    LoanOrder(
      id: 'loan-order-001',
      withdrawOrder: 'DEMO-W-0001',
      planId: 'fixed-01',
      planName: 'Fixed Demo Plan',
      orderMoney: 10000,
      createdAt: _fixtureNow.subtract(const Duration(days: 14)),
      checkStatusCode: '1',
      contractStatusCode: '0',
    ),
  ];

  static final _initialRepaymentOrders = [
    RepaymentOrder(
      id: 'repayment-order-001',
      withdrawOrder: 'DEMO-W-0001',
      planName: 'Fixed Demo Plan',
      realName: 'Alex Demo',
      merchantBank: 'Demo Bank Account',
      remainRepayMoney: 10500,
      orderLimitTime: _fixtureNow.add(const Duration(days: 16)),
      checkStatusCode: '0',
      extensions: [
        RepaymentExtension(
          id: 'extension-001',
          statusCode: '1',
          delayMoney: 250,
          delayCount: 1,
          oldLimitTime: _fixtureNow.add(const Duration(days: 9)),
          orderLimitTime: _fixtureNow.add(const Duration(days: 16)),
        ),
      ],
    ),
  ];

  DemoRepository({
    List<LoanPlan>? plans,
    List<LoanOrder>? loanOrders,
    List<RepaymentOrder>? repaymentOrders,
  }) : _plans = List.of(plans ?? _initialPlans),
       _loanOrders = List.of(loanOrders ?? _initialLoanOrders),
       _repaymentOrders = List.of(repaymentOrders ?? _initialRepaymentOrders);

  final List<LoanPlan> _plans;
  final List<LoanOrder> _loanOrders;
  final List<RepaymentOrder> _repaymentOrders;
  UserProfile _profile = _initialProfile;
  DemoSession? _activeSession;
  int _nextLoanOrderNumber = 2;

  DemoSession? get activeSession => _activeSession;

  Future<Merchant> loadMerchant() async => _merchant;

  Future<List<LoanPlan>> loadLoanPlans() async => List.unmodifiable(_plans);

  Future<UserProfile> loadUserProfile() async => _profile;

  Future<List<LoanOrder>> loadLoanOrders() async =>
      List.unmodifiable(_loanOrders);

  Future<List<RepaymentOrder>> loadRepaymentOrders() async =>
      List.unmodifiable(_repaymentOrders);

  Future<DemoSession?> login(String account, String password) async {
    if (account != _demoUser.account || password != _demoUser.password) {
      return null;
    }

    _activeSession = DemoSession(
      user: _demoUser,
      token: 'demo-session-token',
      qrName: 'Demo support',
      qrLink: '',
      serviceLink: '',
      qrImage: '',
    );
    return _activeSession;
  }

  Future<void> logout() async {
    _activeSession = null;
  }

  Future<UserProfile> updateUserProfile(UserProfile profile) async {
    _profile = profile;
    return _profile;
  }

  Future<LoanOrder> createLoanOrder({
    required String planId,
    required int amount,
  }) async {
    final planIndex = _plans.indexWhere((plan) => plan.id == planId);
    if (planIndex == -1) {
      throw ArgumentError.value(planId, 'planId', 'Unknown demo loan plan');
    }

    final plan = _plans[planIndex];
    if (!plan.eligible) {
      throw StateError('This demo loan plan is not available.');
    }
    if (plan.hasActiveOrder) {
      throw StateError('This demo loan plan already has an active order.');
    }
    final maximumAllowedAmount =
        plan.maximumAmount < plan.maximumApplicationAmount
            ? plan.maximumAmount
            : plan.maximumApplicationAmount;
    if (amount < plan.minimumAmount ||
        amount > plan.maximumAmount ||
        amount > plan.maximumApplicationAmount ||
        (plan.type == LoanPlanType.fixed && amount != plan.fixedAmount)) {
      throw RangeError.range(
        amount,
        plan.minimumAmount,
        maximumAllowedAmount,
        'amount',
      );
    }

    final orderNumber =
        'DEMO-W-${_nextLoanOrderNumber.toString().padLeft(4, '0')}';
    _nextLoanOrderNumber++;

    final order = LoanOrder(
      id: orderNumber,
      withdrawOrder: orderNumber,
      planId: plan.id,
      planName: plan.name,
      orderMoney: amount,
      createdAt: DateTime.now(),
      checkStatusCode: '0',
      contractStatusCode: '0',
    );
    _loanOrders.add(order);
    _plans[planIndex] = plan.copyWith(hasActiveOrder: true);
    return order;
  }

  Future<LoanOrder> updateLoanReviewStatus({
    required String orderId,
    required String statusCode,
  }) async {
    if (statusCode != '1' && statusCode != '91') {
      throw ArgumentError.value(
        statusCode,
        'statusCode',
        'Unsupported demo loan review result.',
      );
    }

    final orderIndex = _loanOrders.indexWhere((order) => order.id == orderId);
    if (orderIndex == -1) {
      throw ArgumentError.value(orderId, 'orderId', 'Unknown demo loan order');
    }

    final order = _loanOrders[orderIndex];
    if (order.checkStatusCode != '0') {
      throw StateError('Only a pending demo loan order can be reviewed.');
    }

    final updatedOrder = order.copyWith(checkStatusCode: statusCode);
    _loanOrders[orderIndex] = updatedOrder;
    return updatedOrder;
  }

  Future<LoanOrder> submitContractSignature({
    required String withdrawOrder,
  }) async {
    final orderIndex = _loanOrders.indexWhere(
      (order) => order.withdrawOrder == withdrawOrder,
    );
    if (orderIndex == -1) {
      throw ArgumentError.value(
        withdrawOrder,
        'withdrawOrder',
        'Unknown demo loan order',
      );
    }

    final order = _loanOrders[orderIndex];
    if (order.checkStatusCode != '1' ||
        (order.contractStatusCode != '0' && order.contractStatusCode != '9')) {
      throw StateError('This demo loan order cannot accept a contract.');
    }

    final updatedOrder = order.copyWith(contractStatusCode: '1');
    _loanOrders[orderIndex] = updatedOrder;
    return updatedOrder;
  }

  Future<RepaymentOrder> submitRepaymentReceipt({
    required String withdrawOrder,
    required String receiptPath,
  }) async {
    if (receiptPath.trim().isEmpty) {
      throw ArgumentError.value(
        receiptPath,
        'receiptPath',
        'Receipt path must not be empty.',
      );
    }

    final orderIndex = _repaymentOrders.indexWhere(
      (order) => order.withdrawOrder == withdrawOrder,
    );
    if (orderIndex == -1) {
      throw ArgumentError.value(
        withdrawOrder,
        'withdrawOrder',
        'Unknown demo repayment order',
      );
    }

    final order = _repaymentOrders[orderIndex];
    if (order.checkStatusCode == '11') {
      throw StateError('A repayment receipt is already pending confirmation.');
    }
    if (order.checkStatusCode == '2' ||
        order.extensions.any((extension) => extension.statusCode == '0')) {
      throw StateError(
        'A repayment extension is already pending confirmation.',
      );
    }

    final updatedOrder = order.copyWith(
      checkStatusCode: '11',
      receiptPath: receiptPath,
    );
    _repaymentOrders[orderIndex] = updatedOrder;
    return updatedOrder;
  }

  Future<RepaymentOrder> submitExtensionRequest({
    required String withdrawOrder,
    required RepaymentExtension extension,
  }) async {
    final orderIndex = _repaymentOrders.indexWhere(
      (order) => order.withdrawOrder == withdrawOrder,
    );
    if (orderIndex == -1) {
      throw ArgumentError.value(
        withdrawOrder,
        'withdrawOrder',
        'Unknown demo repayment order',
      );
    }

    final order = _repaymentOrders[orderIndex];
    if (order.checkStatusCode == '2' ||
        order.checkStatusCode == '11' ||
        order.extensions.any((item) => item.statusCode == '0')) {
      throw StateError(
        'This demo repayment order already has a pending action.',
      );
    }
    if (extension.statusCode != '0') {
      throw ArgumentError.value(
        extension.statusCode,
        'extension.statusCode',
        'A new extension request must be pending.',
      );
    }
    if (extension.delayMoney < 0 || extension.delayCount < 0) {
      throw ArgumentError('Extension amount and count must not be negative.');
    }
    if (!extension.oldLimitTime.isAtSameMomentAs(order.orderLimitTime) ||
        !extension.orderLimitTime.isAfter(extension.oldLimitTime)) {
      throw ArgumentError(
        'Extension dates must start at the current due date and end later.',
      );
    }

    final updatedOrder = order.copyWith(
      checkStatusCode: '2',
      extensions: [...order.extensions, extension],
    );
    _repaymentOrders[orderIndex] = updatedOrder;
    return updatedOrder;
  }
}
