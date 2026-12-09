enum LoanPlanType { fixed, flexible }

class DemoUser {
  final String account;
  final String password;
  final String realName;
  final bool requiresPasswordReset;

  const DemoUser({
    required this.account,
    required this.password,
    required this.realName,
    this.requiresPasswordReset = false,
  });
}

class DemoSession {
  final DemoUser user;
  final String token;
  final String? qrName;
  final String? qrLink;
  final String? serviceLink;
  final String? qrImage;
  final int hasVideo;

  const DemoSession({
    required this.user,
    required this.token,
    this.qrName,
    this.qrLink,
    this.serviceLink,
    this.qrImage,
    this.hasVideo = 0,
  });
}

class Merchant {
  final String id;
  final String companyName;

  const Merchant({required this.id, required this.companyName});
}

class LoanPlan {
  final String id;
  final String name;
  final String content;
  final LoanPlanType type;
  final int? fixedAmount;
  final int minimumAmount;
  final int maximumAmount;
  final int maximumApplicationAmount;
  final double percent;
  final double activeFeePercent;
  final double feePercent;
  final int? creditedAmount;
  final int repaymentDays;
  final bool eligible;
  final bool hasActiveOrder;

  const LoanPlan({
    required this.id,
    required this.name,
    required this.content,
    required this.type,
    this.fixedAmount,
    required this.minimumAmount,
    required this.maximumAmount,
    required this.maximumApplicationAmount,
    required this.percent,
    required this.activeFeePercent,
    required this.feePercent,
    this.creditedAmount,
    required this.repaymentDays,
    required this.eligible,
    this.hasActiveOrder = false,
  });

  LoanPlan copyWith({bool? hasActiveOrder}) => LoanPlan(
    id: id,
    name: name,
    content: content,
    type: type,
    fixedAmount: fixedAmount,
    minimumAmount: minimumAmount,
    maximumAmount: maximumAmount,
    maximumApplicationAmount: maximumApplicationAmount,
    percent: percent,
    activeFeePercent: activeFeePercent,
    feePercent: feePercent,
    creditedAmount: creditedAmount,
    repaymentDays: repaymentDays,
    eligible: eligible,
    hasActiveOrder: hasActiveOrder ?? this.hasActiveOrder,
  );
}

class LoanOrder {
  final String id;
  final String withdrawOrder;
  final String planId;
  final String planName;
  final int orderMoney;
  final DateTime createdAt;
  final String checkStatusCode;
  final String contractStatusCode;

  const LoanOrder({
    required this.id,
    required this.withdrawOrder,
    required this.planId,
    required this.planName,
    required this.orderMoney,
    required this.createdAt,
    required this.checkStatusCode,
    required this.contractStatusCode,
  });

  LoanOrder copyWith({String? checkStatusCode, String? contractStatusCode}) =>
      LoanOrder(
        id: id,
        withdrawOrder: withdrawOrder,
        planId: planId,
        planName: planName,
        orderMoney: orderMoney,
        createdAt: createdAt,
        checkStatusCode: checkStatusCode ?? this.checkStatusCode,
        contractStatusCode: contractStatusCode ?? this.contractStatusCode,
      );
}

class RepaymentExtension {
  final String id;
  final String statusCode;
  final int delayMoney;
  final int delayCount;
  final DateTime oldLimitTime;
  final DateTime orderLimitTime;

  const RepaymentExtension({
    required this.id,
    required this.statusCode,
    required this.delayMoney,
    required this.delayCount,
    required this.oldLimitTime,
    required this.orderLimitTime,
  });
}

class RepaymentOrder {
  final String id;
  final String withdrawOrder;
  final String planName;
  final String realName;
  final String merchantBank;
  final int remainRepayMoney;
  final DateTime orderLimitTime;
  final String checkStatusCode;
  final String? receiptPath;
  final List<RepaymentExtension> extensions;

  const RepaymentOrder({
    required this.id,
    required this.withdrawOrder,
    required this.planName,
    required this.realName,
    required this.merchantBank,
    required this.remainRepayMoney,
    required this.orderLimitTime,
    required this.checkStatusCode,
    this.receiptPath,
    this.extensions = const [],
  });

  RepaymentOrder copyWith({
    String? checkStatusCode,
    String? receiptPath,
    DateTime? orderLimitTime,
    List<RepaymentExtension>? extensions,
  }) => RepaymentOrder(
    id: id,
    withdrawOrder: withdrawOrder,
    planName: planName,
    realName: realName,
    merchantBank: merchantBank,
    remainRepayMoney: remainRepayMoney,
    orderLimitTime: orderLimitTime ?? this.orderLimitTime,
    checkStatusCode: checkStatusCode ?? this.checkStatusCode,
    receiptPath: receiptPath ?? this.receiptPath,
    extensions: extensions ?? this.extensions,
  );
}

class BankDetails {
  final String bankCode;
  final String accountNumber;
  final String branchName;
  final DateTime? updatedAt;

  const BankDetails({
    required this.bankCode,
    required this.accountNumber,
    required this.branchName,
    this.updatedAt,
  });
}

class UserProfile {
  final String realName;
  final String phone;
  final String idCard;
  final String homePhone;
  final String address;
  final String liveAddress;
  final String contactName;
  final String contactPhone;
  final String workInfo;
  final String companyName;
  final String companyPhone;
  final String companyAddress;
  final String moneyYear;
  final String jobTitle;
  final String education;
  final String marriage;
  final int expectLoan;
  final BankDetails bankDetails;

  const UserProfile({
    required this.realName,
    required this.phone,
    required this.idCard,
    required this.homePhone,
    required this.address,
    required this.liveAddress,
    required this.contactName,
    required this.contactPhone,
    required this.workInfo,
    required this.companyName,
    required this.companyPhone,
    required this.companyAddress,
    required this.moneyYear,
    required this.jobTitle,
    required this.education,
    required this.marriage,
    required this.expectLoan,
    required this.bankDetails,
  });

  bool get isReadyForLoan => bankDetails.updatedAt != null;
}
